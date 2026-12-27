import 'dart:convert';

import 'package:app/components/time/local_date_time.dart';

const String kVascularAccessOptionType = 'AccessType';

const String kVascTypeKey = 'type';
const String kVascLocationKey = 'location';
const String kVascSideKey = 'side';
const String kVascSizeKey = 'size';
const String kVascSizeUnitKey = 'sizeUnit';
const String kVascLumensKey = 'lumens';
const String kVascFunctioningLumensKey = 'functioningLumens';
const String kVascInsertionDepthKey = 'insertionDepth';
const String kVascPlacedAtKey = 'placedAt';

const String kVascFlagMalfunction = 'malfunction';
const String kVascFlagCatecholamines = 'catecholamines';
const String kVascFlagIbp = 'ibp';
const String kVascFlagPositionVerified = 'positionVerified';
const String kVascFlagPortNeedle = 'portNeedle';
const String kVascFlagRemoved = 'removed';
const String kVascFlagLimitedAsepsis = 'limitedAsepsis';

const String kVascSideLeft = 'left';
const String kVascSideRight = 'right';

const List<String> kVascStringKeys = [
  kVascTypeKey,
  kVascLocationKey,
  kVascSideKey,
  kVascSizeKey,
  kVascSizeUnitKey,
  kVascLumensKey,
  kVascFunctioningLumensKey,
  kVascInsertionDepthKey,
  kVascPlacedAtKey,
];

const List<String> kVascFlags = [
  kVascFlagCatecholamines,
  kVascFlagIbp,
  kVascFlagPortNeedle,
  kVascFlagPositionVerified,
  kVascFlagLimitedAsepsis,
  kVascFlagMalfunction,
  kVascFlagRemoved,
];

const Set<String> kVascUniversalFlags = {kVascFlagRemoved, kVascFlagLimitedAsepsis};

const Set<String> kVascArterialTypes = {'arterial', 'arterialSheath', 'uac'};

// Intraosseous access is neither venous nor arterial.
const Set<String> kVascVenousTypes = {
  'pvc',
  'midline',
  'cvc',
  'picc',
  'dialysis',
  'port',
  'venousSheath',
  'uvc',
};

String _normalizeKey(String? key) => (key ?? '').trim().toLowerCase();

bool _containsKey(Iterable<String> keys, String key) {
  final normalized = _normalizeKey(key);
  return keys.any((k) => _normalizeKey(k) == normalized);
}

bool vascularAccessIsArterial(String type) => _containsKey(kVascArterialTypes, type);

bool vascularAccessIsVenous(String type) => _containsKey(kVascVenousTypes, type);

class VascularAccessSizeUnit {
  final String unit;
  final String regex;

  const VascularAccessSizeUnit({required this.unit, required this.regex});

  factory VascularAccessSizeUnit.fromJson(Map<String, dynamic> json) {
    return VascularAccessSizeUnit(
      unit: (json['unit'] ?? '').toString(),
      regex: (json['regex'] ?? '').toString(),
    );
  }
}

class VascularAccessLocation {
  final String key;
  final String labelKey;
  final bool hasSide;
  final bool deprecated;
  final String? hintKey;

  const VascularAccessLocation({
    required this.key,
    required this.labelKey,
    required this.hasSide,
    this.deprecated = false,
    this.hintKey,
  });

  factory VascularAccessLocation.fromJson(Map<String, dynamic> json) {
    final hint = json['hintKey']?.toString();
    return VascularAccessLocation(
      key: (json['key'] ?? '').toString(),
      labelKey: (json['labelKey'] ?? '').toString(),
      hasSide: json['hasSide'] == true,
      deprecated: json['deprecated'] == true,
      hintKey: hint == null || hint.isEmpty ? null : hint,
    );
  }
}

class VascularAccessType {
  final String key;
  final String labelKey;
  final bool deprecated;
  final List<VascularAccessSizeUnit> sizeUnits;
  final List<VascularAccessLocation> locations;

  final Map<String, bool> attributes;

  const VascularAccessType({
    required this.key,
    required this.labelKey,
    required this.deprecated,
    required this.sizeUnits,
    required this.locations,
    required this.attributes,
  });

  factory VascularAccessType.fromJson(Map<String, dynamic> json) {
    final attributes = json['attributes'];
    return VascularAccessType(
      key: (json['key'] ?? '').toString(),
      labelKey: (json['labelKey'] ?? '').toString(),
      deprecated: json['deprecated'] == true,
      sizeUnits: _mapList(json['sizeUnits'], VascularAccessSizeUnit.fromJson),
      locations: _mapList(json['locations'], VascularAccessLocation.fromJson),
      attributes: attributes is Map
          ? {for (final e in attributes.entries) e.key.toString(): e.value == true}
          : const {},
    );
  }

