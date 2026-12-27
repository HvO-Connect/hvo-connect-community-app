import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/notification_bar.dart';

// Button that opens the QR scanner and returns the result.
class BackendServiceQrScannerButton extends StatelessWidget {
  final void Function(String) onScanned;

  const BackendServiceQrScannerButton({
    super.key,
    required this.onScanned,
  });

  @override
  Widget build(BuildContext context) {
    final tooltip = AppLocalizations.of(context)!.backendQrScanButton;
    return Semantics(
      label: tooltip,
      button: true,
      child: Tooltip(
        message: tooltip,
        child: IconButton(
          key: const Key('backend-service-qr-button'),
          icon: const Icon(Icons.qr_code_scanner),
          onPressed: () async {
            final result = await Navigator.push<String>(
              context,
              MaterialPageRoute(
                builder: (_) => const BackendServiceQrScannerPage(),
                fullscreenDialog: true,
              ),
            );
            if (result != null && result.isNotEmpty) {
              onScanned(result);
            }
          },
        ),
      ),
    );
  }
}

// QR scanner. Returns the value, or null on cancel.
// Tests can replace the camera with their own widget.
class BackendServiceQrScannerPage extends StatefulWidget {
  final Widget Function(void Function(String) onScan)? scannerBuilder;

  const BackendServiceQrScannerPage({super.key, this.scannerBuilder});

  @override
  State<BackendServiceQrScannerPage> createState() =>
      _BackendServiceQrScannerPageState();
}

