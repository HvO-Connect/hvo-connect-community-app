import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:signature/signature.dart';
import 'package:image/image.dart' as img;
import '../../notification_bar.dart';
import '../widgets/fillable_field_widget.dart';
import '../widgets/readable_field_widget.dart';
import 'package:flutter/foundation.dart';

class SignatureFieldTemplate extends TemplateField {
  SignatureFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
  }) : super(type: 'Signature');

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Name': name,
      'Type': type,
      'Mandatory': mandatory,
      'AbleToDeactivateMandatory': ableToDeactivateMandatory,
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.protocolTemplateFieldSignatureInfo,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.blueGrey,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class SignatureFieldFillable extends FillableFieldWidget {
  String value;
  final int maxBytes; // Maximum size in bytes.

  SignatureFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
    required this.value,
    this.maxBytes = 50 * 1024,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Value': value.isNotEmpty ? [value] : [],
      'DeactivateMandatory': deactivateMandatory,
    };
  }

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    return SignatureFieldFillableWidget(parent: this, onValueChange: onValueChange!);
  }
}

class SignatureFieldFillableWidget extends StatefulWidget {
  final SignatureFieldFillable parent;
  final Function(String) onValueChange;

  const SignatureFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<SignatureFieldFillableWidget> createState() => _SignatureFieldFillableWidgetState();
}

class _SignatureFieldFillableWidgetState extends State<SignatureFieldFillableWidget> {
  final SignatureController _controller = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  bool _isSaving = false;

  final GlobalKey _signatureRepaintKey = GlobalKey();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;

    ErrorNotification(
      message,
      Icons.error_outline,
    ).show(context);
  }

  // Transparent pixels are always treated as background.
  Future<void> _saveSignature() async {
    setState(() {
      _isSaving = true;
    });

    try {
      if (_controller.isEmpty) {
        _showError(AppLocalizations.of(context)!.signatureEmptyError);
        setState(() {
          _isSaving = false;
        });
        return;
      }

      final boundary = _signatureRepaintKey.currentContext?.findRenderObject();

      if (boundary == null || boundary is! RenderRepaintBoundary) {
        _showError(AppLocalizations.of(context)!.signatureEmptyError);
        setState(() {
          _isSaving = false;
        });
        return;
      }

      final ui.Image capturedImage = await boundary.toImage(pixelRatio: 1.0);
      final byteData = await capturedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (!mounted) return;
      final pngBytes = byteData?.buffer.asUint8List();

      if (pngBytes == null || pngBytes.isEmpty) {
        _showError(AppLocalizations.of(context)!.signatureEmptyError);
        setState(() {
          _isSaving = false;
        });
        return;
      }

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final base64Png = base64Encode(pngBytes);

        if (utf8.encode(base64Png).length > widget.parent.maxBytes * 4) {
          _showError(AppLocalizations.of(context)!.signatureEmptyError);
          setState(() {
            _isSaving = false;
          });
          return;
        }

        widget.parent.value = base64Png;
        widget.onValueChange(widget.parent.value);

        setState(() {
          _isSaving = false;
        });

        return;
      }

      final decoded = img.decodeImage(pngBytes);
      if (decoded == null) {
        _showError(AppLocalizations.of(context)!.signatureEmptyError);
        setState(() {
          _isSaving = false;
        });
        return;
      }

      final w = decoded.width;
      final h = decoded.height;
      final totalBits = w * h;
      final packed = Uint8List((totalBits + 7) ~/ 8);

      final rgba = decoded.getBytes(order: img.ChannelOrder.rgba);

      int bitIndex = 0;
      for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
          final idx = (y * w + x) * 4;
          final r = rgba[idx];
          final g = rgba[idx + 1];
          final b = rgba[idx + 2];
          final a = rgba[idx + 3];

          bool isStroke = false;

          if (a > 8) {
            final alpha = a / 255.0;
            final rr = r * alpha + 255 * (1 - alpha);
            final gg = g * alpha + 255 * (1 - alpha);
            final bb = b * alpha + 255 * (1 - alpha);

            final brightness = 0.299 * rr + 0.587 * gg + 0.114 * bb;
            isStroke = brightness < 245;
          }

          if (isStroke) {
            final byteIndex = bitIndex >> 3;
            final bitInByte = 7 - (bitIndex & 7);
            packed[byteIndex] |= (1 << bitInByte);
          }

          bitIndex++;
        }
      }

      if (packed.length > widget.parent.maxBytes) {
        _showError(AppLocalizations.of(context)!.signatureEmptyError);
        setState(() {
          _isSaving = false;
        });
        return;
      }

      final payload = json.encode({
        'w': w,
        'h': h,
        'b': base64Encode(packed),
      });

      widget.parent.value = payload;
      widget.onValueChange(widget.parent.value);

      setState(() {
        _isSaving = false;
      });
    } catch (e) {
      if (!mounted) return;

      _showError(AppLocalizations.of(context)!.signatureEmptyError);
      setState(() {
        _isSaving = false;
      });
    }
  }

  void _clear() {
    _controller.clear();
    setState(() {
      widget.parent.value = '';
      _isSaving = false;
    });
    widget.onValueChange(widget.parent.value);
  }

  @override
  Widget build(BuildContext context) {
    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final signatureWidth = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : MediaQuery.of(context).size.width - 48;

            const signatureHeight = 100.0;

            return Container(
              height: signatureHeight,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
              ),
              child: RepaintBoundary(
                key: _signatureRepaintKey,
                child: SizedBox(
                  width: signatureWidth,
                  height: signatureHeight,
                  child: Signature(
                    controller: _controller,
                    width: signatureWidth,
                    height: signatureHeight,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveSignature,
              icon: const Icon(Icons.save),
              label: Text(AppLocalizations.of(context)!.saveButton),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: _clear,
              icon: const Icon(Icons.clear),
              label: Text(AppLocalizations.of(context)!.cancel),
            ),
            const SizedBox(width: 8),
            if (_isSaving) const CircularProgressIndicator(),
          ],
        ),
        const SizedBox(height: 8),
        if (widget.parent.value.isNotEmpty)
          SignaturePreview(valueJson: widget.parent.value),
      ],
    );

    return widget.parent.buildBaseFieldWidget(context, fieldContent, onValueChange: (v) {});
  }
}

