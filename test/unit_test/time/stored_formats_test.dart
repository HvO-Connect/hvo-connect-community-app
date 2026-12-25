import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:app/components/alarm_data_importer.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/divera_api.dart';
import 'package:app/components/field_handler/fields/multiple_helper_hours_field.dart';
import 'package:app/components/field_handler/fields/status_times_field.dart';
import 'package:app/components/field_handler/fields/timestamp_field.dart';
import 'package:app/components/field_handler/fields/volume_entry.dart';
import 'package:app/components/notifier/category_change_notifier.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/system_export/models/export_request.dart';

// The stored formats must not change.
void main() {
  final picked = DateTime(2026, 2, 7, 14, 32);

  group('stored formats per field', () {
    test('Date / Personaldata birthday / status date: "yyyy-MM-dd"', () {
      expect(LocalDateTimeCodec.encodeDate(picked), picked.toIso8601String().split('T').first);
      expect(LocalDateTimeCodec.encodeDate(picked), '2026-02-07');
    });

    test('Time: local ISO time part "14:32:00.000"', () {
      expect(LocalDateTimeCodec.encodeTime(picked), picked.toIso8601String().split('T').last);
      expect(LocalDateTimeCodec.encodeTime(picked), '14:32:00.000');
    });

    test('DateTime / vehicle trip / alarm time (manual): local ISO', () {
      expect(LocalDateTimeCodec.encodeDateTime(picked), picked.toIso8601String());
      expect(LocalDateTimeCodec.encodeDateTime(picked), '2026-02-07T14:32:00.000');
    });

    test('Timestamp / protocol date: DateTime.now().toIso8601String() with microseconds', () {
      final now = DateTime.now();
      expect(LocalDateTimeCodec.encodeDateTime(now), now.toIso8601String());
    });

    test('Status times and aid services time: "HH:mm"', () {
      expect(LocalDateTimeCodec.encodeTimeShort(9, 5), '09:05');
      expect(LocalDateTimeCodec.encodeTimeShort(23, 59), '23:59');
    });

    test('BloodGas, GCS, VascularAccess, Ventilation: "yyyy-MM-dd\'T\'HH:mm:ss"', () {
      final withSeconds = DateTime(2026, 2, 7, 14, 32, 9, 500);
      expect(
        LocalDateTimeCodec.encodeDateTimeSeconds(withSeconds),
        DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(withSeconds),
      );
      expect(LocalDateTimeCodec.encodeDateTimeSeconds(withSeconds), '2026-02-07T14:32:09');
    });

    test('Helper hours start/end: local ISO', () {
      expect(
        HelperHourEntry.localIsoFrom(DateTime(2026, 2, 7), const TimeOfDay(hour: 14, minute: 32)),
        '2026-02-07T14:32:00.000',
      );
    });

    test('Volume Time/Start/Stop: local ISO, read back unchanged', () {
      final entry = VolumeEntry(time: picked, start: picked, stop: picked.add(const Duration(minutes: 30)));
      final json = entry.toJson();
      expect(json['Time'], '2026-02-07T14:32:00.000');
      expect(json['Start'], '2026-02-07T14:32:00.000');
      expect(json['Stop'], '2026-02-07T15:02:00.000');

      final back = VolumeEntry.fromJson(json);
      expect(back.time, picked);
      expect(back.toJson()['Stop'], json['Stop']);
    });

    test('Alarm time from Divera and import: local ISO', () {
      final divera = DiveraApi().parseAlarmData({'date': picked.millisecondsSinceEpoch ~/ 1000});
      expect(divera['Alarmzeit'], '2026-02-07T14:32:00.000');
      expect(AlarmDataImporter.parseAlarmTime('07.02.2026 14:32'), '2026-02-07T14:32:00.000');
      expect(AlarmDataImporter.parseAlarmTime('2026-02-07T14:32:00'), '2026-02-07T14:32:00.000');
    });
  });

  group('requests', () {
    test('system export: chosen days as local 00:00 without zone', () {
      final json = ExportRequest(
        scope: 'all',
        dateFrom: DateTime(2026, 2, 7, 15, 45),
        dateTo: DateTime(2026, 2, 15),
      ).toJson();
      expect(json['dateFrom'], '2026-02-07T00:00:00.000');
      expect(json['dateTo'], '2026-02-15T00:00:00.000');
    });

    test('statistics end of day stays 23:59:59.999 local', () {
      expect(LocalDateTimeCodec.encodeDateTime(DateTime(2026, 2, 7, 23, 59, 59, 999)), '2026-02-07T23:59:59.999');
    });
  });

  group('widgets write the same format', () {
    Widget app(Widget child) => MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: ChangeNotifierProvider(create: (_) => MandatoryStatusNotifier(), child: child),
            ),
          ),
        );

    final category = Category(name: 'Einsatz', comment: '', elements: []);

    testWidgets('Timestamp field "set" stores local ISO without zone', (tester) async {
      final field = TimestampFieldFillable(
        category: category,
        id: 'ts',
        name: 'Zeitstempel',
        mandatory: false,
        ableToDeactivateMandatory: false,
        value: '',
      );
      String? emitted;
      await tester.pumpWidget(app(Builder(builder: (c) => field.buildFieldWidget(c, (v) => emitted = v))));
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(emitted, field.value);
      expect(field.value, matches(RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3,6}$')));
    });

    testWidgets('Status times quick set stores "HH:mm" and "yyyy-MM-dd"', (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final field = StatusTimesFieldFillable(
        category: category,
        id: 'status',
        name: 'Statuszeiten',
        mandatory: false,
        ableToDeactivateMandatory: false,
        options: [json.encode({'Name': '', 'Type': 'Datum'})],
        value: [],
      );
      await tester.pumpWidget(app(Builder(builder: (c) => field.buildFieldWidget(c, (_) {}))));
      await tester.pump();

      await tester.tap(find.text('Übernahme'));
      await tester.pump();
      await tester.tap(find.text('Datum').first);
      await tester.pump();

      final values = {
        for (final raw in field.value)
          (json.decode(raw) as Map)['Type']: (json.decode(raw) as Map)['Value'] as String,
      };
      expect(values['Status3'], matches(RegExp(r'^\d{2}:\d{2}$')));
      expect(values['Datum'], LocalDateTimeCodec.encodeDate(DateTime.now()));
    });
  });
}
