import 'dart:convert';

import 'package:app/components/time/local_date_time.dart';

const String kBloodGasOptionType = 'Parameter';

const String kBloodGasTimestampKey = 'timestamp';
const String kBloodGasSampleTypeKey = 'sampleType';
const String kBloodGasOxygenDeliveryKey = 'oxygenDelivery';
const String kBloodGasTemperatureCorrectedKey = 'temperatureCorrected';
const String kBloodGasTemperatureKey = 'temperature';
const String kBloodGasUnitSuffix = 'Unit';

// Sampling conditions do not count as measured values and allow no "<" or ">".
const String kBloodGasContextGroup = 'context';

// Only these values can be negative.
const Set<String> kBloodGasSignedParameters = {'beB', 'beEcf', 'anionGap'};

const String kBloodGasComparatorLess = '<';
const String kBloodGasComparatorGreater = '>';

const Set<String> _kReservedKeys = {
  'timestamp',
  'sampletype',
  'oxygendelivery',
  'temperaturecorrected',
};

String _normalizeKey(String? key) => (key ?? '').trim().toLowerCase();

bool _sameKey(String? a, String? b) => _normalizeKey(a) == _normalizeKey(b);

T? _findByKey<T>(Iterable<T> items, String? key, String Function(T) keyOf) {
  final normalized = _normalizeKey(key);
  if (normalized.isEmpty) return null;
  for (final item in items) {
    if (_normalizeKey(keyOf(item)) == normalized) return item;
  }
  return null;
}

List<T> _mapList<T>(Object? raw, T Function(Map<String, dynamic>) fromJson) {
  if (raw is! List) return const [];
  return raw.whereType<Map>().map((e) => fromJson(Map<String, dynamic>.from(e))).toList();
}

bool bloodGasMatches(String regex, String value) {
  if (regex.isEmpty) return true;
  try {
    return RegExp(regex).hasMatch(value);
  } catch (_) {
    return false;
  }
}

class BloodGasUnit {
  final String unit;
  final String regex;

  const BloodGasUnit({required this.unit, required this.regex});

  factory BloodGasUnit.fromJson(Map<String, dynamic> json) {
    return BloodGasUnit(
      unit: (json['unit'] ?? '').toString(),
      regex: (json['regex'] ?? '').toString(),
    );
  }
}

class BloodGasOption {
  final String key;
  final String labelKey;
  final bool deprecated;

  const BloodGasOption({required this.key, required this.labelKey, this.deprecated = false});

  factory BloodGasOption.fromJson(Map<String, dynamic> json) {
    return BloodGasOption(
      key: (json['key'] ?? '').toString(),
      labelKey: (json['labelKey'] ?? '').toString(),
      deprecated: json['deprecated'] == true,
    );
  }
}

class BloodGasParameter {
  final String key;
  final String labelKey;
  final String group;
  final bool deprecated;

  final List<BloodGasUnit> units;

  const BloodGasParameter({
    required this.key,
    required this.labelKey,
    required this.group,
    required this.units,
    this.deprecated = false,
  });

  factory BloodGasParameter.fromJson(Map<String, dynamic> json) {
    return BloodGasParameter(
      key: (json['key'] ?? '').toString(),
      labelKey: (json['labelKey'] ?? '').toString(),
      group: (json['group'] ?? '').toString(),
      deprecated: json['deprecated'] == true,
      units: _mapList(json['units'], BloodGasUnit.fromJson),
    );
  }

  bool get isContext => group == kBloodGasContextGroup;

  bool get allowsComparator => !isContext;

  bool get allowsSign => kBloodGasSignedParameters.any((k) => _sameKey(k, key));

  bool get hasUnitChoice => units.length > 1;

  BloodGasUnit get defaultUnit => units.isEmpty ? const BloodGasUnit(unit: '', regex: '') : units.first;

  BloodGasUnit? findUnit(String? unit) {
    if (unit == null) return null;
    final normalized = _normalizeKey(unit);
    for (final u in units) {
      if (_normalizeKey(u.unit) == normalized) return u;
    }
    return null;
  }
}

class BloodGasCatalog {
  final String version;
  final List<BloodGasOption> groups;
  final List<BloodGasParameter> parameters;
  final List<BloodGasOption> sampleTypes;
  final List<BloodGasOption> oxygenDeliveries;

