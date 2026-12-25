import 'package:app/components/address_book/address_book.dart';
import 'package:app/components/address_book/address_take_over_button.dart';
import 'package:app/components/address_book/protocol_address.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _klinikum = AddressBookEntry(
  name: 'Klinikum Musterstadt',
  category: 'Krankenhaus',
  street: 'Musterstraße',
  zipCode: '12345',
  city: 'Musterstadt',
);

const _patient = ProtocolAddressSource(
  fieldId: 'p1',
  label: 'Patientendaten',
  address: PickedAddress(street: 'Hauptstr.', houseNumber: '12', zipCode: '79098', city: 'Freiburg'),
);

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ));

void main() {
  late List<AddressBookEntry> book;

  setUp(() {
    book = const [_klinikum];
    AddressTakeOverButton.loadAddressBook = () async => book;
  });

  testWidgets('ohne Protokoll-Scope: nur das Adressbuch, Auswahl wird gemeldet', (tester) async {
    PickedAddress? picked;
    await _pump(tester, AddressTakeOverButton(fieldId: 'x', onPicked: (a) => picked = a));

    await tester.tap(find.text('Adresse übernehmen'));
    await tester.pumpAndSettle();
    expect(find.text('Dieses Protokoll'), findsNothing);

    await tester.tap(find.text('Klinikum Musterstadt'));
    await tester.pumpAndSettle();
    expect(picked!.bookName, 'Klinikum Musterstadt');
  });

  testWidgets('mit Scope: Quellen ohne das eigene Feld werden angeboten', (tester) async {
    String? excluded;
    PickedAddress? picked;
    await _pump(
      tester,
      ProtocolAddressScope(
        sources: (exclude) {
          excluded = exclude;
          return const [_patient];
        },
        child: AddressTakeOverButton(fieldId: 'x', onPicked: (a) => picked = a),
      ),
    );

    await tester.tap(find.text('Adresse übernehmen'));
    await tester.pumpAndSettle();
    expect(excluded, 'x');
    expect(find.text('Dieses Protokoll'), findsOneWidget);

    await tester.tap(find.text('Patientendaten'));
    await tester.pumpAndSettle();
    expect(picked!.street, 'Hauptstr.');
    expect(picked!.bookName, isNull);
  });

  testWidgets('Schließen meldet nichts', (tester) async {
    var called = false;
    await _pump(tester, AddressTakeOverButton(fieldId: 'x', onPicked: (_) => called = true));

    await tester.tap(find.text('Adresse übernehmen'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(called, isFalse);
  });

  testWidgets('Adressbuch nicht ladbar: Dialog öffnet trotzdem (mit Hinweis)', (tester) async {
    AddressTakeOverButton.loadAddressBook = () async => throw Exception('kein Hive');
    await _pump(tester, AddressTakeOverButton(fieldId: 'x', onPicked: (_) {}));

    await tester.tap(find.text('Adresse übernehmen'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hier erscheinen ausgefüllte Adressen'), findsOneWidget);
  });
}
