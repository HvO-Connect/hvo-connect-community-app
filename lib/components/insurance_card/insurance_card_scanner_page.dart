import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:app/components/app_logger.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'card_text_recognizer.dart';
import 'insurance_card_frame.dart';
import 'insurance_card_parser.dart';
import 'insurance_card_scan_result.dart';
import 'insurance_card_stability.dart';

// Whether this platform supports the scanner.
bool insuranceCardScanSupported() =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

enum _TimeoutChoice { cancel, keepScanning, apply }

// Reads the health card with the camera.
// Returns the values, or null on cancel.
// Images and recognized text are neither stored nor logged.
class InsuranceCardScannerPage extends StatefulWidget {
  // Regex list for the format check.
  final Map<String, String> regexes;

  // Labels for the progress display.
  final Map<String, String> labels;

  // Fields the scan waits for.
  final List<InsuranceCardField> requiredFields;

  final Duration timeout;

  // Also takes photos when the camera images are too dark.
  final bool photoFallback;
  final Duration photoFallbackAfter;

  // Combines dark images to reduce noise.
  final bool averageDarkFrames;

  // Raises the exposure when images stay dark.
  final bool exposureBoost;

  const InsuranceCardScannerPage({
    super.key,
    this.regexes = const {},
    this.labels = const {},
    this.requiredFields = kInsuranceCardRequiredFields,
    this.timeout = const Duration(seconds: 15),
    this.photoFallback = true,
    this.photoFallbackAfter = const Duration(seconds: 5),
    this.averageDarkFrames = true,
    this.exposureBoost = true,
  });

  @override
  State<InsuranceCardScannerPage> createState() =>
      _InsuranceCardScannerPageState();
}

