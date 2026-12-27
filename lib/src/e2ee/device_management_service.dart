import 'dart:convert';
import 'package:app/components/http_request.dart';
import 'package:app/components/app_logger.dart';

class DeviceInfo {
  final String deviceId;
  final String userId;
  final String registrationId;
  final String identityKey;
  final DateTime createdAt;
  final DateTime? lastUpdated;

  DeviceInfo({
    required this.deviceId,
    required this.userId,
    required this.registrationId,
    required this.identityKey,
    required this.createdAt,
    this.lastUpdated,
  });

  factory DeviceInfo.fromJson(Map<String, dynamic> json) {
    return DeviceInfo(
      deviceId: json['deviceId'].toString(),
      userId: (json['userId'] ?? json['id'] ?? '').toString(),
      registrationId: (json['registrationId'] ?? '').toString(),
      identityKey: (json['identityKey'] ?? '').toString(),
      createdAt: json['registeredAt'] != null
          ? DateTime.parse(json['registeredAt'] as String)
          : (json['createdAt'] != null
              ? DateTime.parse(json['createdAt'] as String)
              : DateTime.now()),
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'deviceId': deviceId,
      'userId': userId,
      'registrationId': registrationId,
      'identityKey': identityKey,
      'createdAt': createdAt.toIso8601String(),
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }
}

class DeviceManagementException implements Exception {
  final String message;
  final int? statusCode;

  DeviceManagementException(this.message, {this.statusCode});

  @override
  String toString() => 'DeviceManagementException: $message (Status: $statusCode)';
}

class DeviceManagementService {

  Future<Map<String, dynamic>> getPreKeyBundle({
    required String userId,
    required int deviceId,
  }) async {
    try {
      AppLogger.d('[Device] Lade PreKey Bundle für $userId:$deviceId');

      final response = await HttpRequest().sendRequest(
        method: HttpMethod.GET,
        endpoint: '/device/prekeys/$userId',
        queryParameters: {
          'deviceId': deviceId,
        },
        fastFailIfOffline: true
      );

      final parsed = jsonDecode(response.body);
      if (parsed is! Map<String, dynamic>) {
        throw DeviceManagementException('Ungültiges PreKey-Bundle Format');
      }

      return parsed;
    }  catch (e) {
      throw DeviceManagementException(
        'Fehler beim Laden des PreKey Bundle: $e',
      );
    }
  }
}