  const BloodGasCatalog({
    required this.version,
    required this.groups,
    required this.parameters,
    required this.sampleTypes,
    required this.oxygenDeliveries,
  });

  factory BloodGasCatalog.fromJson(Map<String, dynamic> json) {
    return BloodGasCatalog(
      version: (json['version'] ?? '').toString(),
      groups: _mapList(json['groups'], BloodGasOption.fromJson),
      parameters: _mapList(json['parameters'], BloodGasParameter.fromJson),
      sampleTypes: _mapList(json['sampleTypes'], BloodGasOption.fromJson),
      oxygenDeliveries: _mapList(json['oxygenDeliveries'], BloodGasOption.fromJson),
    );
  }

  static BloodGasCatalog? tryParse(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return BloodGasCatalog.fromJson(decoded);
    } catch (_) {}
    return null;
  }

  BloodGasParameter? findParameter(String? key) => _findByKey(parameters, key, (p) => p.key);

  BloodGasOption? findGroup(String? key) => _findByKey(groups, key, (g) => g.key);

  BloodGasOption? findSampleType(String? key) => _findByKey(sampleTypes, key, (s) => s.key);

  BloodGasOption? findOxygenDelivery(String? key) => _findByKey(oxygenDeliveries, key, (o) => o.key);
}

class BloodGasParameterOption {
  final String name;
  final String? unit;

  const BloodGasParameterOption({required this.name, this.unit});

  static BloodGasParameterOption? fromOption(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map || decoded['Type'] != kBloodGasOptionType) return null;
      final name = (decoded['Name'] ?? '').toString().trim();
      if (name.isEmpty) return null;
      final unit = decoded['Unit']?.toString().trim();
      return BloodGasParameterOption(name: name, unit: unit == null || unit.isEmpty ? null : unit);
    } catch (_) {
      return null;
    }
  }

  String toOption() {
    return jsonEncode({
      'Type': kBloodGasOptionType,
      'Name': name,
      if (unit != null && unit!.isNotEmpty) 'Unit': unit,
    });
  }
}

// Empty means that all parameters are offered.
List<BloodGasParameterOption> parseBloodGasParameterOptions(List<String> options) {
  return options.map(BloodGasParameterOption.fromOption).whereType<BloodGasParameterOption>().toList();
}

BloodGasParameterOption? findBloodGasParameterOption(List<BloodGasParameterOption> options, String key) {
  return _findByKey(options, key, (o) => o.name);
}

bool bloodGasParameterAllowed(List<BloodGasParameterOption> options, String key) {
  return options.isEmpty || findBloodGasParameterOption(options, key) != null;
}

// Parameters offered in the protocol, in catalog order.
// Without a selection in the template, all that are not deprecated.
List<BloodGasParameter> bloodGasOfferedParameters(BloodGasCatalog catalog, List<BloodGasParameterOption> options) {
  if (options.isEmpty) return catalog.parameters.where((p) => !p.deprecated).toList();
  return catalog.parameters.where((p) => findBloodGasParameterOption(options, p.key) != null).toList();
}

// Preselected unit from the template, otherwise the first of the catalog.
BloodGasUnit bloodGasPreselectedUnit(BloodGasParameter parameter, List<BloodGasParameterOption> options) {
  return parameter.findUnit(findBloodGasParameterOption(options, parameter.key)?.unit) ?? parameter.defaultUnit;
}

// Keeps the value as entered, but with a normal minus sign.
String normalizeBloodGasValue(String raw) => raw.trim().replaceAll('−', '-');

// Splits a leading "<" or ">" from the value.
(String, String) splitBloodGasComparator(String value) {
  final trimmed = value.trim();
  if (trimmed.startsWith(kBloodGasComparatorLess) || trimmed.startsWith(kBloodGasComparatorGreater)) {
    return (trimmed.substring(0, 1), trimmed.substring(1).trim());
  }
  return ('', trimmed);
}

// Puts the sign in front of the value. A typed sign wins.
String composeBloodGasValue(String comparator, String number) {
  final value = normalizeBloodGasValue(number);
  if (value.isEmpty) return '';
  final (typed, _) = splitBloodGasComparator(value);
  return typed.isNotEmpty ? value : '$comparator$value';
}

