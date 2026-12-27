import 'dart:convert';

import 'package:app/components/address_book/address_book.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/category_handler/personal_data.dart';

// An address picked from the address book or another field.
class PickedAddress {
  // Only set for address book entries.
  final String? bookName;
  final String street;
  final String houseNumber;
  final String addition;
  final String zipCode;
  final String city;
  final String country;

  const PickedAddress({
    this.bookName,
    this.street = '',
    this.houseNumber = '',
    this.addition = '',
    this.zipCode = '',
    this.city = '',
    this.country = '',
  });

  factory PickedAddress.fromBookEntry(AddressBookEntry entry) => PickedAddress(
        bookName: entry.name,
        street: entry.street,
        houseNumber: entry.houseNumber ?? '',
        zipCode: entry.zipCode,
        city: entry.city,
        country: entry.country ?? '',
      );

  static String _join(List<String> parts, String separator) =>
      parts.map((p) => p.trim()).where((p) => p.isNotEmpty).join(separator);

  // Street, house number, zip code and city in one line, without empty parts.
  String get oneLine => _join([_join([street, houseNumber], ' '), _join([zipCode, city], ' ')], ', ');

  // Country alone does not count as an address.
  bool get hasAddress => [street, houseNumber, zipCode, city].any((p) => p.trim().isNotEmpty);
}

// A filled-in address of another field in the protocol.
class ProtocolAddressSource {
  final String fieldId;
  final String label;
  final PickedAddress address;

  const ProtocolAddressSource({required this.fieldId, required this.label, required this.address});
}

const String _addressFieldType = 'Address';
const String _personalDataFieldType = 'Personaldata';

Map<String, String> _valuesByType(List<String> values) {
  final result = <String, String>{};
  for (final raw in values) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map && decoded['Type'] is String) {
        result[decoded['Type'] as String] = decoded['Value']?.toString() ?? '';
      }
    } catch (_) {}
  }
  return result;
}

PickedAddress? _addressOf(Field field) {
  final v = _valuesByType(field.value);
  return switch (field.type) {
    _addressFieldType => PickedAddress(
        street: v['Street'] ?? '',
        houseNumber: v['house number'] ?? '',
        addition: v['Addition'] ?? '',
        zipCode: v['ZipCode'] ?? '',
        city: v['City'] ?? '',
        country: v['Country'] ?? '',
      ),
    _personalDataFieldType => PickedAddress(
        street: v[kPersonalStreet] ?? '',
        houseNumber: v[kPersonalHouseNumber] ?? '',
        zipCode: v[kPersonalZipCode] ?? '',
        city: v[kPersonalCity] ?? '',
      ),
    _ => null,
  };
}

// All addresses filled in in the protocol, in protocol order.
// Hidden fields and the excluded field are left out.
List<ProtocolAddressSource> protocolAddressSources({
  required List<Category> categories,
  required Map<String, String> fieldNames,
  required String excludeFieldId,
  required String addressFallbackLabel,
  required String personalDataFallbackLabel,
}) {
  return [
    for (final category in categories)
      for (final field in category.elements)
        if (field.id != excludeFieldId && !field.hiddenByRuleset)
          if (_addressOf(field) case final address? when address.hasAddress)
            ProtocolAddressSource(
              fieldId: field.id,
              label: (fieldNames[field.id]?.trim().isNotEmpty ?? false)
                  ? fieldNames[field.id]!.trim()
                  : (field.type == _addressFieldType ? addressFallbackLabel : personalDataFallbackLabel),
              address: address,
            ),
  ];
}

// Fills the options of an address field with the picked address.
List<String> applyPickedAddress({
  required List<String> options,
  required PickedAddress address,
}) {
  final valuesByType = {
    'Street': address.street,
    'house number': address.houseNumber,
    'Addition': address.addition,
    'ZipCode': address.zipCode,
    'City': address.city,
    'Country': address.country,
  };

  return [
    if (address.bookName case final name?) encodeAddressName(name),
    for (final raw in options)
      if (_decodeOption(raw) case final option?)
        jsonEncode({
          'Name': option['Name'] ?? '',
          'Type': option['Type'] ?? '',
          'Value': valuesByType[option['Type']] ?? '',
        }),
  ];
}

Map<String, dynamic>? _decodeOption(String raw) {
  try {
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? decoded : null;
  } catch (_) {
    return null;
  }
}

// The address values of a personal data field.
Map<String, String> personalDataAddressValues(PickedAddress address) => {
      kPersonalStreet: address.street,
      kPersonalHouseNumber: address.houseNumber,
      kPersonalZipCode: address.zipCode,
      kPersonalCity: address.city,
    };
