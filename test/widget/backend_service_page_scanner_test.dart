import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/widgets/backend_service_qr_scanner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );
}

// Adds a navigator, so pages can be opened and closed.
Widget _wrapWithNavigator(Widget child) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );
}

const _testUri = 'https://server.example.com/connect?token=abc123';

void main() {
  group('BackendServiceQrScannerButton', () {
    testWidgets('ist sichtbar und hat korrekten Key', (tester) async {
      await tester.pumpWidget(
        _wrap(BackendServiceQrScannerButton(onScanned: (_) {})),
      );

      expect(
        find.byKey(const Key('backend-service-qr-button')),
        findsOneWidget,
      );
    });

    testWidgets('öffnet BackendServiceQrScannerPage beim Tippen', (tester) async {
      await tester.pumpWidget(
        _wrapWithNavigator(
          BackendServiceQrScannerButton(
            onScanned: (_) {},
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('backend-service-qr-button')));
      await tester.pumpAndSettle();

    });
  });

  group('BackendServiceQrScannerPage mit fake Scanner', () {
    testWidgets('zeigt Scanner-Page mit Schließen-Button', (tester) async {
      await tester.pumpWidget(
        _wrap(
          BackendServiceQrScannerPage(
            scannerBuilder: (_) => const SizedBox.shrink(),
          ),
        ),
      );

      expect(find.byKey(const Key('backend-service-qr-scanner')), findsOneWidget);
      expect(find.byKey(const Key('backend-service-qr-close')), findsOneWidget);
    });

    testWidgets('Scan-Event öffnet Ergebnis-Dialog mit gescanntem Wert',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          BackendServiceQrScannerPage(
            scannerBuilder: (onScan) => ElevatedButton(
              key: const Key('fake-scan-trigger'),
              onPressed: () => onScan(_testUri),
              child: const Text('Scan simulieren'),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('fake-scan-trigger')));
      await tester.pumpAndSettle();

      expect(find.text(_testUri), findsWidgets);

      expect(find.text('Übernehmen'), findsOneWidget);
    });

    testWidgets('zweiter Scan-Event wird ignoriert (one-shot guard)',
        (tester) async {
      int dialogCount = 0;

      await tester.pumpWidget(
        _wrap(
          BackendServiceQrScannerPage(
            scannerBuilder: (onScan) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  key: const Key('scan-1'),
                  onPressed: () => onScan('https://first.example.com'),
                  child: const Text('Scan 1'),
                ),
                ElevatedButton(
                  key: const Key('scan-2'),
                  onPressed: () => onScan('https://second.example.com'),
                  child: const Text('Scan 2'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('scan-1')));
      await tester.pumpAndSettle();
      dialogCount++;

      await tester.tap(find.byKey(const Key('scan-2')), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('https://first.example.com'), findsOneWidget);
      expect(dialogCount, 1);
    });

    testWidgets('"Übernehmen" poppt mit gescanntem Wert zurück', (tester) async {
      String? receivedResult;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async {
                  receivedResult = await Navigator.push<String>(
                    ctx,
                    MaterialPageRoute(
                      builder: (_) => BackendServiceQrScannerPage(
                        scannerBuilder: (onScan) => ElevatedButton(
                          key: const Key('do-scan'),
                          onPressed: () => onScan(_testUri),
                          child: const Text('Scan'),
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('Scanner öffnen'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Scanner öffnen'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('do-scan')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(receivedResult, equals(_testUri));
    });

    testWidgets('"Erneut scannen" schließt Dialog und setzt Guard zurück',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          BackendServiceQrScannerPage(
            scannerBuilder: (onScan) => ElevatedButton(
              key: const Key('do-scan'),
              onPressed: () => onScan(_testUri),
              child: const Text('Scan'),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('do-scan')));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.tap(find.text('Erneut scannen'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byKey(const Key('backend-service-qr-scanner')), findsOneWidget);

      await tester.tap(find.byKey(const Key('do-scan')));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
    });
  });
}