class BloodGasSample {
  final String timestamp;
  final String sampleType;
  final String oxygenDelivery;
  final bool temperatureCorrected;

  // Value by parameter key.
  final Map<String, String> values;

  // Unit by parameter key.
  final Map<String, String> units;

  BloodGasSample({
    this.timestamp = '',
    this.sampleType = '',
    this.oxygenDelivery = '',
    this.temperatureCorrected = false,
    Map<String, String>? values,
    Map<String, String>? units,
  })  : values = values ?? {},
        units = units ?? {};

  DateTime? get dateTime => LocalDateTimeCodec.decodeDateTime(timestamp);

  String? valueFor(String key) => _findByKey(values.entries, key, (e) => e.key)?.value;

  String? unitFor(String key) => _findByKey(units.entries, key, (e) => e.key)?.value;

  // Reads broken entries as far as possible, so no stored data is lost.
  factory BloodGasSample.fromJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        String read(Object? value) => value == null ? '' : value.toString().trim();

        final values = <String, String>{};
        final units = <String, String>{};
        var timestamp = '';
        var sampleType = '';
        var oxygenDelivery = '';
        var corrected = false;

        for (final e in decoded.entries) {
          final key = _normalizeKey(e.key);
          if (key == 'temperaturecorrected') {
            corrected = e.value == true;
          } else if (key == 'timestamp') {
            timestamp = read(e.value);
          } else if (key == 'sampletype') {
            sampleType = read(e.value);
          } else if (key == 'oxygendelivery') {
            oxygenDelivery = read(e.value);
          } else if (_isUnitKey(e.key)) {
            final unit = read(e.value);
            if (unit.isNotEmpty) units[_unitParameter(e.key)] = unit;
          } else {
            final value = read(e.value);
            if (value.isNotEmpty) values[e.key] = value;
          }
        }

        return BloodGasSample(
          timestamp: timestamp,
          sampleType: sampleType,
          oxygenDelivery: oxygenDelivery,
          temperatureCorrected: corrected,
          values: values,
          units: units,
        );
      }
    } catch (_) {}
    return BloodGasSample();
  }

  String toJsonString() {
    final json = <String, dynamic>{
      kBloodGasTimestampKey: timestamp,
      kBloodGasSampleTypeKey: sampleType,
      if (oxygenDelivery.isNotEmpty) kBloodGasOxygenDeliveryKey: oxygenDelivery,
    };
    for (final e in values.entries) {
      if (e.value.isEmpty) continue;
      json[e.key] = e.value;
      final unit = unitFor(e.key) ?? '';
      if (unit.isNotEmpty) json['${e.key}$kBloodGasUnitSuffix'] = unit;
      if (_sameKey(e.key, kBloodGasTemperatureKey) && temperatureCorrected) {
        json[kBloodGasTemperatureCorrectedKey] = true;
      }
    }
    return jsonEncode(json);
  }
}

bool _isUnitKey(String key) {
  return key.length > kBloodGasUnitSuffix.length &&
      key.toLowerCase().endsWith(kBloodGasUnitSuffix.toLowerCase());
}

String _unitParameter(String unitKey) => unitKey.substring(0, unitKey.length - kBloodGasUnitSuffix.length);

enum BloodGasSampleIssue {
  missingTimestamp,
  missingSampleType,
  unknownSampleType,
  unknownOxygenDelivery,
  unknownParameter,
  parameterNotOffered,
  invalidUnit,
  invalidValue,
  noMeasuredValue,
  correctedWithoutTemperature,
}