class SignaturePreview extends StatelessWidget {
  final String valueJson;

  const SignaturePreview({super.key, required this.valueJson});

  @override
  Widget build(BuildContext context) {
    try {
      if (!valueJson.trim().startsWith('{')) {
        final pngBytes = base64Decode(
          valueJson.contains('base64,')
              ? valueJson.split('base64,').last
              : valueJson,
        );

        return Card(
          margin: const EdgeInsets.only(top: 8),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.memory(
              pngBytes,
              fit: BoxFit.contain,
            ),
          ),
        );
      }

      final map = json.decode(valueJson) as Map<String, dynamic>;
      final w = map['w'] as int;
      final h = map['h'] as int;
      final packed = base64Decode(map['b'] as String);

      final image = img.Image(width: w, height: h);
      int bitIndex = 0;
      for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
          final byteIndex = bitIndex >> 3;
          final bitInByte = 7 - (bitIndex & 7);
          final isStroke = (packed[byteIndex] & (1 << bitInByte)) != 0;
          image.setPixelRgba(x, y, isStroke ? 0 : 255, isStroke ? 0 : 255, isStroke ? 0 : 255, 255);
          bitIndex++;
        }
      }

      final png = img.encodePng(image);
      return Card(
        margin: const EdgeInsets.only(top: 8),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SizedBox(
                width: constraints.maxWidth,
                child: AspectRatio(
                  aspectRatio: w / h,
                  child: Image.memory(
                    Uint8List.fromList(png),
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.none,
                  ),
                ),
              );
            },
          ),
        ),
      );
    } catch (_) {
      return const SizedBox.shrink();
    }
  }
}

class SignatureFieldReadable extends ReadableFieldWidget {
  final String value;

  SignatureFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required this.value,
  });

  @override
  Widget buildFieldWidget(BuildContext context) {
    Widget content;
    if (value.isEmpty) {
      content = Text(AppLocalizations.of(context)!.statsEmptyValue, style: Theme.of(context).textTheme.bodyLarge);
    } else {
      try {
        if (!value.trim().startsWith('{')) {
          final pngBytes = base64Decode(
            value.contains('base64,')
                ? value.split('base64,').last
                : value,
          );

          content = Image.memory(
            pngBytes,
            fit: BoxFit.contain,
          );
        } else {
          final map = json.decode(value) as Map<String, dynamic>;
          final w = map['w'] as int;
          final h = map['h'] as int;
          final packed = base64Decode(map['b'] as String);

          final image = img.Image(width: w, height: h);
          int bitIndex = 0;
          for (int y = 0; y < h; y++) {
            for (int x = 0; x < w; x++) {
              final byteIndex = bitIndex >> 3;
              final bitInByte = 7 - (bitIndex & 7);
              final isStroke = (packed[byteIndex] & (1 << bitInByte)) != 0;
              image.setPixelRgba(x, y, isStroke ? 0 : 255, isStroke ? 0 : 255, isStroke ? 0 : 255, 255);
              bitIndex++;
            }
          }
          final png = img.encodePng(image);
          content = AspectRatio(
            aspectRatio: w / h,
            child: Image.memory(
              Uint8List.fromList(png),
              fit: BoxFit.contain,
              filterQuality: FilterQuality.none,
            ),
          );
        }
      } catch (e) {
        content = Text(AppLocalizations.of(context)!.errorDecodingSignature, style: const TextStyle(color: Colors.red));
      }
    }

    return buildBaseFieldWidget(context, content);
  }
}