  bool has(String attribute) => attributes[attribute] == true;

  bool get hasLumens => has(kVascLumensKey);
  bool get hasInsertionDepth => has(kVascInsertionDepthKey);

  bool allowsFlag(String flag) => kVascUniversalFlags.contains(flag) || has(flag);

  VascularAccessLocation? findLocation(String? key) {
    final normalized = _normalizeKey(key);
    if (normalized.isEmpty) return null;
    for (final location in locations) {
      if (_normalizeKey(location.key) == normalized) return location;
    }
    return null;
  }

  VascularAccessSizeUnit? findSizeUnit(String? unit) {
    final normalized = _normalizeKey(unit);
    if (normalized.isEmpty) return null;
    for (final sizeUnit in sizeUnits) {
      if (_normalizeKey(sizeUnit.unit) == normalized) return sizeUnit;
    }
    return null;
  }
}

class VascularAccessCatalog {
  final String version;
  final List<VascularAccessType> types;

  final Map<String, String> regexes;

  const VascularAccessCatalog({
    required this.version,
    required this.types,
    required this.regexes,
  });

  factory VascularAccessCatalog.fromJson(Map<String, dynamic> json) {
    final regexes = json['regexes'];
    return VascularAccessCatalog(
      version: (json['version'] ?? '').toString(),
      types: _mapList(json['types'], VascularAccessType.fromJson),
      regexes: regexes is Map
          ? {for (final e in regexes.entries) e.key.toString(): (e.value ?? '').toString()}
          : const {},
    );
  }

  static VascularAccessCatalog? tryParse(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return VascularAccessCatalog.fromJson(decoded);
    } catch (_) {}
    return null;
  }

  VascularAccessType? findType(String? key) {
    final normalized = _normalizeKey(key);
    if (normalized.isEmpty) return null;
    for (final type in types) {
      if (_normalizeKey(type.key) == normalized) return type;
    }
    return null;
  }

  String regexFor(String key) => regexes[key] ?? '';
}

List<T> _mapList<T>(Object? raw, T Function(Map<String, dynamic>) fromJson) {
  if (raw is! List) return const [];
  return raw.whereType<Map>().map((e) => fromJson(Map<String, dynamic>.from(e))).toList();
}

bool vascularAccessMatches(String regex, String value) {
  if (regex.isEmpty) return true;
  try {
    return RegExp(regex).hasMatch(value);
  } catch (_) {
    return false;
  }
}

Set<String>? parseVascularAccessAllowedTypes(List<String> options) {
  final allowed = <String>{};
  for (final raw in options) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map && decoded['Type'] == kVascularAccessOptionType) {
        final name = (decoded['Name'] ?? '').toString().trim();
        if (name.isNotEmpty) allowed.add(name);
      }
    } catch (_) {}
  }
  return allowed.isEmpty ? null : allowed;
}

String vascularAccessTypeOption(String typeKey) {
  return jsonEncode({'Type': kVascularAccessOptionType, 'Name': typeKey});
}

bool vascularAccessTypeAllowed(Set<String>? allowedTypes, String type) {
  return allowedTypes == null || _containsKey(allowedTypes, type);
}

class VascularAccessEntry {
  final String type;
  final String location;
  final String side;
  final String size;
  final String sizeUnit;
  final String lumens;
  final String functioningLumens;
  final String insertionDepth;
  final String placedAt;
  final Set<String> flags;

  VascularAccessEntry({
    this.type = '',
    this.location = '',
    this.side = '',
    this.size = '',
    this.sizeUnit = '',
    this.lumens = '',
    this.functioningLumens = '',
    this.insertionDepth = '',
    this.placedAt = '',
    Set<String>? flags,
  }) : flags = flags ?? {};

  bool get isEmpty => type.isEmpty && location.isEmpty;
  bool get isArterial => vascularAccessIsArterial(type);
  DateTime? get placedAtDateTime => LocalDateTimeCodec.decodeDateTime(placedAt);

  factory VascularAccessEntry.fromJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        String read(String key) {
          final value = decoded[key];
          return value is String ? value.trim() : '';
        }

