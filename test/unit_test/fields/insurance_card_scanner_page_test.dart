import 'package:app/components/insurance_card/insurance_card_scanner_page.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('title with the beta label, also without a camera', (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const InsuranceCardScannerPage(),
    ));
    await tester.pump();

    expect(find.text('Gesundheitskarte scannen'), findsOneWidget);
    expect(find.byKey(const Key('insurance-card-scanner-beta')), findsOneWidget);
    expect(find.text('BETA'), findsOneWidget);
  });
}
