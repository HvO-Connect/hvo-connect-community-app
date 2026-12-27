import 'dart:convert';
import 'package:app/components/app_logger.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/src/db/database_service.dart';
import 'package:flutter/material.dart';
import 'package:app/components/saver/protocol_template_fill_related/backend_protocol_saver.dart';
import 'notifier/online_status_notifier.dart';

class AlarmDataImporter {
  static Map<String, String> getFieldMapping(String source) {
    switch (source.toLowerCase()) {
      case 'divera':
        return {
          'id': 'ID',
          'alarmtext': 'Meldetext',
          'shorttext': 'Stichwort',
          'alarmtime': 'Alarmzeit',
          'street': 'Adresse',
          'number': 'Adresse',
          'postcode': 'Adresse',
          'city': 'Adresse',
          'patient': 'Patientenname',
          'vehicles': 'Fahrzeuge',
        };
      case 'alamos':
        return {
          'id': 'ID',
          'message': 'Meldetext',
          'keyword': 'Stichwort',
          'time': 'Alarmzeit',
          'street': 'Adresse',
          'number': 'Adresse',
          'postcode': 'Adresse',
          'city': 'Adresse',
          'patient': 'Patientenname',
          'units': 'Fahrzeuge',
        };
      default:
        return {};
    }
  }

  // External values are absolute times and are converted to the local time.
  static String? parseAlarmTime(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty) return null;

    try {
      final dt = DateTime.parse(timeStr);
      return LocalDateTimeCodec.encodeDateTime(dt);
    } catch (e) {
      try {
        final parts = timeStr.split(' ');
        if (parts.length >= 2) {
          final dateParts = parts[0].split('.');
          final timeParts = parts[1].split(':');

          if (dateParts.length == 3 && timeParts.length >= 2) {
            final day = int.parse(dateParts[0]);
            final month = int.parse(dateParts[1]);
            final year = int.parse(dateParts[2]);
            final hour = int.parse(timeParts[0]);
            final minute = int.parse(timeParts[1]);
            final second = timeParts.length > 2 ? int.parse(timeParts[2]) : 0;

            final dt = DateTime(year, month, day, hour, minute, second);
            return LocalDateTimeCodec.encodeDateTime(dt);
          }
        }
      } catch (e2) {
        AppLogger.e('Could not parse alarm time: $timeStr, error: $e2');
      }
    }

    return null;
  }

  static String parseVehicles(String? vehiclesStr) {
    if (vehiclesStr == null || vehiclesStr.isEmpty) return '';

    if (vehiclesStr.contains(', ')) return vehiclesStr;

    if (vehiclesStr.contains(',')) {
      return vehiclesStr.split(',').map((v) => v.trim()).join(', ');
    }

    return vehiclesStr;
  }

  // Currently not in use.
  static Future<void> createDraftWithAlarmData({
    required BuildContext context,
    required String templateId,
    required String groupId,
    required Map<String, String> alarmData,
    required String importSource,
  }) async {
    try {
      final coll = await DatabaseService().collection;
      final templateBox = await coll.openSmartMapBox('fillable_protocol_templates');
      final protocolBox = await coll.openSmartMapBox('protocols');

      final template = await templateBox.get(templateId);
      if (template == null) {
        throw Exception('Template not found: $templateId');
      }

      final fieldMapping = getFieldMapping(importSource);
      final schema = template['templateModel']['Schema'];
      final version = template['version'];

      final protocolSchema = schema.map((category) {
        final elements = (category['Elements'] as List<dynamic>).map((element) {
          final elementType = element['Type'];

          if (elementType == 'AlarmAutofill') {
            final options = element['Options'] as List<dynamic>? ?? [];
            final filledElements = <String>[];

            for (var optionJson in options) {
              final option = json.decode(optionJson);
              final optionType = option['Type'] as String;
              final optionName = option['Name'] as String;

              String? value;
              for (var entry in fieldMapping.entries) {
                if (entry.value == optionType && alarmData.containsKey(entry.key)) {
                  if (optionType == 'Adresse') {
                    final street = alarmData['street'] ?? '';
                    final number = alarmData['number'] ?? '';
                    final postcode = alarmData['postcode'] ?? '';
                    final city = alarmData['city'] ?? '';

                    final streetPart = [street, number].where((s) => s.isNotEmpty).join(' ').trim();
                    final cityPart = [postcode, city].where((s) => s.isNotEmpty).join(', ').trim();

                    final assembled = [if (streetPart.isNotEmpty) streetPart, if (cityPart.isNotEmpty) cityPart].join(' ').trim();
                    value = assembled;
                  } else {
                    value = alarmData[entry.key];

                    if (optionType == 'Alarmzeit') {
                      value = parseAlarmTime(value);
                    } else if (optionType == 'Fahrzeuge') {
                      value = parseVehicles(value);
                    }
                  }

                  break;
                }
              }

              filledElements.add(json.encode({
                'Name': optionName,
                'Type': optionType,
                'Value': value ?? '',
              }));
            }

            return {
              'ID': element['ID'],
              'Value': filledElements,
              'DeactivateMandatory': false,
            };
          } else {
            return {
              'ID': element['ID'],
              'Value': [],
              'DeactivateMandatory': false,
            };
          }
        }).toList();

        return {
          'Name': category['Name'] ?? '',
          'comment': category['comment'] ?? '',
          'Elements': elements,
        };
      }).toList();

      final protocol = {
        'id': templateId,
        'version': version,
        'markAsDraft': true,
        'Schema': protocolSchema,
        'date': LocalDateTimeCodec.encodeDateTime(DateTime.now()),
        'State': 0,
        'groupIds': [groupId],
        'importTimestamp': LocalDateTimeCodec.encodeDateTime(DateTime.now()),
      };
      final backendOk = await OnlineStatusNotifier().checkIfSystemIsOnline();
      if (backendOk) {
        await protocolBox.put(templateId, protocol);
        await BackendProtocolSaver().sendProtocol(
          context,
          templateId,
          null,
          '1',
          markAsDraft: true,
        );
      } else {
        final unsafedBox = await coll.openSmartMapBox('unsafed_protocols');
        final localId = protocol['localId'];
        final String uniqueId;
        if (localId == null) {
          uniqueId = '$templateId\u241EDELIM\u241E${DateTime.now().millisecondsSinceEpoch}';
          protocol['localId'] = uniqueId;
        } else {
          uniqueId = localId;
        }

        await unsafedBox.put(uniqueId, protocol);
      }
      AppLogger.i('Alarm import draft created: $protocol');
    } catch (e) {
      rethrow;
    }
  }
}
