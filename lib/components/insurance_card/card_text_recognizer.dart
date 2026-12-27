import 'package:flutter/services.dart';

import 'insurance_card_parser.dart';

// Pixel format of the image.
enum CardImageFormat { nv21, bgra8888 }

// Text recognition on the device. Available on Android and iOS only.
class CardTextRecognizer {
  static const MethodChannel _channel = MethodChannel('card_text_recognition');

  // Text lines of an image. The rotation turns the image upright.
  Future<List<OcrLine>> process({
    required Uint8List bytes,
    required int width,
    required int height,
    required int bytesPerRow,
    required int rotation,
    required CardImageFormat format,
    bool averageDarkFrames = false,
  }) async {
    final lines = await _channel.invokeListMethod<Object?>('process', {
      'bytes': bytes,
      'width': width,
      'height': height,
      'bytesPerRow': bytesPerRow,
      'rotation': rotation,
      'format': format.name,
      'average': averageDarkFrames,
    });
    return _lines(lines);
  }

  // Text lines of a photo file. Only the card area is read.
  // The file is deleted afterwards.
  Future<List<OcrLine>> processFile({
    required String path,
    required Size area,
    required Rect frame,
    double margin = 0.15,
  }) async {
    final lines = await _channel.invokeListMethod<Object?>('processFile', {
      'path': path,
      'areaWidth': area.width,
      'areaHeight': area.height,
      'frameLeft': frame.left,
      'frameTop': frame.top,
      'frameRight': frame.right,
      'frameBottom': frame.bottom,
      'margin': margin,
    });
    return _lines(lines);
  }

  // Releases the native recognizer.
  Future<void> close() => _channel.invokeMethod<void>('close');

  static List<OcrLine> _lines(List<Object?>? lines) => [
    for (final line in lines ?? const [])
      if (_line(line) case final OcrLine parsed) parsed,
  ];

  static OcrLine? _line(Object? data) {
    if (data is! Map) return null;
    final text = data['text'];
    final left = data['left'];
    final top = data['top'];
    final right = data['right'];
    final bottom = data['bottom'];
    if (text is! String || left is! num || top is! num || right is! num || bottom is! num) return null;
    return OcrLine(text, Rect.fromLTRB(left.toDouble(), top.toDouble(), right.toDouble(), bottom.toDouble()));
  }
}
