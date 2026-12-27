import 'dart:convert';

import 'package:app/components/category_handler/category.dart';
import 'package:app/components/category_handler/vehicle_trip.dart';
import 'package:app/components/field_handler/fields/vehicle_trip_field.dart';
import 'package:app/components/field_handler/parser/field_parser.dart';
import 'package:app/components/field_handler/widgets/options_list_editor.dart';
import 'package:app/components/notifier/category_change_notifier.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/l10n/gen/app_localizations_de.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const _purposes = ['Einsatz', 'Werkstatt', 'Tanken'];

// Complete trip with the given purpose.
List<String> _trip(String purpose) => VehicleTripValue(
      vehicleId: 'v1',
      vehicleLabel: 'RTW · RV-1',
      start: '100',
      end: '120',
      usageStart: '2026-10-06T10:00:00.000',
      usageEnd: '2026-10-06T11:00:00.000',
      purpose: purpose,
      driverName: 'Max',
    ).toValueList();

Widget _app(Widget child) {
  return MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void _bigScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('Purpose rules', () {
    test('without options any purpose; with options exactly one of them, outer spaces ignored', () {
      expect(vehicleTripPurposeAllowed('irgendwas', const []), true);
      expect(vehicleTripPurposeAllowed(' Werkstatt ', _purposes), true);
      expect(vehicleTripPurposeAllowed('werkstatt', _purposes), false, reason: 'case sensitive');
      expect(vehicleTripPurposeAllowed('Probefahrt', _purposes), false);
    });

    test('field filled: all parts, with options the purpose has to be one of them', () {
      expect(vehicleTripFieldFilled(_trip('Probefahrt'), const []), true);
      expect(vehicleTripFieldFilled(_trip('Probefahrt'), _purposes), false);
      expect(vehicleTripFieldFilled(_trip('Tanken'), _purposes), true);
      expect(vehicleTripFieldFilled(_trip(''), const []), false);
    });

    test('category: an old free-text purpose counts as missing once purposes are preset', () {
      Category category(List<String> options) => Category(name: 'c', comment: '', elements: [
            Field(id: 'f1', value: _trip('Probefahrt'), deactivateMandatory: false, isMandatory: true, type: 'VehicleTrip', options: options),
          ]);
      expect(category(const []).allMandatoryFieldsFilled(), true);
      expect(category(_purposes).allMandatoryFieldsFilled(), false);
      expect(category(_purposes).isMandatoryFieldMissing(category(_purposes).elements.first), true);
    });

    test('cleanTemplateOptions: trimmed, no empty entries, no duplicates', () {
      expect(cleanTemplateOptions([' Einsatz ', '', 'Werkstatt', 'Einsatz', '  ']), ['Einsatz', 'Werkstatt']);
    });
  });

  group('Template', () {
    VehicleTripFieldTemplate parse(List<String>? options) =>
        VehicleTripFieldTemplate(name: 'Fahrt', id: 'f1', mandatory: true, options: options ?? const []);

    testWidgets('parser reads Options, switch comes from them', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(_app(Builder(builder: (c) {
        context = c;
        return const SizedBox();
      })));
      VehicleTripFieldTemplate fromJson(Object? options) => FieldParser.parseField({
            'ID': 'f1',
            'Name': 'Fahrt',
            'Type': 'VehicleTrip',
            'Mandatory': true,
            'Options': options,
          }, context) as VehicleTripFieldTemplate;

      expect(fromJson(null).presetPurposes, false);
      expect(fromJson(<String>[]).presetPurposes, false);
      expect(fromJson(_purposes).presetPurposes, true);
      expect(fromJson(_purposes).options, _purposes);
    });

    test('saved options: none when off or without a valid entry, otherwise cleaned', () {
      final field = parse(_purposes);
      expect(field.toJson()['Options'], _purposes);

      field.presetPurposes = false;
      expect(field.toJson()['Options'], isNull);

      field
        ..presetPurposes = true
        ..options = ['', '  '];
      expect(field.toJson()['Options'], isNull);

      field.options = [' Einsatz', 'Einsatz', '', 'Tanken '];
      expect(field.toJson()['Options'], ['Einsatz', 'Tanken']);
      expect(field.toJson()['Mandatory'], true);
    });

    testWidgets('editor: switch shows the option list, empty and duplicate entries are marked', (tester) async {
      _bigScreen(tester);
      final l10n = AppLocalizationsDe();
      final field = parse(null);
      await tester.pumpWidget(_app(Builder(builder: field.buildExtraFields)));
      expect(find.byType(OptionsListEditor), findsNothing);

      await tester.tap(find.byKey(const ValueKey('vehicleTripPresetPurposes')));
      await tester.pump();
      expect(find.byType(OptionsListEditor), findsOneWidget);

      await tester.tap(find.text(l10n.protocolTemplateFieldsAddOptions));
      await tester.pump();
      expect(find.text(l10n.protocolTemplateFieldsOptionEmptyError), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, 'Einsatz');
      await tester.tap(find.text(l10n.protocolTemplateFieldsAddOptions));
      await tester.pump();
      await tester.enterText(find.byType(TextField).last, 'Einsatz ');
      await tester.pump();
      expect(find.text(l10n.protocolTemplateFieldsOptionDuplicateError), findsOneWidget);
      expect(field.toJson()['Options'], ['Einsatz']);

      await tester.tap(find.byKey(const ValueKey('vehicleTripPresetPurposes')));
      await tester.pump();
      expect(find.byType(OptionsListEditor), findsNothing);
      expect(field.toJson()['Options'], isNull);
    });
  });

  group('Fill mode', () {
    Future<(VehicleTripFieldFillable, List<String>)> pump(
      WidgetTester tester, {
      required List<String> options,
      required String purpose,
    }) async {
      _bigScreen(tester);
      final emitted = <String>[];
      final field = VehicleTripFieldFillable(
        category: Category(name: 'c', comment: '', elements: [
          Field(id: 'f1', value: _trip(purpose), deactivateMandatory: false, isMandatory: true, type: 'VehicleTrip', options: options),
        ]),
        id: 'f1',
        name: 'Fahrt',
        mandatory: true,
        ableToDeactivateMandatory: false,
        groupId: 'g1',
        purposeOptions: options,
        vehicleTripValue: VehicleTripValue.fromValueList(_trip(purpose)),
      );
      await tester.pumpWidget(_app(ChangeNotifierProvider(
        create: (_) => MandatoryStatusNotifier(),
        child: Builder(builder: (context) => field.buildFieldWidget(context, emitted.add)),
      )));
      await tester.pump();
      return (field, emitted);
    }

    String purposeOf(String emitted) => emitted
        .split(VehicleTripFieldFillableWidget.safeDelimiter)
        .map((e) => jsonDecode(e) as Map<String, dynamic>)
        .firstWhere((e) => e['Type'] == 'Purpose')['Value'] as String;

    testWidgets('without options: free text as before', (tester) async {
      final (field, _) = await pump(tester, options: const [], purpose: 'Probefahrt');
      expect(find.byKey(const ValueKey('vehicleTripPurposeDropdown')), findsNothing);
      expect(find.widgetWithText(TextField, 'Probefahrt'), findsOneWidget);
      expect(field.vehicleTripValue.purpose, 'Probefahrt');
    });

    testWidgets('with options: dropdown with exactly these purposes, no free text', (tester) async {
      final (field, emitted) = await pump(tester, options: _purposes, purpose: 'Werkstatt');
      expect(find.byKey(const ValueKey('vehicleTripPurposeDropdown')), findsOneWidget);
      expect(find.widgetWithText(TextField, AppLocalizationsDe().vehicleTripPurposeLabel), findsNothing);
      expect(find.text('Werkstatt'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('vehicleTripPurposeDropdown')));
      await tester.pumpAndSettle();
      for (final purpose in _purposes) {
        expect(find.text(purpose), findsWidgets);
      }
      await tester.tap(find.text('Tanken').last);
      await tester.pumpAndSettle();
      expect(field.vehicleTripValue.purpose, 'Tanken');
      expect(purposeOf(emitted.last), 'Tanken');
    });

    testWidgets('draft with a former free-text purpose: dropdown empty, hint, value cleared', (tester) async {
      final (field, emitted) = await pump(tester, options: _purposes, purpose: 'Probefahrt');
      final l10n = AppLocalizationsDe();

      expect(field.vehicleTripValue.purpose, '');
      expect(purposeOf(emitted.last), '');
      expect(find.text(l10n.vehicleTripPurposeNoLongerAvailable('Probefahrt')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('vehicleTripPurposeDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Einsatz').last);
      await tester.pumpAndSettle();
      expect(field.vehicleTripValue.purpose, 'Einsatz');
      expect(find.text(l10n.vehicleTripPurposeNoLongerAvailable('Probefahrt')), findsNothing);
    });
  });
}