Set<BloodGasSampleIssue> bloodGasSampleIssues(
  BloodGasSample sample,
  BloodGasCatalog catalog,
  List<BloodGasParameterOption> options,
) {
  final issues = <BloodGasSampleIssue>{};

  if (sample.dateTime == null) issues.add(BloodGasSampleIssue.missingTimestamp);

  if (sample.sampleType.isEmpty) {
    issues.add(BloodGasSampleIssue.missingSampleType);
  } else if (catalog.findSampleType(sample.sampleType) == null) {
    issues.add(BloodGasSampleIssue.unknownSampleType);
  }

  if (sample.oxygenDelivery.isNotEmpty && catalog.findOxygenDelivery(sample.oxygenDelivery) == null) {
    issues.add(BloodGasSampleIssue.unknownOxygenDelivery);
  }

  for (final e in sample.units.entries) {
    final parameter = catalog.findParameter(e.key);
    if (parameter == null) {
      issues.add(BloodGasSampleIssue.unknownParameter);
    } else if (parameter.findUnit(e.value) == null) {
      issues.add(BloodGasSampleIssue.invalidUnit);
    }
  }

  var hasMeasuredValue = false;
  for (final e in sample.values.entries) {
    final parameter = catalog.findParameter(e.key);
    if (parameter == null) {
      issues.add(BloodGasSampleIssue.unknownParameter);
      continue;
    }
    if (!bloodGasParameterAllowed(options, parameter.key)) {
      issues.add(BloodGasSampleIssue.parameterNotOffered);
    }

    final sentUnit = sample.unitFor(e.key);
    final unit = sentUnit != null
        ? parameter.findUnit(sentUnit)
        : (parameter.units.length == 1 ? parameter.units.first : null);
    if (unit == null) {
      issues.add(BloodGasSampleIssue.invalidUnit);
    } else if (!bloodGasMatches(unit.regex, e.value)) {
      issues.add(BloodGasSampleIssue.invalidValue);
    }

    if (!parameter.isContext) hasMeasuredValue = true;
  }

  if (!hasMeasuredValue) issues.add(BloodGasSampleIssue.noMeasuredValue);

  if (sample.temperatureCorrected && (sample.valueFor(kBloodGasTemperatureKey) ?? '').isEmpty) {
    issues.add(BloodGasSampleIssue.correctedWithoutTemperature);
  }

  return issues;
}

// Checks form, required values and template selection without the catalog.
bool bloodGasEntryStructureValid(String raw, List<BloodGasParameterOption> options) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return false;

    final seen = <String>{};
    for (final key in decoded.keys) {
      if (!seen.add(_normalizeKey(key))) return false;
    }

    var hasValue = false;
    for (final e in decoded.entries) {
      final value = e.value;
      if (_sameKey(e.key, kBloodGasTemperatureCorrectedKey)) {
        if (value != null && value is! bool) return false;
        continue;
      }
      if (value != null && value is! String) return false;
      if (_kReservedKeys.contains(_normalizeKey(e.key))) continue;

      final text = (value as String? ?? '').trim();
      if (_isUnitKey(e.key)) {
        if (text.isNotEmpty && !bloodGasParameterAllowed(options, _unitParameter(e.key))) return false;
        continue;
      }
      if (text.isEmpty) continue;
      if (!bloodGasParameterAllowed(options, e.key)) return false;
      hasValue = true;
    }

    final sample = BloodGasSample.fromJsonString(raw);
    if (sample.dateTime == null || sample.sampleType.isEmpty || !hasValue) return false;
    if (sample.temperatureCorrected && (sample.valueFor(kBloodGasTemperatureKey) ?? '').isEmpty) return false;
    return true;
  } catch (_) {
    return false;
  }
}

bool bloodGasEntryValid(String raw, BloodGasCatalog catalog, List<BloodGasParameterOption> options) {
  if (!bloodGasEntryStructureValid(raw, options)) return false;
  return bloodGasSampleIssues(BloodGasSample.fromJsonString(raw), catalog, options).isEmpty;
}

bool bloodGasFieldFilled(List<String> values, List<String> options) {
  final parsedOptions = parseBloodGasParameterOptions(options);
  final entries = values.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  return entries.isNotEmpty && entries.every((e) => bloodGasEntryStructureValid(e, parsedOptions));
}

// Entries without a time are placed at the end.
void sortBloodGasSamples(List<String> rawValues) {
  final times = {for (final raw in rawValues) raw: BloodGasSample.fromJsonString(raw).dateTime};
  final indexed = rawValues.indexed.toList()
    ..sort((a, b) {
      final ta = times[a.$2];
      final tb = times[b.$2];
      if (ta == null || tb == null) {
        if (ta == null && tb == null) return a.$1.compareTo(b.$1);
        return ta == null ? 1 : -1;
      }
      final cmp = ta.compareTo(tb);
      return cmp != 0 ? cmp : a.$1.compareTo(b.$1);
    });
  rawValues
    ..clear()
    ..addAll(indexed.map((e) => e.$2));
}
