import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:app/components/address_book/address_take_over_button.dart';
import 'package:app/components/address_book/protocol_address.dart';
import 'package:app/components/alarm_data_importer.dart';
import 'package:app/components/divera_api.dart';
import 'package:app/components/field_handler/fields/alarm_autofill.dart';
import 'package:app/components/field_handler/fields/personal_data_field.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/notifier/category_change_notifier.dart';
import 'package:app/l10n/gen/app_localizations.dart';

void main() {
  group('AlarmAutofillFieldTemplate', () {
    test('should create instance with required parameters', () {
      final field = AlarmAutofillFieldTemplate(
        name: 'Test Alarm',
        id: 'alarm_1',
        mandatory: true,
        ableToDeactivateMandatory: false,
        options: [],
      );

      expect(field.name, 'Test Alarm');
      expect(field.id, 'alarm_1');
      expect(field.type, 'AlarmAutofill');
      expect(field.mandatory, true);
      expect(field.ableToDeactivateMandatory, false);
      expect(field.options, isEmpty);
    });

    test('should serialize to JSON correctly', () {
      final options = [
        json.encode({'Name': 'Meldetext', 'Type': 'Meldetext'}),
        json.encode({'Name': 'Adresse', 'Type': 'Adresse'}),
      ];

      final field = AlarmAutofillFieldTemplate(
        name: 'Alarm Fields',
        id: 'alarm_2',
        mandatory: false,
        ableToDeactivateMandatory: true,
        options: options,
      );

      final jsonMap = field.toJson();

      expect(jsonMap['ID'], 'alarm_2');
      expect(jsonMap['Name'], 'Alarm Fields');
      expect(jsonMap['Type'], 'AlarmAutofill');
      expect(jsonMap['Mandatory'], false);
      expect(jsonMap['AbleToDeactivateMandatory'], true);
      expect(jsonMap['Options'], options);
    });

    test('should handle all available field types', () {
      final allFieldTypes = [
        'ID',
        'Meldetext',
        'Stichwort',
        'Alarmzeit',
        'Adresse',
        'Patientenname',
        'Fahrzeuge',
      ];

      final options = allFieldTypes
          .map((type) => json.encode({'Name': type, 'Type': type}))
          .toList();

      final field = AlarmAutofillFieldTemplate(
        name: 'Complete Alarm',
        id: 'alarm_complete',
        mandatory: true,
        ableToDeactivateMandatory: false,
        options: options,
      );

      expect(field.options.length, 7);

      for (int i = 0; i < allFieldTypes.length; i++) {
        final decoded = json.decode(field.options[i]);
        expect(decoded['Type'], allFieldTypes[i]);
      }
    });

    test('should handle custom field names', () {
      final options = [
        json.encode({'Name': 'Einsatz-ID', 'Type': 'ID'}),
        json.encode({'Name': 'Einsatzort', 'Type': 'Adresse'}),
      ];

      final field = AlarmAutofillFieldTemplate(
        name: 'Custom Names',
        id: 'alarm_custom',
        mandatory: false,
        ableToDeactivateMandatory: true,
        options: options,
      );

      final decoded1 = json.decode(field.options[0]);
      final decoded2 = json.decode(field.options[1]);

      expect(decoded1['Name'], 'Einsatz-ID');
      expect(decoded1['Type'], 'ID');
      expect(decoded2['Name'], 'Einsatzort');
      expect(decoded2['Type'], 'Adresse');
    });
  });

  group('AlarmAutofillFieldFillable', () {
    test('should create instance with required parameters', () {
      final options = [
        json.encode({'Name': 'ID', 'Type': 'ID'}),
        json.encode({'Name': 'Stichwort', 'Type': 'Stichwort'}),
      ];

      final value = [
        json.encode({'Name': 'ID', 'Type': 'ID', 'Value': '12345'}),
        json.encode({'Name': 'Stichwort', 'Type': 'Stichwort', 'Value': 'B1'}),
      ];

      final category = Category(name: 'Einsatz', comment: '', elements: []);

      final field = AlarmAutofillFieldFillable(
        category: category,
        id: 'alarm_fillable_1',
        name: 'Alarm Data',
        mandatory: true,
        ableToDeactivateMandatory: false,
        deactivateMandatory: false,
        options: options,
        value: value,
      );

      expect(field.id, 'alarm_fillable_1');
      expect(field.name, 'Alarm Data');
      expect(field.category.name, 'Einsatz');
      expect(field.mandatory, true);
      expect(field.options.length, 2);
      expect(field.value.length, 2);
    });

    test('should serialize to JSON correctly', () {
      final value = [
        json.encode({'Name': 'Meldetext', 'Type': 'Meldetext', 'Value': 'Brand'}),
        json.encode({'Name': 'Adresse', 'Type': 'Adresse', 'Value': 'Hauptstraße 1'}),
      ];

      final category = Category(name: 'Einsatz', comment: '', elements: []);

      final field = AlarmAutofillFieldFillable(
        category: category,
        id: 'alarm_fillable_2',
        name: 'Einsatzdaten',
        mandatory: false,
        ableToDeactivateMandatory: true,
        deactivateMandatory: true,
        options: [],
        value: value,
      );

      final jsonMap = field.toJson();

      expect(jsonMap['ID'], 'alarm_fillable_2');
      expect(jsonMap['Value'], value);
      expect(jsonMap['DeactivateMandatory'], true);
    });

    test('should handle empty values', () {
      final category = Category(name: 'Test', comment: '', elements: []);

      final field = AlarmAutofillFieldFillable(
        category: category,
        id: 'alarm_empty',
        name: 'Empty Alarm',
        mandatory: false,
        ableToDeactivateMandatory: false,
        options: [],
        value: [],
      );

      expect(field.value, isEmpty);

      final jsonMap = field.toJson();
      expect(jsonMap['Value'], isEmpty);
    });

    test('should handle multiple vehicle entries correctly', () {
      final value = [
        json.encode({
          'Name': 'Fahrzeuge',
          'Type': 'Fahrzeuge',
          'Value': 'LF1, DLK, ELW',
        }),
      ];

      final category = Category(name: 'Einsatz', comment: '', elements: []);

      final field = AlarmAutofillFieldFillable(
        category: category,
        id: 'alarm_vehicles',
        name: 'Fahrzeuge',
        mandatory: false,
        ableToDeactivateMandatory: false,
        options: [],
        value: value,
      );

      final decoded = json.decode(field.value.first);
      final vehicles = decoded['Value'].toString().split(', ');

      expect(vehicles.length, 3);
      expect(vehicles, contains('LF1'));
      expect(vehicles, contains('DLK'));
      expect(vehicles, contains('ELW'));
    });

    test('should handle single vehicle entry', () {
      final value = [
        json.encode({
          'Name': 'Fahrzeuge',
          'Type': 'Fahrzeuge',
          'Value': 'LF1',
        }),
      ];

      final category = Category(name: 'Einsatz', comment: '', elements: []);

      final field = AlarmAutofillFieldFillable(
        category: category,
        id: 'alarm_single_vehicle',
        name: 'Fahrzeuge',
        mandatory: false,
        ableToDeactivateMandatory: false,
        options: [],
        value: value,
      );

      final decoded = json.decode(field.value.first);
      expect(decoded['Value'], 'LF1');
    });

    test('should handle empty vehicle list', () {
      final value = [
        json.encode({
          'Name': 'Fahrzeuge',
          'Type': 'Fahrzeuge',
          'Value': '',
        }),
      ];

      final category = Category(name: 'Einsatz', comment: '', elements: []);

      final field = AlarmAutofillFieldFillable(
        category: category,
        id: 'alarm_no_vehicles',
        name: 'Fahrzeuge',
        mandatory: false,
        ableToDeactivateMandatory: false,
        options: [],
        value: value,
      );

      final decoded = json.decode(field.value.first);
      expect(decoded['Value'], '');
    });

    test('should handle alarm time in ISO format', () {
      final alarmTime = DateTime(2024, 1, 15, 14, 30);
      final value = [
        json.encode({
          'Name': 'Alarmzeit',
          'Type': 'Alarmzeit',
          'Value': alarmTime.toIso8601String(),
        }),
      ];

      final category = Category(name: 'Einsatz', comment: '', elements: []);

      final field = AlarmAutofillFieldFillable(
        category: category,
        id: 'alarm_time',
        name: 'Zeit',
        mandatory: true,
        ableToDeactivateMandatory: false,
        options: [],
        value: value,
      );

      final decoded = json.decode(field.value.first);
      final parsedTime = DateTime.parse(decoded['Value']);

      expect(parsedTime.year, 2024);
      expect(parsedTime.month, 1);
      expect(parsedTime.day, 15);
      expect(parsedTime.hour, 14);
      expect(parsedTime.minute, 30);
    });

    test('should handle all field types together', () {
      final alarmTime = DateTime(2026, 2, 8, 10, 30);
      final value = [
        json.encode({'Name': 'ID', 'Type': 'ID', 'Value': 'E-2026-001'}),
        json.encode({'Name': 'Meldetext', 'Type': 'Meldetext', 'Value': 'Brand in Wohnhaus'}),
        json.encode({'Name': 'Stichwort', 'Type': 'Stichwort', 'Value': 'B3'}),
        json.encode({'Name': 'Alarmzeit', 'Type': 'Alarmzeit', 'Value': alarmTime.toIso8601String()}),
        json.encode({'Name': 'Adresse', 'Type': 'Adresse', 'Value': 'Hauptstraße 123\n12345 Musterstadt'}),
        json.encode({'Name': 'Patientenname', 'Type': 'Patientenname', 'Value': 'Max Mustermann'}),
        json.encode({'Name': 'Fahrzeuge', 'Type': 'Fahrzeuge', 'Value': 'LF1, DLK, ELW'}),
      ];

      final category = Category(name: 'Einsatz', comment: '', elements: []);

      final field = AlarmAutofillFieldFillable(
        category: category,
        id: 'alarm_complete',
        name: 'Kompletter Alarm',
        mandatory: true,
        ableToDeactivateMandatory: false,
        options: [],
        value: value,
      );

      expect(field.value.length, 7);

      final decodedId = json.decode(field.value[0]);
      expect(decodedId['Type'], 'ID');
      expect(decodedId['Value'], 'E-2026-001');

      final decodedMeldetext = json.decode(field.value[1]);
      expect(decodedMeldetext['Type'], 'Meldetext');
      expect(decodedMeldetext['Value'], 'Brand in Wohnhaus');

      final decodedVehicles = json.decode(field.value[6]);
      expect(decodedVehicles['Type'], 'Fahrzeuge');
      final vehicles = decodedVehicles['Value'].toString().split(', ');
      expect(vehicles.length, 3);
    });

    test('should handle multiline address field', () {
      final value = [
        json.encode({
          'Name': 'Adresse',
          'Type': 'Adresse',
          'Value': 'Hauptstraße 123\n12345 Musterstadt\nDeutschland',
        }),
      ];

      final category = Category(name: 'Einsatz', comment: '', elements: []);

      final field = AlarmAutofillFieldFillable(
        category: category,
        id: 'alarm_address',
        name: 'Adresse',
        mandatory: false,
        ableToDeactivateMandatory: false,
        options: [],
        value: value,
      );

      final decoded = json.decode(field.value.first);
      expect(decoded['Value'], contains('\n'));
      expect(decoded['Value'], contains('Hauptstraße 123'));
      expect(decoded['Value'], contains('Musterstadt'));
    });

    test('should handle deactivate mandatory correctly', () {
      final value = [
        json.encode({'Name': 'ID', 'Type': 'ID', 'Value': ''}),
      ];

      final category = Category(name: 'Einsatz', comment: '', elements: []);

      final field = AlarmAutofillFieldFillable(
        category: category,
        id: 'alarm_deactivated',
        name: 'Deaktiviert',
        mandatory: true,
        ableToDeactivateMandatory: true,
        deactivateMandatory: true,
        options: [],
        value: value,
      );

      expect(field.mandatory, true);
      expect(field.ableToDeactivateMandatory, true);
      expect(field.deactivateMandatory, true);

      final jsonMap = field.toJson();
      expect(jsonMap['DeactivateMandatory'], true);
    });
  });

  group('AlarmDataImporter.parseAlarmTime', () {
    final zoneSuffix = RegExp(r'(Z|[+-]\d{2}:?\d{2})$');

    test('"Z" value is stored as local time without zone', () {
      const utc = '2026-02-07T13:32:00.000Z';
      final result = AlarmDataImporter.parseAlarmTime(utc)!;

      expect(result, isNot(matches(zoneSuffix)));
      expect(result, DateTime.parse(utc).toLocal().toIso8601String());
      expect(DateTime.parse(result).isAtSameMomentAs(DateTime.parse(utc)), isTrue);
    });

    test('offset value is stored as local time without zone', () {
      const withOffset = '2026-02-07T18:32:00+04:00';
      final result = AlarmDataImporter.parseAlarmTime(withOffset)!;

      expect(result, isNot(matches(zoneSuffix)));
      expect(DateTime.parse(result).isAtSameMomentAs(DateTime.parse(withOffset)), isTrue);
    });

    test('value without zone keeps its time', () {
      expect(AlarmDataImporter.parseAlarmTime('2026-02-07T14:32:00'), '2026-02-07T14:32:00.000');
      expect(AlarmDataImporter.parseAlarmTime('07.02.2026 14:32'), '2026-02-07T14:32:00.000');
    });

    test('empty or unparsable value returns null', () {
      expect(AlarmDataImporter.parseAlarmTime(null), isNull);
      expect(AlarmDataImporter.parseAlarmTime(''), isNull);
      expect(AlarmDataImporter.parseAlarmTime('kein Datum'), isNull);
    });
  });

  group('DiveraApi.parseAlarmData Alarmzeit', () {
    final zoneSuffix = RegExp(r'(Z|[+-]\d{2}:?\d{2})$');

    int unixSeconds(DateTime local) => local.millisecondsSinceEpoch ~/ 1000;

    test('day > 12 is stored as local ISO time without zone', () {
      final data = DiveraApi().parseAlarmData({
        'data': {'date': unixSeconds(DateTime(2026, 2, 15, 14, 32, 17))},
      });

      expect(data['Alarmzeit'], '2026-02-15T14:32:00.000');
      expect(data['Alarmzeit'], isNot(matches(zoneSuffix)));
    });

    test('day <= 12 keeps day and month (no dd.MM / MM.dd mix-up)', () {
      final data = DiveraApi().parseAlarmData({
        'date': unixSeconds(DateTime(2026, 2, 7, 9, 5)).toString(),
      });

      expect(data['Alarmzeit'], '2026-02-07T09:05:00.000');
      final parsed = DateTime.parse(data['Alarmzeit']!);
      expect(parsed.month, 2);
      expect(parsed.day, 7);
    });

    test('missing date stays empty', () {
      expect(DiveraApi().parseAlarmData({'data': {}})['Alarmzeit'], '');
    });
  });

  group('AlarmAutofillFieldFillableWidget', () {
    Future<void> pumpAlarmTime(WidgetTester tester, String storedValue) async {
      final field = AlarmAutofillFieldFillable(
        category: Category(name: 'Einsatz', comment: '', elements: []),
        id: 'alarm_time',
        name: 'Alarm',
        mandatory: false,
        ableToDeactivateMandatory: false,
        options: [json.encode({'Name': 'Alarmzeit', 'Type': 'Alarmzeit'})],
        value: [json.encode({'Name': 'Alarmzeit', 'Type': 'Alarmzeit', 'Value': storedValue})],
      );

      await tester.pumpWidget(MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ChangeNotifierProvider(
              create: (_) => MandatoryStatusNotifier(),
              child: Builder(builder: (context) => field.buildFieldWidget(context, (_) {})),
            ),
          ),
        ),
      ));
      await tester.pump();
    }

    testWidgets('legacy "Z" alarm time is shown in local time', (tester) async {
      const utc = '2026-02-07T13:32:00.000Z';
      await pumpAlarmTime(tester, utc);

      final expected = DateFormat('dd.MM.yyyy HH:mm').format(DateTime.parse(utc).toLocal());
      expect(find.text(expected), findsOneWidget);
    });

    testWidgets('imported ISO alarm time (day > 12) is shown as dd.MM.yyyy HH:mm', (tester) async {
      await pumpAlarmTime(tester, '2026-02-15T14:32:00.000');
      expect(find.text('15.02.2026 14:32'), findsOneWidget);
    });

    testWidgets('imported ISO alarm time (day <= 12) is shown as dd.MM.yyyy HH:mm', (tester) async {
      await pumpAlarmTime(tester, '2026-02-07T09:05:00.000');
      expect(find.text('07.02.2026 09:05'), findsOneWidget);
    });
  });

  group('Readable view (PersonalDataFieldReadable with isAlarm)', () {
    Future<void> pumpReadable(WidgetTester tester, String alarmTime, {bool isAlarm = true}) async {
      final field = PersonalDataFieldReadable(
        category: Category(name: 'Einsatz', comment: '', elements: []),
        id: 'alarm_read',
        name: 'Alarm',
        mandatory: false,
        deactivateMandatory: false,
        mandatoryDeactivatedByRuleset: false,
        options: const [],
        value: [
          json.encode({'Name': 'Stichwort', 'Type': 'Stichwort', 'Value': 'B3'}),
          json.encode({'Name': 'Alarmzeit', 'Type': 'Alarmzeit', 'Value': alarmTime}),
        ],
        isAlarm: isAlarm,
      );
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Builder(builder: field.buildFieldWidget)),
      ));
    }

    testWidgets('local ISO alarm time is shown as dd.MM.yyyy HH:mm', (tester) async {
      await pumpReadable(tester, '2026-02-15T14:32:00.000');
      expect(find.text('15.02.2026 14:32'), findsOneWidget);
      expect(find.text('B3'), findsOneWidget);

      await pumpReadable(tester, '2026-02-07T09:05:00.000');
      expect(find.text('07.02.2026 09:05'), findsOneWidget);
    });

    testWidgets('legacy "Z" alarm time is shown in local time', (tester) async {
      const utc = '2026-02-07T13:32:00.000Z';
      await pumpReadable(tester, utc);

      final expected = DateFormat('dd.MM.yyyy HH:mm').format(DateTime.parse(utc).toLocal());
      expect(find.text(expected), findsOneWidget);
    });

    testWidgets('legacy dd.MM.yyyy value and unreadable value', (tester) async {
      await pumpReadable(tester, '07.02.2026 09:05');
      expect(find.text('07.02.2026 09:05'), findsOneWidget);

      await pumpReadable(tester, 'irgendwann');
      expect(find.text('irgendwann'), findsOneWidget);
    });

    testWidgets('without isAlarm the value is shown as stored', (tester) async {
      await pumpReadable(tester, '2026-02-15T14:32:00.000', isAlarm: false);
      expect(find.text('2026-02-15T14:32:00.000'), findsOneWidget);
    });
  });

  group('Alarm-Autofill: Adresse übernehmen', () {
    const patient = ProtocolAddressSource(
      fieldId: 'p1',
      label: 'Patientendaten',
      address: PickedAddress(street: 'Hauptstr.', houseNumber: '12', zipCode: '79098', city: 'Freiburg'),
    );

    setUp(() => AddressTakeOverButton.loadAddressBook = () async => const []);

    Future<AlarmAutofillFieldFillable> pump(WidgetTester tester, List<String> types, {String address = ''}) async {
      final field = AlarmAutofillFieldFillable(
        category: Category(name: 'Einsatz', comment: '', elements: []),
        id: 'alarm',
        name: 'Alarm',
        mandatory: false,
        ableToDeactivateMandatory: false,
        options: [for (final t in types) json.encode({'Name': t, 'Type': t})],
        value: [
          for (final t in types) json.encode({'Name': t, 'Type': t, 'Value': t == 'Adresse' ? address : ''}),
        ],
      );
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProtocolAddressScope(
              sources: (_) => const [patient],
              child: ChangeNotifierProvider(
                create: (_) => MandatoryStatusNotifier(),
                child: Builder(builder: (context) => field.buildFieldWidget(context, (_) {})),
              ),
            ),
          ),
        ),
      ));
      await tester.pump();
      return field;
    }

    String addressValue(AlarmAutofillFieldFillable field) => field.value
        .map((v) => json.decode(v) as Map<String, dynamic>)
        .firstWhere((v) => v['Type'] == 'Adresse')['Value'] as String;

    testWidgets('mit Teilfeld „Adresse“ steht der Button ganz oben in der Karte', (tester) async {
      await pump(tester, ['Stichwort', 'Adresse']);

      final button = find.text('Adresse übernehmen');
      expect(button, findsOneWidget);
      expect(tester.getTopLeft(button).dy, lessThan(tester.getTopLeft(find.byType(TextFormField).first).dy));
    });

    testWidgets('ohne Teilfeld „Adresse“ gibt es keinen Button', (tester) async {
      await pump(tester, ['Stichwort', 'Meldetext']);
      expect(find.text('Adresse übernehmen'), findsNothing);
    });

    testWidgets('Übernehmen ersetzt den Text als eine Zeile', (tester) async {
      final field = await pump(tester, ['Adresse'], address: 'alter Text');

      await tester.tap(find.text('Adresse übernehmen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Patientendaten'));
      await tester.pumpAndSettle();

      expect(addressValue(field), 'Hauptstr. 12, 79098 Freiburg');
      expect(find.widgetWithText(TextFormField, 'Hauptstr. 12, 79098 Freiburg'), findsOneWidget);
      expect(find.text('alter Text'), findsNothing);
    });
  });
}