class _InsuranceCardScannerPageState extends State<InsuranceCardScannerPage>
    with WidgetsBindingObserver {
  static const Duration _frameInterval = Duration(milliseconds: 300);
  // Images without a result before the rotation is flipped.
  static const int _framesBeforeFlip = 4;
  // Dark images in a row before the torch hint is shown.
  static const int _framesBeforeDarkHint = 4;
  // Blurred images in a row before the camera focuses again.
  static const int _framesBeforeRefocus = 4;
  // Pause between two photos.
  static const Duration _photoInterval = Duration(milliseconds: 700);
  // A photo counts as this many camera images.
  static const int _photoWeight = 2;
  // Exposure increase in EV.
  static const double _exposureBoostEv = 1.0;

  CameraController? _controller;
  CardTextRecognizer? _recognizer;
  late final InsuranceCardParser _parser;
  late final InsuranceCardStabilityTracker _tracker;

  Size _previewArea = Size.zero;
  DateTime _lastFrame = DateTime.fromMillisecondsSinceEpoch(0);
  bool _busy = false;
  Future<void>? _processing;
  Timer? _timeoutTimer;

  // Increased by every start and stop, so outdated starts are ignored.
  int _generation = 0;
  Future<void> _lifecycle = Future.value();
  bool _done = false;
  bool _paused = false;
  bool _torch = false;
  String? _cameraError;
  bool _cameraDetailsLogged = false;

  int? _rotation;
  bool _rotationConfirmed = false;
  int _emptyFrames = 0;
  int _darkFrames = 0;
  int _blurredFrames = 0;
  bool _darkHint = false;
  bool _photoMode = false;
  Timer? _photoTimer;
  Future<void>? _photoLoop;
  bool _exposureBoosted = false;

  @override
  void initState() {
    super.initState();
    _parser = InsuranceCardParser(regexes: widget.regexes);
    _tracker = InsuranceCardStabilityTracker(fields: widget.requiredFields);
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop(rebuild: false);
    SystemChrome.setPreferredOrientations([]);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (!_done) _start();
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _stop();
      case AppLifecycleState.detached:
        break;
    }
  }

  // Start and stop run one after the other, so there is only one camera session.
  void _start() {
    final generation = ++_generation;
    _enqueue(() => _startCamera(generation));
  }

  void _stop({bool rebuild = true}) {
    _generation++;
    _timeoutTimer?.cancel();
    _photoTimer?.cancel();
    _enqueue(() => _release(rebuild: rebuild));
  }

  void _enqueue(Future<void> Function() step) {
    _lifecycle = _lifecycle.then((_) => step()).catchError((Object e) {
      AppLogger.w('Insurance card scan: camera step failed (${e.runtimeType})');
    });
  }

  Future<void> _startCamera(int generation) async {
    if (generation != _generation || _controller != null || !mounted) return;
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw CameraException('NoCamera', null);
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      controller = CameraController(
        camera,
        ResolutionPreset.veryHigh,
        enableAudio: false,
        imageFormatGroup: defaultTargetPlatform == TargetPlatform.android
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );
      await controller.initialize();
      if (generation != _generation || !mounted) {
        await controller.dispose();
        return;
      }
      await controller.lockCaptureOrientation(DeviceOrientation.portraitUp);
      await _configureCamera(controller);
      _recognizer = CardTextRecognizer();
      setState(() {
        _controller = controller;
        _cameraError = null;
        _torch = false;
        _darkHint = false;
        _darkFrames = 0;
        _photoMode = false;
        _exposureBoosted = false;
      });
      await controller.startImageStream(_onFrame);
      if (generation == _generation && !_paused) _startTimeout();
      if (generation == _generation && _photoSupported) {
        _photoTimer?.cancel();
        _photoTimer = Timer(widget.photoFallbackAfter, () => _startPhotoMode(generation));
      }
    } on CameraException catch (e) {
      AppLogger.w('Insurance card scan: camera error ${e.code}');
      await _failStart(generation, controller, e.code);
    } catch (e) {
      AppLogger.w(
        'Insurance card scan: camera start failed (${e.runtimeType})',
      );
      await _failStart(generation, controller, 'unknown');
    }
  }

  Future<void> _configureCamera(CameraController controller) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await controller.setFocusMode(FocusMode.auto);
      await controller.setFocusPoint(const Offset(0.5, 0.5));
    } on CameraException catch (e) {
      AppLogger.d('Insurance card scan: autofocus unavailable (${e.code})');
    }
    try {
      await controller.setExposureMode(ExposureMode.auto);
      await controller.setExposurePoint(const Offset(0.5, 0.5));
    } on CameraException catch (e) {
      AppLogger.d('Insurance card scan: auto exposure unavailable (${e.code})');
    }
  }

  Future<void> _failStart(
    int generation,
    CameraController? controller,
    String code,
  ) async {
    await _release();
    await controller?.dispose();
    if (generation == _generation && mounted) {
      setState(() => _cameraError = code);
    }
  }

  Future<void> _release({bool rebuild = true}) async {
    final controller = _controller;
    final recognizer = _recognizer;
    if (controller == null && recognizer == null) return;
    _controller = null;
    _recognizer = null;
    if (rebuild && mounted) setState(() {});
    try {
      if (controller?.value.isStreamingImages ?? false) {
        await controller!.stopImageStream();
      }
    } catch (_) {}
    try {
      await _processing;
    } catch (_) {}
    try {
      await _photoLoop;
    } catch (_) {}
    try {
      await controller?.dispose();
    } finally {
      await recognizer?.close();
    }
  }

  bool _isPermissionError(String code) => const {
    'CameraAccessDenied',
    'CameraAccessDeniedWithoutPrompt',
    'CameraAccessRestricted',
  }.contains(code);

  void _onFrame(CameraImage image) {
    if (_busy || _done || _paused) return;
    final now = DateTime.now();
    if (now.difference(_lastFrame) < _frameInterval) return;
    _lastFrame = now;
    _busy = true;
    _processing = _process(image).whenComplete(() => _busy = false);
  }

  Future<void> _process(CameraImage image) async {
    final recognizer = _recognizer;
    final controller = _controller;
    if (recognizer == null || controller == null || _previewArea.isEmpty) {
      return;
    }
    final rotation = _rotationFor(image, controller);
    try {
      final lines = await _recognize(recognizer, controller, image, rotation);
      if (lines == null || !mounted || _done || _paused) return;
      final frame = _parser.parse(lines);
      _checkRotation(frame);
      _tracker.add(frame);
      setState(() {});
      if (_tracker.isComplete) _finish();
    } catch (e) {
      AppLogger.d('Insurance card scan: frame skipped (${e.runtimeType})');
    }
  }

  // Rotation that turns the image upright.
  // On Android it is flipped while nothing is recognized, because some
  // tablets report a different orientation.
  int _rotationFor(CameraImage image, CameraController controller) {
    if (defaultTargetPlatform != TargetPlatform.android) return 0;
    if (_rotation != null) return _rotation!;
    final sensor = controller.description.sensorOrientation;
    var rotation = sensor % 360;
    final landscapeBuffer = image.width > image.height;
    if (landscapeBuffer != (rotation == 90 || rotation == 270)) {
      rotation = (rotation + 90) % 360;
    }
    return _rotation = rotation;
  }

  void _checkRotation(Map<InsuranceCardField, String> frame) {
    if (_rotationConfirmed || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    if (frame.isNotEmpty) {
      _rotationConfirmed = true;
      return;
    }
    if (++_emptyFrames >= _framesBeforeFlip) {
      _emptyFrames = 0;
      _rotation = ((_rotation ?? 0) + 180) % 360;
    }
  }

  // Reads the text inside the card frame.
  Future<List<OcrLine>?> _recognize(
    CardTextRecognizer recognizer,
    CameraController controller,
    CameraImage image,
    int rotation,
  ) async {
    if (image.planes.length != 1) return null;
    final isNv21 = image.format.group == ImageFormatGroup.nv21;
    if (!isNv21 && image.format.group != ImageFormatGroup.bgra8888) return null;
    final region = insuranceCardCropRegion(
      area: _previewArea,
      frame: insuranceCardFrameRect(_previewArea),
      imageWidth: image.width,
      imageHeight: image.height,
      rotation: rotation,
      margin: defaultTargetPlatform == TargetPlatform.android ? 0.15 : 0.08,
    );
    if (region == null) return null;
    final plane = image.planes.first;
    final bytes = isNv21
        ? cropNv21(plane.bytes, image.height, plane.bytesPerRow, region)
        : cropBgra8888(plane.bytes, plane.bytesPerRow, region);
    if (isNv21 && !_checkLight(nv21LumaStats(bytes, region.width, region.height), controller)) {
      return null;
    }
    if (!_cameraDetailsLogged) {
      _cameraDetailsLogged = true;
      AppLogger.d(
        'Insurance card scan: frame ${image.width}x${image.height}, crop ${region.width}x${region.height}, rotation $rotation',
      );
    }
    return recognizer.process(
      bytes: bytes,
      width: region.width,
      height: region.height,
      bytesPerRow: isNv21 ? region.width : region.width * 4,
      rotation: rotation,
      format: isNv21 ? CardImageFormat.nv21 : CardImageFormat.bgra8888,
      averageDarkFrames: widget.averageDarkFrames,
    );
  }

  // Shows the torch hint and refocuses if needed.
  // Returns whether the image is sharp enough.
  bool _checkLight(LumaStats stats, CameraController controller) {
    _darkFrames = stats.isDark && !_torch ? _darkFrames + 1 : 0;
    final darkHint = _darkFrames >= _framesBeforeDarkHint;
    if (darkHint != _darkHint && mounted) setState(() => _darkHint = darkHint);
    if (darkHint) {
      if (widget.exposureBoost && !_exposureBoosted) unawaited(_boostExposure(controller));
      _startPhotoMode(_generation);
    }
    if (stats.isSharp) {
      _blurredFrames = 0;
      return true;
    }
    if (++_blurredFrames >= _framesBeforeRefocus) {
      _blurredFrames = 0;
      AppLogger.d('Insurance card scan: refocus, $stats');
      unawaited(_refocus(controller));
    }
    return false;
  }

  Future<void> _refocus(CameraController controller) async {
    try {
      await controller.setFocusPoint(const Offset(0.5, 0.5));
    } catch (e) {
      AppLogger.d('Insurance card scan: refocus failed (${e.runtimeType})');
    }
  }

  // Raises the exposure while the torch is off.
  Future<void> _boostExposure(CameraController controller) async {
    _exposureBoosted = true;
    try {
      final offset = min(_exposureBoostEv, await controller.getMaxExposureOffset());
      if (offset <= 0) return;
      await controller.setExposureOffset(offset);
      AppLogger.d('Insurance card scan: exposure raised by $offset EV');
    } catch (e) {
      AppLogger.d('Insurance card scan: exposure offset unavailable (${e.runtimeType})');
    }
  }

  bool get _photoSupported => widget.photoFallback && defaultTargetPlatform == TargetPlatform.android;

  void _startPhotoMode(int generation) {
    if (!_photoSupported || _photoMode || _done || generation != _generation || !mounted) return;
    _photoTimer?.cancel();
    AppLogger.d('Insurance card scan: photo mode');
    setState(() => _photoMode = true);
    _photoLoop = _runPhotoLoop(generation);
  }

  // Takes photos while the camera preview keeps running.
  Future<void> _runPhotoLoop(int generation) async {
    while (generation == _generation && !_done && mounted) {
      if (!_paused) await _readPhoto(generation);
      await Future.delayed(_photoInterval);
    }
  }

  Future<void> _readPhoto(int generation) async {
    final controller = _controller;
    final recognizer = _recognizer;
    if (controller == null || recognizer == null || _previewArea.isEmpty) return;
    if (controller.value.isTakingPicture) return;
    String? path;
    try {
      path = (await controller.takePicture()).path;
      if (generation != _generation || _done || _paused) return;
      final lines = await recognizer.processFile(
        path: path,
        area: _previewArea,
        frame: insuranceCardFrameRect(_previewArea),
      );
      if (generation != _generation || _done || _paused || !mounted) return;
      _tracker.add(_parser.parse(lines), weight: _photoWeight);
      setState(() {});
      if (_tracker.isComplete) _finish();
    } catch (e) {
      AppLogger.d('Insurance card scan: photo skipped (${e.runtimeType})');
    } finally {
      if (path != null) {
        try {
          await File(path).delete();
        } catch (_) {}
      }
    }
  }

  Future<void> _finish() async {
    _done = true;
    _timeoutTimer?.cancel();
    setState(() {});
    HapticFeedback.vibrate();
    await Future.delayed(const Duration(milliseconds: 400));
    if (mounted) Navigator.of(context).pop(_tracker.result);
  }

  void _startTimeout() {
    _timeoutTimer?.cancel();
    _timeoutTimer = Timer(widget.timeout, _onTimeout);
  }

  Future<void> _onTimeout() async {
    if (_done || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _paused = true);
    final recognized = _stableLabels();
    final choice = await showDialog<_TimeoutChoice>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.insuranceCardScanTimeoutTitle),
        content: Text(
          recognized.isEmpty
              ? l10n.insuranceCardScanTimeoutNothing
              : l10n.insuranceCardScanTimeoutPartial(recognized.join(', ')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_TimeoutChoice.cancel),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop(_TimeoutChoice.keepScanning),
            child: Text(l10n.insuranceCardScanContinue),
          ),
          if (recognized.isNotEmpty)
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_TimeoutChoice.apply),
              child: Text(l10n.insuranceCardScanApplyPartial),
            ),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case _TimeoutChoice.apply:
        _done = true;
        Navigator.of(context).pop(_tracker.result);
      case _TimeoutChoice.keepScanning:
        setState(() => _paused = false);
        if (_controller != null) _startTimeout();
      case _TimeoutChoice.cancel:
      case null:
        _done = true;
        Navigator.of(context).pop();
    }
  }

  String _label(InsuranceCardField field) {
    final type = kInsuranceCardPersonalTypes[field]!;
    final label = widget.labels[type] ?? '';
    return label.isNotEmpty ? label : type;
  }

  List<String> _stableLabels() => widget.requiredFields
      .where(_tracker.stableFields.contains)
      .map(_label)
      .toList();

  Future<void> _toggleTorch() async {
    final controller = _controller;
    if (controller == null) return;
    try {
      await controller.setFlashMode(_torch ? FlashMode.off : FlashMode.torch);
      if (mounted) {
        setState(() {
          _torch = !_torch;
          _darkHint = false;
          _darkFrames = 0;
        });
      }
      if (_torch && _exposureBoosted) {
        _exposureBoosted = false;
        await controller.setExposureOffset(0);
      }
    } on CameraException catch (e) {
      AppLogger.w('Insurance card scan: torch error ${e.code}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = _controller;
    final complete = _done && _tracker.isComplete;

    return Scaffold(
      key: const Key('insurance-card-scanner'),
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          _previewArea = constraints.biggest;
          final frame = insuranceCardFrameRect(_previewArea);
          return Stack(
            children: [
              if (_cameraError != null)
                _CameraErrorView(
                  permissionDenied: _isPermissionError(_cameraError!),
                )
              else if (controller != null && controller.value.isInitialized)
                _CoverPreview(controller: controller)
              else
                const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              if (_cameraError == null)
                CustomPaint(
                  size: _previewArea,
                  painter: _CardFramePainter(
                    frame: frame,
                    color: complete ? Colors.green : Colors.red,
                  ),
                ),
              if (_cameraError == null)
                Positioned(
                  left: 16,
                  right: 16,
                  top: frame.bottom + 16,
                  child: Column(
                    children: [
                      Text(
                        l10n.insuranceCardScanHint,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final field in widget.requiredFields)
                            _FieldChip(
                              label: _label(field),
                              done: _tracker.stableFields.contains(field),
                            ),
                        ],
                      ),
                      if (_darkHint && !_torch && controller != null) ...[
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          key: const Key('insurance-card-scanner-dark-hint'),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                          ),
                          icon: const Icon(Icons.flash_on),
                          label: Text(l10n.insuranceCardScanDarkHint),
                          onPressed: _toggleTorch,
                        ),
                      ],
                    ],
                  ),
                ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Row(
                    children: [
                      IconButton(
                        key: const Key('insurance-card-scanner-close'),
                        tooltip: l10n.backendQrScannerClose,
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          _done = true;
                          Navigator.of(context).pop();
                        },
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                l10n.insuranceCardScanTitle,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _BetaTag(label: l10n.insuranceCardScanBeta),
                            if (_photoMode) ...[
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.photo_camera,
                                key: Key('insurance-card-scanner-photo-mode'),
                                size: 16,
                                color: Colors.amber,
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.backendQrScannerTorch,
                        icon: Icon(
                          _torch ? Icons.flash_on : Icons.flash_off,
                          color: _torch ? Colors.yellow : Colors.white,
                        ),
                        onPressed: controller == null ? null : _toggleTorch,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Camera preview that fills the area.
class _CoverPreview extends StatelessWidget {
  final CameraController controller;

  const _CoverPreview({required this.controller});

  @override
  Widget build(BuildContext context) {
    final size = controller.value.previewSize;
    if (size == null) return const SizedBox.expand();
    return SizedBox.expand(
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: size.shortestSide,
            height: size.longestSide,
            child: CameraPreview(controller),
          ),
        ),
      ),
    );
  }
}

class _CardFramePainter extends CustomPainter {
  final Rect frame;
  final Color color;

  _CardFramePainter({required this.frame, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      frame,
      Radius.circular(frame.width * 0.04),
    );
    canvas.drawPath(
      Path()
        ..addRect(Offset.zero & size)
        ..addRRect(rrect)
        ..fillType = PathFillType.evenOdd,
      Paint()..color = Colors.black54,
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(covariant _CardFramePainter old) =>
      old.frame != frame || old.color != color;
}

// Small "Beta" label.
class _BetaTag extends StatelessWidget {
  final String label;

  const _BetaTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('insurance-card-scanner-beta'),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.amber),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.amber,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _FieldChip extends StatelessWidget {
  final String label;
  final bool done;

  const _FieldChip({required this.label, required this.done});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: done ? Colors.green.withValues(alpha: 0.85) : Colors.white24,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? Icons.check : Icons.more_horiz,
            size: 16,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}

class _CameraErrorView extends StatelessWidget {
  final bool permissionDenied;

  const _CameraErrorView({required this.permissionDenied});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.no_photography, size: 64, color: Colors.white60),
            const SizedBox(height: 16),
            Text(
              permissionDenied
                  ? l10n.backendQrPermissionDenied
                  : l10n.backendQrScannerError,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (permissionDenied) ...[
              const SizedBox(height: 8),
              Text(
                l10n.backendQrPermissionDeniedBody,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
