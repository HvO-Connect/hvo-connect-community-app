import 'dart:convert';
import 'dart:typed_data';

import 'package:app/components/address_book/address_book.dart';
import 'package:app/components/address_book/address_book_picker_dialog.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/address_book/address_book_service.dart';
import 'package:app/components/address_book/address_take_over_button.dart';
import 'package:app/components/address_book/protocol_address.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/field_catalog_loader.dart';
import 'package:app/components/field_handler/fields/adress_field.dart';
import 'package:app/components/field_handler/fields/personal_data_field.dart';
import 'package:app/components/http_request.dart';
import 'package:app/components/notifier/category_change_notifier.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const _klinikum = AddressBookEntry(
  name: 'Klinikum Musterstadt',
  category: 'Krankenhaus',
  street: 'Musterstraße',
  houseNumber: '1',
  zipCode: '12345',
  city: 'Musterstadt',
  country: 'Deutschland',
);

String _option(String type, [String name = '']) => json.encode({'Name': name, 'Type': type});

final _defaultOptions = [
  _option('Street', 'Straße'),
  _option('house number', 'Nr.'),
  _option('City', 'Ort'),
  _option('ZipCode', 'PLZ'),
  _option('Country', 'Land'),
];

Map<String, String> _byType(List<String> values) => {
      for (final v in values.map((v) => json.decode(v) as Map<String, dynamic>))
        v['Type'] as String: v['Value'] as String,
    };

String _bookJson(String version, List<Map<String, dynamic>> entries) =>
    json.encode({'version': version, 'entries': entries});

Map<String, dynamic> _entry(String name, {String? category}) => {
      'name': name,
      'category': category,
      'street': 'Weg',
      'houseNumber': null,
      'zipCode': '11111',
      'city': 'Stadt',
      'country': null,
    };

