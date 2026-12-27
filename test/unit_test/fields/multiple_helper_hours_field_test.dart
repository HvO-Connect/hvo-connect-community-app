import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/field_handler/fields/multiple_helper_hours_field.dart';
import 'package:app/components/notifier/category_change_notifier.dart';
import 'package:app/l10n/gen/app_localizations.dart';

// Finds a zone at the end of a time.
final _zoneSuffix = RegExp(r'(Z|[+-]\d{2}:?\d{2})$');

// Old values were stored as UTC with "Z".
const _legacyStart = '2026-02-07T13:32:00.000Z';
const _legacyEnd = '2026-02-07T15:05:00.000Z';

String _local(String iso) => DateFormat('dd.MM.yyyy HH:mm').format(DateTime.parse(iso).toLocal());

String _legacyEntry() => jsonEncode({'UserName': 'Erika Muster', 'Start': _legacyStart, 'End': _legacyEnd});

Widget _app(Widget child) {
  return MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('HelperHourEntry time values', () {
    test('localIsoFrom stores local time without zone', () {
      final iso = HelperHourEntry.localIsoFrom(DateTime(2026, 2, 7), const TimeOfDay(hour: 14, minute: 32));

      expect(iso, '2026-02-07T14:32:00.000');
      expect(iso, isNot(matches(_zoneSuffix)));
    });

    test('toLocalIso rewrites "Z" values as local time without zone', () {
      final iso = HelperHourEntry.toLocalIso(_legacyStart);

      expect(iso, isNot(matches(_zoneSuffix)));
      expect(iso, DateTime.parse(_legacyStart).toLocal().toIso8601String());
      expect(DateTime.parse(iso).isAtSameMomentAs(DateTime.parse(_legacyStart)), isTrue);
    });

    test('toLocalIso drops an offset and keeps the time as written (like the backend)', () {
      expect(HelperHourEntry.toLocalIso('2026-02-07T18:32:00.000+04:00'), '2026-02-07T18:32:00.000');
      expect(HelperHourEntry.toLocalIso('2026-02-07T18:32:00+00:00'), '2026-02-07T18:32:00.000');
    });

    test('toLocalIso leaves local and unparsable values unchanged', () {
      expect(HelperHourEntry.toLocalIso('2026-02-07T14:32:00.000'), '2026-02-07T14:32:00.000');
      expect(HelperHourEntry.toLocalIso(''), '');
      expect(HelperHourEntry.toLocalIso('kein Datum'), 'kein Datum');
    });
  });

  group('MultipleHelperHoursFieldReadable', () {
    testWidgets('legacy "Z" value is shown in local time', (tester) async {
      final field = MultipleHelperHoursFieldReadable(
        category: Category(name: 'Einsatz', comment: '', elements: []),
        id: 'helpers',
        name: 'Helferstunden',
        mandatory: false,
        deactivateMandatory: false,
        mandatoryDeactivatedByRuleset: false,
        value: [_legacyEntry()],
      );

      await tester.pumpWidget(_app(Builder(builder: field.buildFieldWidget)));

      expect(find.text('${_local(_legacyStart)} - ${_local(_legacyEnd)}'), findsOneWidget);
    });
  });

  group('MultipleHelperHoursFieldFillable', () {
    Future<MultipleHelperHoursFieldFillable> pumpFillable(WidgetTester tester, List<String> value) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final field = MultipleHelperHoursFieldFillable(
        category: Category(name: 'Einsatz', comment: '', elements: []),
        id: 'helpers',
        name: 'Helferstunden',
        mandatory: false,
        ableToDeactivateMandatory: false,
        value: List.of(value),
      );
      await tester.pumpWidget(_app(ChangeNotifierProvider(
        create: (_) => MandatoryStatusNotifier(),
        child: Builder(builder: (context) => field.buildFieldWidget(context, (_) {})),
      )));
      await tester.pump();
      return field;
    }

    testWidgets('legacy "Z" value is shown in local time in list and edit dialog', (tester) async {
      await pumpFillable(tester, [_legacyEntry()]);

      expect(find.text('${_local(_legacyStart)} - ${_local(_legacyEnd)}'), findsOneWidget);

      await tester.tap(find.text('Erika Muster'));
      await tester.pumpAndSettle();

      expect(find.textContaining(': ${_local(_legacyStart)}'), findsOneWidget);
      expect(find.textContaining(': ${_local(_legacyEnd)}'), findsOneWidget);
    });

    testWidgets('saving a reopened legacy entry writes start and end without zone', (tester) async {
      final field = await pumpFillable(tester, [_legacyEntry()]);

      await tester.tap(find.text('Erika Muster'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();

      final saved = jsonDecode(field.value.single) as Map<String, dynamic>;
      expect(saved['Start'], isNot(matches(_zoneSuffix)));
      expect(saved['End'], isNot(matches(_zoneSuffix)));
      expect(DateTime.parse(saved['Start']).isAtSameMomentAs(DateTime.parse(_legacyStart)), isTrue);
      expect(DateTime.parse(saved['End']).isAtSameMomentAs(DateTime.parse(_legacyEnd)), isTrue);
      expect(find.text('${_local(_legacyStart)} - ${_local(_legacyEnd)}'), findsOneWidget);
    });
  });
}
