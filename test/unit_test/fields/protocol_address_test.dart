import 'dart:convert';

import 'package:app/components/address_book/address_book.dart';
import 'package:app/components/address_book/protocol_address.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/category_handler/personal_data.dart';
import 'package:flutter_test/flutter_test.dart';

String _v(String type, String value) => json.encode({'Name': '', 'Type': type, 'Value': value});

String _option(String type) => json.encode({'Name': '', 'Type': type});

Field _field(String id, String type, List<String> value, {bool hidden = false}) => Field(
      id: id,
      value: value,
      deactivateMandatory: false,
      hiddenByRuleset: hidden,
      type: type,
      options: const [],
    );

final _einsatzort = _field('e1', 'Address', [
  _v('Street', 'Bahnhofstr.'),
  _v('house number', '3'),
  _v('Addition', 'Hinterhaus'),
  _v('ZipCode', '79098'),
  _v('City', 'Freiburg'),
  _v('Country', 'Deutschland'),
]);

Field _patient(String id) => _field(id, 'Personaldata', [
      _v(kPersonalFirstname, 'Max'),
      _v(kPersonalStreet, 'Hauptstr.'),
      _v(kPersonalHouseNumber, '12'),
      _v(kPersonalZipCode, '79098'),
      _v(kPersonalCity, 'Freiburg'),
    ]);

List<ProtocolAddressSource> _sources(
  List<List<Field>> categories, {
  String exclude = '',
  Map<String, String> names = const {'e1': 'Einsatzort', 'p1': 'Patientendaten'},
}) =>
    protocolAddressSources(
      categories: [for (final c in categories) Category(name: 'K', comment: '', elements: c)],
      fieldNames: names,
      excludeFieldId: exclude,
      addressFallbackLabel: 'Adresse',
      personalDataFallbackLabel: 'Patientendaten',
    );

void main() {
  group('PickedAddress.oneLine', () {
    test('Straße Hausnummer, PLZ Ort', () {
      const a = PickedAddress(street: 'Hauptstr.', houseNumber: '12', zipCode: '79098', city: 'Freiburg');
      expect(a.oneLine, 'Hauptstr. 12, 79098 Freiburg');
    });

    test('Teiladressen ohne überzählige Leerzeichen oder Kommas', () {
      expect(const PickedAddress(street: 'Hauptstr.', houseNumber: '12').oneLine, 'Hauptstr. 12');
      expect(const PickedAddress(zipCode: '79098', city: 'Freiburg').oneLine, '79098 Freiburg');
      expect(const PickedAddress(city: 'Freiburg').oneLine, 'Freiburg');
      expect(const PickedAddress(street: ' Hauptstr. ', city: 'Freiburg').oneLine, 'Hauptstr., Freiburg');
      expect(const PickedAddress().oneLine, '');
    });
  });

  group('protocolAddressSources', () {
    test('Adress- und Patientendatenfelder aller Kategorien, in Protokollreihenfolge', () {
      final sources = _sources([
        [_einsatzort],
        [_patient('p1')],
      ]);

      expect(sources.map((s) => s.label), ['Einsatzort', 'Patientendaten']);
      final e = sources.first.address;
      expect([e.street, e.houseNumber, e.addition, e.zipCode, e.city, e.country],
          ['Bahnhofstr.', '3', 'Hinterhaus', '79098', 'Freiburg', 'Deutschland']);
      final p = sources.last.address;
      expect([p.street, p.houseNumber, p.addition, p.zipCode, p.city, p.country],
          ['Hauptstr.', '12', '', '79098', 'Freiburg', '']);
      expect(sources.every((s) => s.address.bookName == null), isTrue);
    });

    test('das eigene Feld fehlt', () {
      final sources = _sources([
        [_einsatzort, _patient('p1')],
      ], exclude: 'p1');
      expect(sources.map((s) => s.fieldId), ['e1']);
    });

    test('per Bedingung versteckte Felder fehlen, auch wenn sie ausgefüllt sind', () {
      final hidden = _field('e1', 'Address', _einsatzort.value, hidden: true);
      expect(_sources([
        [hidden],
      ]), isEmpty);
    });

    test('nur Land (oder leer) zählt nicht als ausgefüllt', () {
      final onlyCountry = _field('e1', 'Address', [_v('Street', ' '), _v('Country', 'Deutschland')]);
      final empty = _field('p1', 'Personaldata', [_v(kPersonalFirstname, 'Max')]);
      expect(_sources([
        [onlyCountry, empty],
      ]), isEmpty);
    });

    test('Alarm-Autofill ist keine Quelle', () {
      final alarm = _field('a1', 'AlarmAutofill', [_v('Adresse', 'Hauptstr. 12, 79098 Freiburg')]);
      expect(_sources([
        [alarm],
      ]), isEmpty);
    });

    test('zwei Patienten mit ihren Namen, ohne Namen der Typ als Beschriftung', () {
      final sources = _sources([
        [_patient('p1'), _patient('p2'), _patient('p3')],
      ], names: {'p1': 'Patient 1', 'p2': 'Patient 2', 'p3': ' '});
      expect(sources.map((s) => s.label), ['Patient 1', 'Patient 2', 'Patientendaten']);
    });

    test('Adressfeld ohne Namen bekommt die Adress-Beschriftung', () {
      expect(_sources([
        [_einsatzort],
      ], names: const {}).single.label, 'Adresse');
    });

    test('der gespeicherte Name eines Adressbuch-Eintrags wird nicht übernommen', () {
      final withName = _field('e1', 'Address', [encodeAddressName('Klinikum'), ..._einsatzort.value]);
      expect(_sources([
        [withName],
      ]).single.address.bookName, isNull);
    });

    test('kaputte Werte werden übersprungen', () {
      final broken = _field('e1', 'Address', ['kein json', _v('City', 'Freiburg')]);
      expect(_sources([
        [broken],
      ]).single.address.city, 'Freiburg');
    });
  });

  group('applyPickedAddress', () {
    final options = [
      _option('Street'),
      _option('house number'),
      _option('Addition'),
      _option('ZipCode'),
      _option('City'),
      _option('Country'),
    ];

    Map<String, String> byType(List<String> values) => {
          for (final v in values.map((v) => json.decode(v) as Map<String, dynamic>))
            v['Type'] as String: v['Value'] as String,
        };

    test('mit Adressbuch-Name steht der Name ganz oben', () {
      final values = applyPickedAddress(
        options: options,
        address: const PickedAddress(bookName: 'Klinikum', street: 'Weg', city: 'Ort'),
      );
      expect(json.decode(values.first), {'Type': 'Name', 'Value': 'Klinikum'});
    });

    test('aus dem Protokoll: kein Name, alle Teile gesetzt, fehlende leer', () {
      final values = applyPickedAddress(
        options: options,
        address: const PickedAddress(street: 'Hauptstr.', houseNumber: '12', zipCode: '79098', city: 'Freiburg'),
      );
      expect(addressNameOf(values), isNull);
      expect(byType(values), {
        'Street': 'Hauptstr.',
        'house number': '12',
        'Addition': '',
        'ZipCode': '79098',
        'City': 'Freiburg',
        'Country': '',
      });
    });
  });

  test('personalDataAddressValues setzt nur die vier Adressteile', () {
    const a = PickedAddress(street: 'Weg', houseNumber: '1', addition: 'x', zipCode: '2', city: 'Ort', country: 'DE');
    expect(personalDataAddressValues(a), {
      kPersonalStreet: 'Weg',
      kPersonalHouseNumber: '1',
      kPersonalZipCode: '2',
      kPersonalCity: 'Ort',
    });
  });
}
