import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/widgets/server_qr.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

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

void main() {
  const testName = 'Test-Server';
  const testUri = 'https://server.example.com/connect?token=abc123';
  const testId = 'test-server';

  testWidgets('Tippen auf ServerQrButton zeigt Dialog mit QrImageView',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ServerQrButton(
          serverName: testName,
          serverUri: testUri,
          testId: testId,
        ),
      ),
    );

    expect(find.byKey(const Key('server-qr-button-$testId')), findsOneWidget);

    await tester.tap(find.byKey(const Key('server-qr-button-$testId')));
    await tester.pumpAndSettle();

    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text(testName), findsOneWidget);
  });

  testWidgets('ServerQrDialog zeigt Servername und QR-Code an',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () => showDialog<void>(
              context: ctx,
              builder: (_) => const ServerQrDialog(
                serverName: testName,
                serverUri: testUri,
              ),
            ),
            child: const Text('Öffnen'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Öffnen'));
    await tester.pumpAndSettle();

    expect(find.byType(ServerQrDialog), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text(testName), findsOneWidget);
  });

  testWidgets('Schließen-Button schließt den Dialog', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () => showDialog<void>(
              context: ctx,
              builder: (_) => const ServerQrDialog(
                serverName: testName,
                serverUri: testUri,
              ),
            ),
            child: const Text('Öffnen'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Öffnen'));
    await tester.pumpAndSettle();

    expect(find.byType(ServerQrDialog), findsOneWidget);

    final closeButtons = find.byWidgetPredicate(
      (w) =>
          w is TextButton &&
          w.child is Text &&
          (w.child as Text).data == 'Schließen',
    );
    await tester.tap(closeButtons.first);
    await tester.pumpAndSettle();

    expect(find.byType(ServerQrDialog), findsNothing);
  });
}
