import 'dart:convert';

import 'package:app/components/address_book/protocol_address.dart';

const String addressNameType = 'Name';

const Set<String> addressTypesClearingName = {'Street', 'ZipCode', 'City'};

class AddressBookEntry {
  final String name;
  final String? category;
  final String street;
  final String? houseNumber;
  final String zipCode;
  final String city;
  final String? country;

  const AddressBookEntry({
    required this.name,
    this.category,
    required this.street,
    this.houseNumber,
    required this.zipCode,
    required this.city,
    this.country,
  });

  static String? _optional(dynamic value) {
    if (value is! String || value.trim().isEmpty) return null;
    return value;
  }

  static AddressBookEntry? tryFromJson(dynamic json) {
    if (json is! Map) return null;
    final name = json['name'];
    final street = json['street'];
    final zipCode = json['zipCode'];
    final city = json['city'];
    if (name is! String || street is! String || zipCode is! String || city is! String) return null;
    return AddressBookEntry(
      name: name,
      category: _optional(json['category']),
      street: street,
      houseNumber: _optional(json['houseNumber']),
      zipCode: zipCode,
      city: city,
      country: _optional(json['country']),
    );
  }

  Map<String, String> get valuesByType => {
        'Street': street,
        'house number': houseNumber ?? '',
        'Addition': '',
        'ZipCode': zipCode,
        'City': city,
        'Country': country ?? '',
      };

  String get streetLine => [street, houseNumber].whereType<String>().join(' ');

  String get cityLine => [zipCode, city].join(' ');
}

class AddressBook {
  final String version;
  final List<AddressBookEntry> entries;

  const AddressBook({required this.version, required this.entries});

  static AddressBook? tryParse(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map) return null;
      final version = decoded['version'];
      final entries = decoded['entries'];
      if (version is! String || entries is! List) return null;
      return AddressBook(
        version: version,
        entries: entries.map(AddressBookEntry.tryFromJson).whereType<AddressBookEntry>().toList(),
      );
    } catch (_) {
      return null;
    }
  }
}

class AddressBookGroup {
  final String? category;
  final List<AddressBookEntry> entries;

  const AddressBookGroup(this.category, this.entries);
}

List<AddressBookGroup> groupAddressBook(List<AddressBookEntry> entries) {
  final groups = <String, AddressBookGroup>{};
  final other = <AddressBookEntry>[];

  for (final entry in entries) {
    final category = entry.category;
    if (category == null) {
      other.add(entry);
      continue;
    }
    groups.putIfAbsent(category.toLowerCase(), () => AddressBookGroup(category, [])).entries.add(entry);
  }

  return [
    ...groups.values,
    if (other.isNotEmpty) AddressBookGroup(null, other),
  ];
}

bool addressBookEntryMatches(AddressBookEntry entry, String query) {
  final haystack = '${entry.name} ${entry.street} ${entry.city}'.toLowerCase();
  return query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).every(haystack.contains);
}

Map<String, dynamic>? _decodeValue(String raw) {
  if (raw.trim().isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? decoded : null;
  } catch (_) {
    return null;
  }
}

String? addressNameOf(List<String> values) {
  for (final raw in values) {
    final decoded = _decodeValue(raw);
    if (decoded?['Type'] == addressNameType) {
      final name = decoded!['Value']?.toString() ?? '';
      return name.trim().isEmpty ? null : name;
    }
  }
  return null;
}

String encodeAddressName(String name) =>
    jsonEncode({'Type': addressNameType, 'Value': name});

List<String> applyAddressBookEntry({
  required List<String> options,
  required AddressBookEntry entry,
}) =>
    applyPickedAddress(options: options, address: PickedAddress.fromBookEntry(entry));
