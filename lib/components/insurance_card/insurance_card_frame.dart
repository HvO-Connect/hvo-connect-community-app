import 'dart:math';
import 'dart:ui' show Offset, Rect, Size;

import 'package:flutter/foundation.dart';

// Aspect ratio of a card (85.6 x 54 mm).
const double kInsuranceCardAspectRatio = 85.6 / 54;

// Card frame centered in the preview area.
Rect insuranceCardFrameRect(Size area) {
  var width = area.width * 0.9;
  var height = width / kInsuranceCardAspectRatio;
  final maxHeight = area.height * 0.6;
  if (height > maxHeight) {
    height = maxHeight;
    width = height * kInsuranceCardAspectRatio;
  }
  return Rect.fromCenter(
    center: area.center(Offset.zero),
    width: width,
    height: height,
  );
}

// Part of the camera image, with even position and size.
@immutable
class CropRegion {
  final int left;
  final int top;
  final int width;
  final int height;

  const CropRegion(this.left, this.top, this.width, this.height);

  @override
  bool operator ==(Object other) =>
      other is CropRegion &&
      other.left == left &&
      other.top == top &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(left, top, width, height);

  @override
  String toString() => 'CropRegion($left, $top, $width, $height)';
}

int _even(double v) => (v / 2).floor() * 2;

// Maps the card frame from the preview to the camera image.
// Returns null if the frame is outside of the image.
CropRegion? insuranceCardCropRegion({
  required Size area,
  required Rect frame,
  required int imageWidth,
  required int imageHeight,
  required int rotation,
  double margin = 0.08,
}) {
  final w = imageWidth.toDouble();
  final h = imageHeight.toDouble();
  final turned = rotation == 90 || rotation == 270;
  final uprightWidth = turned ? h : w;
  final uprightHeight = turned ? w : h;

  final scale = max(area.width / uprightWidth, area.height / uprightHeight);
  final dx = (area.width - uprightWidth * scale) / 2;
  final dy = (area.height - uprightHeight * scale) / 2;
  final grown = Rect.fromLTRB(
    frame.left - frame.width * margin,
    frame.top - frame.height * margin,
    frame.right + frame.width * margin,
    frame.bottom + frame.height * margin,
  );
  final up = Rect.fromLTRB(
    (grown.left - dx) / scale,
    (grown.top - dy) / scale,
    (grown.right - dx) / scale,
    (grown.bottom - dy) / scale,
  );

  final Rect buffer;
  switch (rotation) {
    case 90:
      buffer = Rect.fromLTRB(up.top, h - up.right, up.bottom, h - up.left);
    case 180:
      buffer = Rect.fromLTRB(
        w - up.right,
        h - up.bottom,
        w - up.left,
        h - up.top,
      );
    case 270:
      buffer = Rect.fromLTRB(w - up.bottom, up.left, w - up.top, up.right);
    default:
      buffer = up;
  }

  final left = _even(buffer.left.clamp(0, w));
  final top = _even(buffer.top.clamp(0, h));
  final right = _even(buffer.right.clamp(0, w));
  final bottom = _even(buffer.bottom.clamp(0, h));
  if (right - left < 2 || bottom - top < 2) return null;
  return CropRegion(left, top, right - left, bottom - top);
}

// Brightness and detail of a camera image.
@immutable
class LumaStats {
  // Average brightness (0 to 255).
  final double mean;

  // Standard deviation of the brightness.
  final double contrast;

  // Average difference between neighboring blocks.
  final double sharpness;

  const LumaStats(this.mean, this.contrast, this.sharpness);

  static const LumaStats empty = LumaStats(0, 0, 0);

  // Whether the image is too dark.
  bool get isDark => mean < 70;

  // Whether the image is sharp enough. Low contrast lowers the limit.
  bool get isSharp => sharpness >= 5 * (contrast / 48).clamp(0.35, 1.0);

  @override
  String toString() =>
      'LumaStats(mean ${mean.toStringAsFixed(0)}, contrast ${contrast.toStringAsFixed(1)}, sharpness ${sharpness.toStringAsFixed(1)})';
}

// Measures brightness and detail of an NV21 image on a grid.
LumaStats nv21LumaStats(Uint8List bytes, int width, int height) {
  if (width < 4 || height < 4 || bytes.length < width * height) return LumaStats.empty;
  int block(int x, int y) {
    final i = y * width + x;
    return bytes[i] + bytes[i + 1] + bytes[i + width] + bytes[i + width + 1];
  }

  var sum = 0.0;
  var sumSquares = 0.0;
  var gradients = 0.0;
  var samples = 0;
  for (var y = 0; y + 3 < height; y += 3) {
    for (var x = 0; x + 3 < width; x += 3) {
      final center = block(x, y);
      gradients += (center - block(x + 2, y)).abs() + (center - block(x, y + 2)).abs();
      final value = center / 4;
      sum += value;
      sumSquares += value * value;
      samples++;
    }
  }
  if (samples == 0) return LumaStats.empty;
  final mean = sum / samples;
  final variance = max(0.0, sumSquares / samples - mean * mean);
  return LumaStats(mean, sqrt(variance), gradients / 4 / samples);
}

// Crops an NV21 image.
Uint8List cropNv21(
  Uint8List bytes,
  int imageHeight,
  int rowStride,
  CropRegion region,
) {
  final out = Uint8List(region.width * region.height * 3 ~/ 2);
  var o = 0;
  for (var y = region.top; y < region.top + region.height; y++) {
    final start = y * rowStride + region.left;
    out.setRange(o, o + region.width, bytes, start);
    o += region.width;
  }
  final uvStart = rowStride * imageHeight;
  for (var y = region.top ~/ 2; y < (region.top + region.height) ~/ 2; y++) {
    final start = uvStart + y * rowStride + region.left;
    out.setRange(o, o + region.width, bytes, start);
    o += region.width;
  }
  return out;
}

// Crops a BGRA image.
Uint8List cropBgra8888(Uint8List bytes, int bytesPerRow, CropRegion region) {
  final rowBytes = region.width * 4;
  final out = Uint8List(rowBytes * region.height);
  for (var y = 0; y < region.height; y++) {
    final start = (region.top + y) * bytesPerRow + region.left * 4;
    out.setRange(y * rowBytes, (y + 1) * rowBytes, bytes, start);
  }
  return out;
}