void main() {
  group('AddressBook.tryParse', () {
    test('liest Pflicht- und optionale Felder, Reihenfolge wie in der Datei', () {
      final book = AddressBook.tryParse(json.encode({
        'version': '3f9a',
        'entries': [
          {
            'name': 'Klinikum Musterstadt', 'category': 'Krankenhaus', 'street': 'Musterstraße',
            'houseNumber': '1', 'zipCode': '12345',
            'city': 'Musterstadt', 'country': 'Deutschland',
          },
          _entry('Pflegeheim'),
        ],
      }))!;

      expect(book.version, '3f9a');
      expect(book.entries.map((e) => e.name), ['Klinikum Musterstadt', 'Pflegeheim']);
      expect(book.entries.first.country, 'Deutschland');
      expect(book.entries.last.houseNumber, isNull);
      expect(book.entries.last.category, isNull);
    });

    test('überspringt Einträge ohne Pflichtfeld, ungültiges JSON liefert null', () {
      final book = AddressBook.tryParse(_bookJson('v', [_entry('A'), {'name': 'B', 'street': 'X'}]))!;
      expect(book.entries.map((e) => e.name), ['A']);
      expect(AddressBook.tryParse('kein json'), isNull);
      expect(AddressBook.tryParse(json.encode({'entries': []})), isNull);
    });
  });

  group('groupAddressBook', () {
    test('gruppiert ohne Groß-/Kleinschreibung, erste Schreibweise, Sonstiges zuletzt', () {
      final entries = AddressBook.tryParse(_bookJson('v', [
        _entry('Ohne Kategorie'),
        _entry('KH 1', category: 'Krankenhaus'),
        _entry('Heim', category: 'Pflegeheim'),
        _entry('KH 2', category: 'KRANKENHAUS'),
      ]))!.entries;

      final groups = groupAddressBook(entries);

      expect(groups.map((g) => g.category), ['Krankenhaus', 'Pflegeheim', null]);
      expect(groups.first.entries.map((e) => e.name), ['KH 1', 'KH 2']);
      expect(groups.last.entries.single.name, 'Ohne Kategorie');
    });

    test('Eintrag ohne Kategorie erscheint unter "Sonstiges"', () async {
      final de = lookupAppLocalizations(const Locale('de'));
      final group = groupAddressBook(AddressBook.tryParse(_bookJson('v', [_entry('A')]))!.entries).single;
      expect(group.category ?? de.addressBookCategoryOther, 'Sonstiges');
    });
  });

  test('addressBookEntryMatches sucht in Name, Straße und Ort', () {
    const heim = AddressBookEntry(name: 'Seniorenheim', street: 'Lindenallee', zipCode: '1', city: 'Beispielhausen');
    final entries = [_klinikum, heim];
    List<AddressBookEntry> search(String query) =>
        entries.where((e) => addressBookEntryMatches(e, query)).toList();

    expect(search('klinikum'), [_klinikum]);
    expect(search('linden'), [heim]);
    expect(search('beispielhausen'), [heim]);
    expect(search('musterstraße musterstadt'), [_klinikum]);
    expect(search('12345'), isEmpty);
    expect(search('  '), entries);
  });

  group('applyAddressBookEntry', () {
    test('füllt nur die Typen aus dem Template und setzt Name ganz oben', () {
      final values = applyAddressBookEntry(options: _defaultOptions, entry: _klinikum);

      expect(json.decode(values.first), {'Type': 'Name', 'Value': 'Klinikum Musterstadt'});
      expect(_byType(values), {
        'Name': 'Klinikum Musterstadt',
        'Street': 'Musterstraße',
        'house number': '1',
        'City': 'Musterstadt',
        'ZipCode': '12345',
        'Country': 'Deutschland',
      });
      expect(_byType(values).containsKey('Addition'), isFalse);
      expect(json.decode(values[1])['Name'], 'Straße');
    });

    test('leert Addition, wenn das Template sie hat; fehlende optionale Werte bleiben leer', () {
      const entry = AddressBookEntry(name: 'Heim', street: 'Weg', zipCode: '1', city: 'Ort');
      final values = applyAddressBookEntry(
        options: [_option('Street'), _option('Addition'), _option('Country')],
        entry: _klinikum,
      );
      expect(_byType(values), {'Name': 'Klinikum Musterstadt', 'Street': 'Musterstraße', 'Addition': '', 'Country': 'Deutschland'});

      final withoutOptional = applyAddressBookEntry(options: [_option('house number'), _option('Country')], entry: entry);
      expect(_byType(withoutOptional), {'Name': 'Heim', 'house number': '', 'Country': ''});
    });

    test('addressNameOf liest den Namen, leer zählt nicht', () {
      expect(addressNameOf([encodeAddressName('Klinikum'), _option('Street')]), 'Klinikum');
      expect(addressNameOf([encodeAddressName(' ')]), isNull);
      expect(addressNameOf(['', _option('Street')]), isNull);
    });
  });

  group('Pflichtprüfung', () {
    Field field(List<String> values) => Field(
          id: 'a',
          value: values,
          deactivateMandatory: false,
          isMandatory: true,
          type: 'Address',
          options: _defaultOptions,
        );

    test('Name zählt nicht als ausgefüllter Pflichtwert', () {
      final category = Category(name: 'K', comment: '', elements: []);
      final onlyName = [
        encodeAddressName('Klinikum'),
        for (final o in _defaultOptions) json.encode({...json.decode(o), 'Value': ''}),
      ];
      expect(category.isMandatoryFieldMissing(field(onlyName)), isTrue);

      final picked = applyAddressBookEntry(options: _defaultOptions, entry: _klinikum);
      expect(category.isMandatoryFieldMissing(field(picked)), isFalse);
    });
  });

  group('syncAddressBook', () {
    test('gleiche Version: kein Abruf der Liste', () async {
      var bookFetches = 0;
      final update = await syncAddressBook(
        stored: const StoredCatalog(version: 'v1', json: '{}'),
        fetchVersion: () async => json.encode({'version': 'v1'}),
        fetchBook: () async {
          bookFetches++;
          return _bookJson('v1', []);
        },
      );
      expect(update, isNull);
      expect(bookFetches, 0);
    });

    test('andere Version oder nichts gespeichert: Liste wird ersetzt', () async {
      final body = _bookJson('v2', [_entry('A')]);
      for (final stored in [const StoredCatalog(version: 'v1', json: '{}'), null]) {
        final update = await syncAddressBook(
          stored: stored,
          fetchVersion: () async => json.encode({'version': 'v2'}),
          fetchBook: () async => body,
        );
        expect(update!.version, 'v2');
        expect(update.json, body);
      }
    });

    test('offline: Fehler, die gespeicherte Liste bleibt unangetastet', () async {
      await expectLater(
        syncAddressBook(
          stored: const StoredCatalog(version: 'v1', json: '{}'),
          fetchVersion: () async => throw Exception('offline'),
          fetchBook: () async => fail('darf nicht abgerufen werden'),
        ),
        throwsException,
      );
    });
  });

  group('Import-Antwort', () {
    test('200 mit changed true/false', () {
      final changed = parseAddressBookImportResponse(200, json.encode({'version': 'v', 'count': 42, 'changed': true}));
      expect(changed.count, 42);
      expect(changed.changed, isTrue);

      final unchanged = parseAddressBookImportResponse(200, json.encode({'version': 'v', 'count': 42, 'changed': false}));
      expect(unchanged.changed, isFalse);
    });

    test('400 wirft AddressBookImportException mit allen Fehlern', () {
      final body = json.encode({
        'errors': [
          {'line': 14, 'column': 'ZipCode', 'code': 'required', 'limit': null},
          {'line': 3, 'column': 'Name', 'code': 'tooLong', 'limit': 200},
          {'line': null, 'column': null, 'code': 'tooManyRows', 'limit': 5000},
        ],
      });

      expect(
        () => parseAddressBookImportResponse(400, body),
        throwsA(isA<AddressBookImportException>().having((e) => e.errors, 'errors', [
          isA<AddressBookImportError>().having((e) => e.line, 'line', 14),
          isA<AddressBookImportError>().having((e) => e.limit, 'limit', 200),
          isA<AddressBookImportError>().having((e) => e.line, 'line', isNull),
        ])),
      );
    });

    test('andere Statuscodes werfen HttpException', () {
      expect(() => parseAddressBookImportResponse(500, '{}'), throwsA(isA<HttpException>()));
    });

    test('Fehlertexte', () {
      final de = lookupAppLocalizations(const Locale('de'));
      expect(
        addressBookErrorText(de, const AddressBookImportError(line: 14, column: 'ZipCode', code: 'required')),
        'Zeile 14 – ZipCode: Pflichtfeld fehlt',
      );
      expect(
        addressBookErrorText(de, const AddressBookImportError(line: 3, column: 'Name', code: 'tooLong', limit: 200)),
        'Zeile 3 – Name: Zu lang (max. 200 Zeichen)',
      );
      expect(
        addressBookErrorText(de, const AddressBookImportError(column: 'Foo', code: 'unknownColumn')),
        'Foo: Unbekannte Spalte',
      );
      expect(
        addressBookErrorText(de, const AddressBookImportError(code: 'tooManyRows', limit: 5000)),
        'Zu viele Adressen (max. 5000)',
      );
      expect(addressBookErrorText(de, const AddressBookImportError(code: 'neuerCode')), 'neuerCode');
    });

    test('leere und zu große Dateien werden ohne Upload abgelehnt', () async {
      Matcher rejectedWith(String code) =>
          throwsA(isA<AddressBookImportException>().having((e) => e.errors.single.code, 'code', code));

      await expectLater(AddressBookService().import(Uint8List(0), 'a.csv'), rejectedWith('emptyFile'));
      await expectLater(
        AddressBookService().import(Uint8List(AddressBookService.maxFileBytes + 1), 'a.csv'),
        rejectedWith('fileTooLarge'),
      );
    });
  });

  group('AddressFieldFillableWidget', () {
    setUp(() => AddressTakeOverButton.loadAddressBook = () async => const [_klinikum]);

    Future<AddressFieldFillable> pumpField(WidgetTester tester, List<String> value, {List<ProtocolAddressSource> sources = const []}) async {
      final field = AddressFieldFillable(
        category: Category(name: 'K', comment: '', elements: []),
        id: 'a',
        name: 'Zielklinik',
        mandatory: false,
        ableToDeactivateMandatory: false,
        options: _defaultOptions,
        value: value,
      );
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChangeNotifierProvider(
          create: (_) => MandatoryStatusNotifier(),
          child: Scaffold(
            body: ProtocolAddressScope(
              sources: (_) => sources,
              child: SingleChildScrollView(child: Builder(builder: (context) => field.buildFieldWidget(context, (_) {}))),
            ),
          ),
        ),
      ));
      await tester.pump();
      return field;
    }

    testWidgets('gespeicherter Name bleibt erhalten und wird als Chip angezeigt', (tester) async {
      final picked = applyAddressBookEntry(options: _defaultOptions, entry: _klinikum);
      final field = await pumpField(tester, picked);

      expect(find.widgetWithText(InputChip, 'Klinikum Musterstadt'), findsOneWidget);
      expect(addressNameOf(field.value), 'Klinikum Musterstadt');
    });

    testWidgets('Änderung von Straße, PLZ oder Ort entfernt den Namen', (tester) async {
      for (final label in ['Straße', 'PLZ', 'Ort']) {
        final field = await pumpField(tester, applyAddressBookEntry(options: _defaultOptions, entry: _klinikum));
        await tester.enterText(find.widgetWithText(TextFormField, label), 'Anders');
        await tester.pump();

        expect(addressNameOf(field.value), isNull, reason: label);
        expect(find.byType(InputChip), findsNothing);
      }
    });

    testWidgets('Hausnummer ändern behält den Namen, "x" am Chip entfernt ihn', (tester) async {
      final field = await pumpField(tester, applyAddressBookEntry(options: _defaultOptions, entry: _klinikum));
      await tester.enterText(find.widgetWithText(TextFormField, 'Nr.'), '2');
      await tester.pump();
      expect(addressNameOf(field.value), 'Klinikum Musterstadt');

      await tester.tap(find.descendant(of: find.byType(InputChip), matching: find.byType(Icon)).last);
      await tester.pump();
      expect(addressNameOf(field.value), isNull);
      expect(_byType(field.value)['Street'], 'Musterstraße');
    });

    testWidgets('Button „Adresse übernehmen“ ist immer sichtbar', (tester) async {
      AddressTakeOverButton.loadAddressBook = () async => const [];
      await pumpField(tester, []);
      expect(find.text('Adresse übernehmen'), findsOneWidget);
    });

    testWidgets('Protokoll-Adresse übernehmen: alle Teile, Name-Chip entfällt, Textfelder aktualisiert', (tester) async {
      const patient = ProtocolAddressSource(
        fieldId: 'p1',
        label: 'Patientendaten',
        address: PickedAddress(street: 'Hauptstr.', houseNumber: '12', zipCode: '79098', city: 'Freiburg'),
      );
      final field = await pumpField(
        tester,
        applyAddressBookEntry(options: _defaultOptions, entry: _klinikum),
        sources: const [patient],
      );
      expect(find.byType(InputChip), findsOneWidget);

      await tester.tap(find.text('Adresse übernehmen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Patientendaten'));
      await tester.pumpAndSettle();

      expect(addressNameOf(field.value), isNull);
      expect(find.byType(InputChip), findsNothing);
      expect(_byType(field.value), {
        'Street': 'Hauptstr.',
        'house number': '12',
        'City': 'Freiburg',
        'ZipCode': '79098',
        'Country': '',
      });
      expect(find.widgetWithText(TextFormField, 'Hauptstr.'), findsOneWidget);
    });

    testWidgets('Button steht oben links in der Kopfzeile, der Name-Chip darunter', (tester) async {
      await pumpField(tester, applyAddressBookEntry(options: _defaultOptions, entry: _klinikum));

      final button = tester.getTopLeft(find.text('Adresse übernehmen'));
      final firstInput = tester.getTopLeft(find.byType(TextFormField).first);
      expect(tester.getBottomLeft(find.text('Adresse übernehmen')).dy, lessThanOrEqualTo(tester.getTopLeft(find.byType(InputChip)).dy));
      expect(button.dx, lessThan(firstInput.dx + 40));
    });

    testWidgets('Adressbuch-Eintrag übernehmen zeigt weiterhin den Name-Chip', (tester) async {
      final field = await pumpField(tester, []);

      await tester.tap(find.text('Adresse übernehmen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Klinikum Musterstadt'));
      await tester.pumpAndSettle();

      expect(addressNameOf(field.value), 'Klinikum Musterstadt');
      expect(find.widgetWithText(InputChip, 'Klinikum Musterstadt'), findsOneWidget);
    });

    testWidgets('altes Protokoll ohne Name: Werte bleiben unverändert, kein Chip', (tester) async {
      final old = [
        for (final (type, label, value) in [
          ('Street', 'Straße', 'Hauptstraße'),
          ('house number', 'Nr.', '5'),
          ('City', 'Ort', 'Altstadt'),
          ('ZipCode', 'PLZ', '54321'),
          ('Country', 'Land', ''),
        ])
          json.encode({'Name': label, 'Type': type, 'Value': value}),
      ];
      final field = await pumpField(tester, List.of(old));

      expect(field.value, old);
      expect(find.byType(InputChip), findsNothing);

      await tester.enterText(find.widgetWithText(TextFormField, 'Ort'), 'Neustadt');
      await tester.pump();
      expect(_byType(field.value), {
        'Street': 'Hauptstraße',
        'house number': '5',
        'City': 'Neustadt',
        'ZipCode': '54321',
        'Country': '',
      });
    });
  });

  group('Lese-Ansicht', () {
    Future<void> pumpReadable(WidgetTester tester, List<String> value, {required bool isAddress}) async {
      final field = PersonalDataFieldReadable(
        category: Category(name: 'K', comment: '', elements: []),
        id: 'a',
        name: 'Zielklinik',
        mandatory: false,
        deactivateMandatory: false,
        mandatoryDeactivatedByRuleset: false,
        options: _defaultOptions,
        value: value,
        isAddress: isAddress,
      );
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('uk'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChangeNotifierProvider(
          create: (_) => MandatoryStatusNotifier(),
          child: Scaffold(body: SingleChildScrollView(child: Builder(builder: field.buildFieldWidget))),
        ),
      ));
    }

    testWidgets('Name ohne Beschriftung zeigt die übersetzte Beschriftung', (tester) async {
      await pumpReadable(tester, applyAddressBookEntry(options: _defaultOptions, entry: _klinikum), isAddress: true);
      expect(find.text('Назва'), findsOneWidget);
      expect(find.text('Klinikum Musterstadt'), findsOneWidget);
    });

    testWidgets('alter Eintrag mit "Name":"Name" zeigt ebenfalls die übersetzte Beschriftung', (tester) async {
      final legacy = json.encode({'Name': 'Name', 'Type': 'Name', 'Value': 'Klinikum Musterstadt'});
      await pumpReadable(tester, [legacy], isAddress: true);
      expect(find.text('Назва'), findsOneWidget);
      expect(find.text('Name'), findsNothing);
    });

    testWidgets('andere Feldtypen behalten die gespeicherte Beschriftung', (tester) async {
      final value = json.encode({'Name': 'Gespeichert', 'Type': 'Name', 'Value': 'X'});
      await pumpReadable(tester, [value], isAddress: false);
      expect(find.text('Gespeichert'), findsOneWidget);
      expect(find.text('Назва'), findsNothing);
    });
  });

  group('Auswahldialog', () {
    const heim = AddressBookEntry(name: 'Seniorenheim', category: 'Pflegeheim', street: 'Lindenallee', zipCode: '1', city: 'Beispielhausen');
    const ohne = AddressBookEntry(name: 'Arztpraxis', street: 'Weg', zipCode: '2', city: 'Dorf');
    const patient = ProtocolAddressSource(
      fieldId: 'p1',
      label: 'Patientendaten',
      address: PickedAddress(street: 'Hauptstr.', houseNumber: '12', zipCode: '79098', city: 'Freiburg'),
    );

    Future<Future<PickedAddress?>> openPicker(
      WidgetTester tester, {
      List<ProtocolAddressSource> protocol = const [],
      List<AddressBookEntry> book = const [ohne, _klinikum, heim],
    }) async {
      late Future<PickedAddress?> result;
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => result = showAddressPicker(context, protocolAddresses: protocol, addressBook: book),
              child: const Text('open'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return result;
    }

    double top(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dy;

    testWidgets('Titel ist „Adresse übernehmen“', (tester) async {
      await openPicker(tester);
      expect(find.text('Adresse übernehmen'), findsOneWidget);
    });

    testWidgets('gruppiert nach Kategorie, Sonstiges zuletzt', (tester) async {
      await openPicker(tester);

      expect(find.byType(BaseDialog), findsOneWidget);
      expect(top(tester, 'Krankenhaus'), lessThan(top(tester, 'Pflegeheim')));
      expect(top(tester, 'Pflegeheim'), lessThan(top(tester, 'Sonstiges')));
      expect(top(tester, 'Sonstiges'), lessThan(top(tester, 'Arztpraxis')));
    });

    testWidgets('„Dieses Protokoll“ steht ganz oben, mit Feldname und Adresse', (tester) async {
      await openPicker(tester, protocol: [patient]);

      expect(top(tester, 'Dieses Protokoll'), lessThan(top(tester, 'Krankenhaus')));
      expect(find.widgetWithText(ListTile, 'Patientendaten'), findsOneWidget);
      expect(find.text('Hauptstr. 12, 79098 Freiburg'), findsOneWidget);
    });

    testWidgets('Protokoll-Adresse liefert die Adresse ohne Namen', (tester) async {
      final result = await openPicker(tester, protocol: [patient]);
      await tester.tap(find.text('Patientendaten'));
      await tester.pumpAndSettle();

      final picked = await result;
      expect(picked!.bookName, isNull);
      expect(picked.street, 'Hauptstr.');
    });

    testWidgets('nur Protokoll-Adressen: keine Adressbuch-Überschriften', (tester) async {
      await openPicker(tester, protocol: [patient], book: const []);

      expect(find.text('Dieses Protokoll'), findsOneWidget);
      expect(find.text('Sonstiges'), findsNothing);
      expect(find.text('Krankenhaus'), findsNothing);
    });

    testWidgets('nur Adressbuch: keine Überschrift „Dieses Protokoll“', (tester) async {
      await openPicker(tester);
      expect(find.text('Dieses Protokoll'), findsNothing);
    });

    testWidgets('ohne jede Quelle erscheint nur der Hinweis', (tester) async {
      await openPicker(tester, book: const []);

      expect(find.textContaining('Hier erscheinen ausgefüllte Adressen'), findsOneWidget);
      expect(find.textContaining('eGK'), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('Suche filtert Adressen und behält nur passende Überschriften', (tester) async {
      await openPicker(tester, protocol: [patient]);
      await tester.enterText(find.byType(TextField), 'linden');
      await tester.pump();

      expect(find.text('Seniorenheim'), findsOneWidget);
      expect(find.text('Pflegeheim'), findsOneWidget);
      expect(find.text('Klinikum Musterstadt'), findsNothing);
      expect(find.text('Krankenhaus'), findsNothing);
      expect(find.text('Sonstiges'), findsNothing);
      expect(find.text('Dieses Protokoll'), findsNothing);
    });

    testWidgets('Suche findet Protokoll-Adressen über Feldname und Adresse', (tester) async {
      await openPicker(tester, protocol: [patient]);
      await tester.enterText(find.byType(TextField), 'hauptstr');
      await tester.pump();

      expect(find.text('Dieses Protokoll'), findsOneWidget);
      expect(find.text('Patientendaten'), findsOneWidget);
      expect(find.text('Klinikum Musterstadt'), findsNothing);
    });

    testWidgets('Tippen liefert den Eintrag mit Namen, Schließen liefert null', (tester) async {
      var result = await openPicker(tester);
      await tester.tap(find.text('Klinikum Musterstadt'));
      await tester.pumpAndSettle();
      final picked = await result;
      expect(picked!.bookName, 'Klinikum Musterstadt');
      expect(picked.street, 'Musterstraße');

      result = await openPicker(tester);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(await result, isNull);
    });
  });
}
