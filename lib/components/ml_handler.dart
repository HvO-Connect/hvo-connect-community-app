import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;


class FieldResult {
  final int classIndex;
  final List<List<int>> entries;

  FieldResult({required this.classIndex, required this.entries});

  factory FieldResult.fromJson(Map<String, dynamic> json) {
    return FieldResult(
      classIndex: json['classId'] as int,
      entries: (json['entries'] as List<dynamic>)
          .map<List<int>>((e) => List<int>.from(e as List<dynamic>))
          .toList(),
    );
  }
}



class OpenCVBridge {
  static const _pipeline = MethodChannel('ml_channel');

  static Future<Uint8List> scaleImage(Uint8List originalBytes, {int maxDim = 1280}) async {
    final originalImage = img.decodeImage(originalBytes);
    if (originalImage == null) throw Exception("Bild konnte nicht decodiert werden");

    final width = originalImage.width;
    final height = originalImage.height;

    final scale = maxDim / [width, height].reduce((a, b) => a > b ? a : b);

    if (scale >= 1.0) return originalBytes;

    final resized = img.copyResize(
      originalImage,
      width: (width * scale).round(),
      height: (height * scale).round(),
    );

    return Uint8List.fromList(img.encodeJpg(resized, quality: 90));
  }

  /// Ruft die komplette native Bild-Pipeline auf und bekommt für jedes Feld
  /// das Bild‐Crop und die erkannten Ziffern zurück.
  static Future<List<FieldResult>> runFullPipeline(Uint8List imageBytes) async {
    final raw = await _pipeline.invokeMethod<String>(
      'processImage',
      imageBytes,
    );
    if (raw == null){
      throw Exception('Nothing returned from kotlin pipeline');
    }

    final List<dynamic> list = json.decode(raw) as List<dynamic>;

    //final map = Map<String, dynamic>.from(raw!);
    //final List<dynamic> fieldList = map['fields'];

    return list
        .cast<Map<String, dynamic>>()
        .map((m) => FieldResult.fromJson(m))
        .toList();
  }
}
