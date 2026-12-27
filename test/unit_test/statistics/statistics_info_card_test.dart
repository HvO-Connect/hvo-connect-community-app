import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/pages/statistics/widgets/widgets.dart';

Widget _app(Widget child) => MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

FieldSelectorCard _selector({List<Map<String, dynamic>> fields = const [], bool loading = false, String? emptyText}) =>
    FieldSelectorCard(
      title: 'Feld',
      fields: fields,
      selectedFieldId: null,
      selectedFieldName: null,
      isLoadingFields: loading,
      onFieldSelected: (_, _) {},
      emptyText: emptyText,
    );

void main() {
  group('Field selector without matching fields', () {
    testWidgets('shows the uniform info card instead of the selection', (tester) async {
      await tester.pumpWidget(_app(_selector(emptyText: 'Keine Textfelder')));
      expect(find.byType(StatisticsInfoCard), findsOneWidget);
      expect(find.text('Keine Textfelder'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('while loading the selection stays', (tester) async {
      await tester.pumpWidget(_app(_selector(loading: true, emptyText: 'Keine Textfelder')));
      expect(find.byType(StatisticsInfoCard), findsNothing);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('with fields or without emptyText the selection stays', (tester) async {
      await tester.pumpWidget(_app(_selector(fields: [
        {'id': 'f1', 'name': 'Bemerkung', 'type': 'Text'},
      ], emptyText: 'Keine Textfelder')));
      expect(find.byType(StatisticsInfoCard), findsNothing);

      await tester.pumpWidget(_app(_selector()));
      expect(find.byType(StatisticsInfoCard), findsNothing);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });
  });
}