class _BackendServiceQrScannerPageState
    extends State<BackendServiceQrScannerPage> {
  MobileScannerController? _controller;
  bool _scanned = false; // Prevents a second scan.

  @override
  void initState() {
    super.initState();
    if (widget.scannerBuilder == null) {
      _controller = MobileScannerController(
        facing: CameraFacing.back,
        torchEnabled: false,
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  // Called when the camera finds a code.
  void _onDetect(BarcodeCapture capture) {
    if (_scanned) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue)
        .firstWhere((v) => v != null && v.trim().isNotEmpty, orElse: () => null);
    if (raw == null) return;
    _handleScan(raw);
  }

  // Shows the scanned value for confirmation.
  void _handleScan(String value) {
    if (_scanned) return;
    if (!mounted) return;
    setState(() => _scanned = true);
    _controller?.stop();
    _showResultDialog(value);
  }

  void _showResultDialog(String value) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _QrResultDialog(
        scannedValue: value,
        onUse: () {
          Navigator.of(context).pop();
          Navigator.of(context).pop(value);
        },
        onRescan: () {
          Navigator.of(context).pop();
          setState(() => _scanned = false);
          _controller?.start();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (widget.scannerBuilder != null) {
      return Scaffold(
        key: const Key('backend-service-qr-scanner'),
        appBar: AppBar(
          title: Text(l10n.backendQrScannerTitle),
          leading: IconButton(
            key: const Key('backend-service-qr-close'),
            tooltip: l10n.backendQrScannerClose,
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
          automaticallyImplyLeading: false,
        ),
        body: widget.scannerBuilder!(_handleScan),
      );
    }

    return Scaffold(
      key: const Key('backend-service-qr-scanner'),
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller!,
            onDetect: _onDetect,
            errorBuilder: (context, error) => _PermissionDeniedView(
              isDenied: error.errorCode == MobileScannerErrorCode.permissionDenied,
            ),
          ),

          const _ScanOverlay(),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    key: const Key('backend-service-qr-close'),
                    tooltip: l10n.backendQrScannerClose,
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      l10n.backendQrScannerTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ValueListenableBuilder<MobileScannerState>(
                      valueListenable: _controller!,
                      builder: (_, state, _) => Semantics(
                        label: l10n.backendQrScannerTorch,
                        button: true,
                        child: Tooltip(
                          message: l10n.backendQrScannerTorch,
                          child: IconButton(
                            key: const Key('backend-service-qr-torch'),
                            iconSize: 30,
                            icon: Icon(
                              state.torchState == TorchState.on
                                  ? Icons.flash_on
                                  : Icons.flash_off,
                              color: state.torchState == TorchState.on
                                  ? Colors.yellow
                                  : Colors.white,
                            ),
                            onPressed: () => _controller!.toggleTorch(),
                          ),
                        ),
                      ),
                    ),
                    Semantics(
                      label: l10n.backendQrScannerSwitchCamera,
                      button: true,
                      child: Tooltip(
                        message: l10n.backendQrScannerSwitchCamera,
                        child: IconButton(
                          key: const Key('backend-service-qr-switch-camera'),
                          iconSize: 30,
                          icon: const Icon(
                            Icons.flip_camera_ios,
                            color: Colors.white,
                          ),
                          onPressed: () => _controller!.switchCamera(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionDeniedView extends StatelessWidget {
  final bool isDenied;

  const _PermissionDeniedView({this.isDenied = true});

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
              isDenied
                  ? l10n.backendQrPermissionDenied
                  : l10n.backendQrScannerError,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            if (isDenied) ...[
              const SizedBox(height: 8),
              Text(
                l10n.backendQrPermissionDeniedBody,
                style:
                    const TextStyle(color: Colors.white70, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScanOverlay extends StatelessWidget {
  const _ScanOverlay();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ScanAreaPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _ScanAreaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final side = size.width * 0.70;
    final left = (size.width - side) / 2;
    final top = (size.height - side) / 2 - 40;
    final rect = Rect.fromLTWH(left, top, side, side);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(12));

    canvas.drawPath(
      Path()
        ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
        ..addRRect(rrect)
        ..fillType = PathFillType.evenOdd,
      Paint()..color = Colors.black54,
    );

    const markerLen = 24.0;
    final cp = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(rect.left, rect.top + markerLen), Offset(rect.left, rect.top), cp);
    canvas.drawLine(Offset(rect.left, rect.top), Offset(rect.left + markerLen, rect.top), cp);
    canvas.drawLine(Offset(rect.right - markerLen, rect.top), Offset(rect.right, rect.top), cp);
    canvas.drawLine(Offset(rect.right, rect.top), Offset(rect.right, rect.top + markerLen), cp);
    canvas.drawLine(Offset(rect.left, rect.bottom - markerLen), Offset(rect.left, rect.bottom), cp);
    canvas.drawLine(Offset(rect.left, rect.bottom), Offset(rect.left + markerLen, rect.bottom), cp);
    canvas.drawLine(Offset(rect.right - markerLen, rect.bottom), Offset(rect.right, rect.bottom), cp);
    canvas.drawLine(Offset(rect.right, rect.bottom), Offset(rect.right, rect.bottom - markerLen), cp);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _QrResultDialog extends StatelessWidget {
  final String scannedValue;
  final VoidCallback onUse;
  final VoidCallback onRescan;

  const _QrResultDialog({
    required this.scannedValue,
    required this.onUse,
    required this.onRescan,
  });

  bool get _isUrl =>
      scannedValue.startsWith('http://') ||
      scannedValue.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.backendQrResultTitle),
      content: SelectableText(
        scannedValue,
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: scheme.onSurfaceVariant),
      ),
      actions: [
        if (_isUrl)
          TextButton.icon(
            onPressed: () async {
              final uri = Uri.tryParse(scannedValue);
              if (uri != null) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text(l10n.backendQrResultOpen),
          ),
        TextButton.icon(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: scannedValue));
            if (!context.mounted) return;
            InfoNotification(
              l10n.urlCopiedNotification,
              Icons.info_outline,
            ).show(context);
          },
          icon: const Icon(Icons.copy, size: 18),
          label: Text(l10n.backendQrResultCopy),
        ),
        TextButton.icon(
          onPressed: () => SharePlus.instance.share(ShareParams(text: scannedValue)),
          icon: const Icon(Icons.share, size: 18),
          label: Text(l10n.backendQrResultShare),
        ),
        TextButton(
          onPressed: onRescan,
          child: Text(l10n.backendQrResultRescan),
        ),
        FilledButton(
          onPressed: onUse,
          child: Text(l10n.backendQrResultUse),
        ),
      ],
    );
  }
}
