import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:app/components/category_handler/personal_data.dart';
import 'package:xml/xml.dart';

import 'insurance_card_scan_result.dart';

// Raw personal and insurance data of the card chip.
class EgkChipFiles {
  final Uint8List personalData;
  final Uint8List insuranceData;

  const EgkChipFiles(this.personalData, this.insuranceData);
}

// Reads the values of the chip. Missing fields stay null.
// Throws a FormatException if the data is not valid.
// Only direct children are read, because nested elements use the same names.
InsuranceCardScanResult egkChipResult(EgkChipFiles files) {
  final person = _parse(files.personalData);
  final insurance = _parse(files.insuranceData);

  String? text(XmlElement? parent, String name) {
    final value = parent == null ? null : _child(parent, name)?.innerText.trim();
    return value == null || value.isEmpty ? null : value;
  }

  final insured = _first(person, 'Versicherter');
  final details = insured == null ? null : _child(insured, 'Person');

  final lastnameParts = [text(details, 'Namenszusatz'), text(details, 'Vorsatzwort'), text(details, 'Nachname')]
      .whereType<String>();

  final streetAddress = details == null ? null : _child(details, 'StrassenAdresse');
  final postBoxAddress = details == null ? null : _child(details, 'PostfachAdresse');
  final String? street;
  final String? houseNumber;
  final XmlElement? address;
  if (streetAddress != null) {
    address = streetAddress;
    street = text(streetAddress, 'Strasse');
    houseNumber = text(streetAddress, 'Hausnummer');
  } else {
    houseNumber = null;
    address = postBoxAddress;
    final postBox = text(postBoxAddress, 'Postfach');
    street = postBox == null ? null : 'Postfach $postBox';
  }

  final payer = _first(insurance, 'Kostentraeger');

  return InsuranceCardScanResult(
    lastname: lastnameParts.isEmpty ? null : lastnameParts.join(' '),
    firstname: text(details, 'Vorname'),
    birthday: _birthday(text(details, 'Geburtsdatum')),
    gender: _gender(text(details, 'Geschlecht')),
    street: street,
    houseNumber: houseNumber,
    zipCode: text(address, 'Postleitzahl'),
    city: text(address, 'Ort'),
    insuranceNumber: _insuranceNumber(text(insured, 'Versicherten_ID')),
    insuranceIk: text(payer, 'Kostentraegerkennung'),
    insuranceName: text(payer, 'Name'),
  );
}

XmlDocument _parse(Uint8List gzip) => XmlDocument.parse(_decodeText(_gunzip(gzip)));

// Unpacks the data and ignores extra bytes at the end.
List<int> _gunzip(Uint8List bytes) {
  try {
    return GZipDecoder().decodeBytes(bytes, verify: true);
  } catch (_) {
    if (bytes.length < 2) throw const FormatException('Not gzip data');
    try {
      return GZipDecoder().decodeBytes(bytes.sublist(0, bytes.length - 1), verify: true);
    } catch (_) {
      throw const FormatException('Not gzip data');
    }
  }
}

// Decodes the text with the character set declared in the XML header.
String _decodeText(List<int> bytes) {
  final header = latin1.decode(bytes.take(100).toList(), allowInvalid: true).toLowerCase();
  if (RegExp('encoding=["\']utf-8').hasMatch(header)) return utf8.decode(bytes, allowMalformed: true);
  return String.fromCharCodes(bytes.map((b) => _latin9[b] ?? b));
}

// Characters where ISO-8859-15 differs from ISO-8859-1.
const Map<int, int> _latin9 = {
  0xA4: 0x20AC, // €
  0xA6: 0x0160, // Š
  0xA8: 0x0161, // š
  0xB4: 0x017D, // Ž
  0xB8: 0x017E, // ž
  0xBC: 0x0152, // Œ
  0xBD: 0x0153, // œ
  0xBE: 0x0178, // Ÿ
};

XmlElement? _first(XmlDocument document, String localName) =>
    document.descendantElements.where((e) => e.name.local == localName).firstOrNull;

XmlElement? _child(XmlElement parent, String localName) =>
    parent.childElements.where((e) => e.name.local == localName).firstOrNull;

// Converts yyyyMMdd to yyyy-MM-dd. Incomplete dates are dropped.
String? _birthday(String? value) {
  final match = RegExp(r'^(\d{4})(\d{2})(\d{2})$').firstMatch(value ?? '');
  if (match == null) return null;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  final date = DateTime.utc(year, month, day);
  if (month == 0 || day == 0 || date.month != month || date.day != day) return null;
  return '${match[1]}-${match[2]}-${match[3]}';
}

// Only M and W are stored, other values stay empty.
String? _gender(String? value) => switch (value) {
  'M' => kGenderMale,
  'W' => kGenderFemale,
  _ => null,
};

String? _insuranceNumber(String? value) {
  if (value == null) return null;
  final normalized = normalizeInsuranceNumber(value);
  return normalized.isEmpty ? null : normalized;
}