        return VascularAccessEntry(
          type: read(kVascTypeKey),
          location: read(kVascLocationKey),
          side: read(kVascSideKey),
          size: read(kVascSizeKey),
          sizeUnit: read(kVascSizeUnitKey),
          lumens: read(kVascLumensKey),
          functioningLumens: read(kVascFunctioningLumensKey),
          insertionDepth: read(kVascInsertionDepthKey),
          placedAt: read(kVascPlacedAtKey),
          flags: {for (final flag in kVascFlags) if (decoded[flag] == true) flag},
        );
      }
    } catch (_) {}
    return VascularAccessEntry();
  }

  String toJsonString() {
    final values = {
      kVascTypeKey: type,
      kVascLocationKey: location,
      kVascSideKey: side,
      kVascSizeKey: size,
      kVascSizeUnitKey: size.isEmpty ? '' : sizeUnit,
      kVascLumensKey: lumens,
      kVascFunctioningLumensKey: functioningLumens,
      kVascInsertionDepthKey: insertionDepth,
      kVascPlacedAtKey: placedAt,
    };
    return jsonEncode({
      for (final e in values.entries)
        if (e.value.isNotEmpty) e.key: e.value,
      for (final flag in kVascFlags)
        if (flags.contains(flag)) flag: true,
    });
  }
}

bool vascularAccessEntryStructureValid(String raw, Set<String>? allowedTypes) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return false;

    for (final entry in decoded.entries) {
      final value = entry.value;
      if (kVascStringKeys.contains(entry.key)) {
        if (value != null && value is! String) return false;
      } else if (kVascFlags.contains(entry.key)) {
        if (value != null && value is! bool) return false;
      } else {
        return false;
      }
    }

    String read(String key) => ((decoded[key] as String?) ?? '').trim();
    final type = read(kVascTypeKey);
    if (type.isEmpty || read(kVascLocationKey).isEmpty) return false;
    if (!vascularAccessTypeAllowed(allowedTypes, type)) return false;

    final placedAt = read(kVascPlacedAtKey);
    if (placedAt.isNotEmpty && DateTime.tryParse(placedAt) == null) return false;
    return true;
  } catch (_) {
    return false;
  }
}

bool vascularAccessEntryValid(String raw, VascularAccessCatalog catalog, Set<String>? allowedTypes) {
  if (!vascularAccessEntryStructureValid(raw, allowedTypes)) return false;
  final entry = VascularAccessEntry.fromJsonString(raw);

  final type = catalog.findType(entry.type);
  if (type == null) return false;

  final location = type.findLocation(entry.location);
  if (location == null) return false;

  if (entry.side.isNotEmpty) {
    final side = _normalizeKey(entry.side);
    if (!location.hasSide || (side != kVascSideLeft && side != kVascSideRight)) return false;
  }

  if (!_sizeValid(entry, type)) return false;

  if ((entry.lumens.isNotEmpty || entry.functioningLumens.isNotEmpty) && !type.hasLumens) return false;
  if (entry.lumens.isNotEmpty && !vascularAccessMatches(catalog.regexFor(kVascLumensKey), entry.lumens)) {
    return false;
  }
  if (entry.functioningLumens.isNotEmpty) {
    if (entry.lumens.isEmpty ||
        !vascularAccessMatches(catalog.regexFor(kVascFunctioningLumensKey), entry.functioningLumens)) {
      return false;
    }
    if (functioningLumensExceedTotal(entry.lumens, entry.functioningLumens)) return false;
  }

  if (entry.insertionDepth.isNotEmpty &&
      (!type.hasInsertionDepth ||
          !vascularAccessMatches(catalog.regexFor(kVascInsertionDepthKey), entry.insertionDepth))) {
    return false;
  }

  return entry.flags.every(type.allowsFlag);
}

bool _sizeValid(VascularAccessEntry entry, VascularAccessType type) {
  VascularAccessSizeUnit? unit;
  if (entry.sizeUnit.isNotEmpty) {
    unit = type.findSizeUnit(entry.sizeUnit);
    if (unit == null) return false;
  }
  if (entry.size.isEmpty) return true;

  unit ??= type.sizeUnits.length == 1 ? type.sizeUnits.first : null;
  return unit != null && vascularAccessMatches(unit.regex, entry.size);
}

bool functioningLumensExceedTotal(String lumens, String functioningLumens) {
  final total = int.tryParse(lumens.trim());
  final functioning = int.tryParse(functioningLumens.trim());
  return total != null && functioning != null && functioning > total;
}

bool vascularAccessFieldFilled(List<String> values, List<String> options) {
  final allowedTypes = parseVascularAccessAllowedTypes(options);
  final entries = values.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  return entries.isNotEmpty && entries.every((e) => vascularAccessEntryStructureValid(e, allowedTypes));
}
