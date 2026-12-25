import 'package:app/components/protocol_complete_dialog.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Future<ProtocolCompleteChoice?>> _open(WidgetTester tester, {bool multipleAidServices = false}) async {
  late Future<ProtocolCompleteChoice?> result;
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Builder(
        builder: (context) => ElevatedButton(
          onPressed: () => result = showDialog<ProtocolCompleteChoice>(
            context: context,
            builder: (_) => ProtocolCompleteDialog(hasMultipleAidServices: multipleAidServices),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return result;
}

ButtonStyleButton _sendButton(WidgetTester tester) =>
    tester.widget<ButtonStyleButton>(find.byKey(const ValueKey('protocolCompleteSend')));

void main() {
  final de = lookupAppLocalizations(const Locale('de'));

  testWidgets('send only after "Protokoll vollständig" is switched on', (tester) async {
    final result = await _open(tester);

    expect(find.text(de.protocolCompleteSwitch), findsOneWidget);
    expect(_sendButton(tester).onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('protocolCompleteSwitch')));
    await tester.pump();
    expect(_sendButton(tester).onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('protocolCompleteSend')));
    await tester.pumpAndSettle();
    expect(await result, ProtocolCompleteChoice.send);
  });

  testWidgets('switching off again disables send', (tester) async {
    await _open(tester);
    await tester.tap(find.byKey(const ValueKey('protocolCompleteSwitch')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('protocolCompleteSwitch')));
    await tester.pump();
    expect(_sendButton(tester).onPressed, isNull);
  });

  testWidgets('draft and cancel', (tester) async {
    var result = await _open(tester);
    await tester.tap(find.text(de.saveAsDraft));
    await tester.pumpAndSettle();
    expect(await result, ProtocolCompleteChoice.draft);

    result = await _open(tester);
    await tester.tap(find.text(de.cancel));
    await tester.pumpAndSettle();
    expect(await result, isNull);
  });

  testWidgets('hint for multiple aid services only when relevant', (tester) async {
    await _open(tester);
    expect(find.text(de.protocolMultipleAidServicesContent), findsNothing);
    await tester.tap(find.text(de.cancel));
    await tester.pumpAndSettle();

    await _open(tester, multipleAidServices: true);
    expect(find.text(de.protocolMultipleAidServicesContent), findsOneWidget);
  });
}
