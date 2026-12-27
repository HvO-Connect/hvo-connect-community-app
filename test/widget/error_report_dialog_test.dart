import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/error_reports/error_report_dialog.dart';
import 'package:app/src/error_reports/error_report_prompt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, {required bool loggedIn, int count = 5, double width = 320}) async {
  tester.view.physicalSize = Size(width, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: ErrorReportDialog(count: count, loggedIn: loggedIn)),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('eingeloggt: Datenhinweis mit Nutzer-ID, Felder, Zustimmung', (tester) async {
    await _pump(tester, loggedIn: true);

    expect(find.text('Fehlerbericht senden?'), findsOneWidget);
    expect(find.text('5 technische Fehler gespeichert'), findsOneWidget);
    expect(find.textContaining('deine Nutzer-ID'), findsOneWidget);
    expect(find.textContaining('Keine Patientendaten'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.textContaining('Mit dem Senden stimmst du der Verarbeitung dieser Daten zu.'), findsOneWidget);
    expect(find.textContaining('nach 90 Tagen automatisch gelöscht'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nicht eingeloggt: ohne Nutzer-ID und ohne Felder', (tester) async {
    await _pump(tester, loggedIn: false, count: 1);

    expect(find.text('1 technischer Fehler gespeichert'), findsOneWidget);
    expect(find.textContaining('Keine Nutzer-ID, keine Patientendaten'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.textContaining('Mit dem Senden stimmst du der Verarbeitung dieser Daten zu.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Schwelle nach Ablehnen: verdoppelt, höchstens 80', () {
    expect(ErrorReportPrompt.nextThreshold(count: 5, threshold: 5), 10);
    expect(ErrorReportPrompt.nextThreshold(count: 23, threshold: 20), 46);
    expect(ErrorReportPrompt.nextThreshold(count: 46, threshold: 46), ErrorReportPrompt.maxThreshold);
    expect(ErrorReportPrompt.nextThreshold(count: 100, threshold: 80), ErrorReportPrompt.maxThreshold);
  });

  testWidgets('ungültige Telefonnummer wird nicht gesendet', (tester) async {
    await _pump(tester, loggedIn: true, width: 480);

    await tester.enterText(find.byType(TextFormField).first, 'abc');
    await tester.tap(find.text('Senden'));
    await tester.pumpAndSettle();

    expect(find.text('Bitte nur Ziffern, Leerzeichen und + ( ) / - verwenden.'), findsOneWidget);
  });
}
