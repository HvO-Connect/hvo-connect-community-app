import 'dart:convert';
import 'package:app/components/app_logger.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:app/l10n/gen/app_localizations.dart';
import 'notification_bar.dart';

class DiveraApi {
  static const String baseUrl = 'https://app.divera247.com';

  Future<Map<String, dynamic>?> fetchAlarmDetails({
    required BuildContext context,
    required String alarmId,
    required String accessKey,
  }) async {
    try {
      if (alarmId.isNotEmpty) {
        return await fetchAlarmByForeignId(context, alarmId, accessKey);
      }
      return await fetchLastAlarm(accessKey);
    } catch (e) {
      AppLogger.e('Divera API Fehler: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchLastAlarm(String accessKey) async {
    final uri = Uri.parse('$baseUrl/api/last-alarm').replace(
      queryParameters: {'accesskey': accessKey},
    );

    final response = await http.get(
      uri,
      headers: kIsWeb ? {'Accept': 'application/json'} : {'Content-Type': 'application/json'},
    ).timeout(
      const Duration(seconds: 5),
      onTimeout: () => throw Exception('Timeout beim Abrufen der Divera-Daten'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] == true) {
        return data;
      } else {
        throw Exception('Divera API Fehler: ${data['message'] ?? 'Unbekannter Fehler'}');
      }
    } else {
      throw Exception('HTTP ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>?> fetchAlarmByForeignId(
      BuildContext context,
    String foreignId,
    String accessKey,
  ) async {
    final uri = Uri.parse('$baseUrl/api/v2/alarms').replace(
      queryParameters: {
        'accesskey': accessKey,
      },
    );

    final response = await http.get(
      uri,
      headers: kIsWeb ? {'Accept': 'application/json'} : {'Content-Type': 'application/json'},
    ).timeout(
      const Duration(seconds: 5),
      onTimeout: () => throw Exception('Timeout beim Abrufen der Divera-Daten'),
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body) as Map<String, dynamic>;
      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final items = data['items'] as Map<String, dynamic>;

        for (final alarmEntry in items.values) {
          final alarm = Map<String, dynamic>.from(alarmEntry as Map);

          if (alarm['foreign_id']?.toString().trim() == foreignId.trim()) {
            return {
              'success': true,
              'data': alarm,
            };
          }
        }

        InfoNotification(
          AppLocalizations.of(context)!.alarmWithIdNotFound,
          Icons.error_outline,
        ).show(context);
        return await fetchLastAlarm(accessKey);
      }
    }

    throw Exception('Fehler beim Suchen des Alarms');
  }

  // The date is written as local time without a zone.
  Map<String, String> parseAlarmData(Map<String, dynamic> alarmData) {
    try {
      final data = alarmData['data'] ?? alarmData;

      String formatDate(dynamic timestamp) {
        if (timestamp == null) return '';
        try {
          final date = DateTime.fromMillisecondsSinceEpoch(
            (timestamp is int ? timestamp : int.parse(timestamp.toString())) * 1000
          );
          return LocalDateTimeCodec.encodeDateTime(DateTime(date.year, date.month, date.day, date.hour, date.minute));
        } catch (e) {
          return timestamp.toString();
        }
      }

      String formatVehicles(dynamic vehicles) {
        if (vehicles == null) return '';
        if (vehicles is List) {
          return vehicles
              .map((v) => v is String ? v : (v['name'] ?? v.toString()))
              .join(', ');
        }
        return vehicles.toString();
      }

      return {
        'ID': data['foreign_id']?.toString() ?? data['id']?.toString() ?? '',
        'Meldetext': data['text']?.toString() ?? '',
        'Stichwort': data['title']?.toString() ?? '',
        'Alarmzeit': formatDate(data['date']),
        'Adresse': data['address']?.toString() ?? '',
        'Patientenname': data['patient']?.toString() ?? '',
        'Fahrzeuge': formatVehicles(data['vehicle']),
      };
    } catch (e) {
      AppLogger.e('Fehler beim Parsen der Divera-Daten: $e');
      return {};
    }
  }
}

