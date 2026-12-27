import 'dart:convert';

const String kVentilationModeOptionType = 'Mode';

class VentilationParameter {
  final String key;

  final String regexName;
  final String shortLabel;

  const VentilationParameter({
    required this.key,
    required this.regexName,
    required this.shortLabel,
  });
}

const List<VentilationParameter> kVentilationParameters = [
  VentilationParameter(key: 'af', regexName: 'VentAF', shortLabel: 'AF'),
  VentilationParameter(key: 'vt', regexName: 'VentVt', shortLabel: 'Vt'),
  VentilationParameter(key: 'ti', regexName: 'VentTi', shortLabel: 'Ti'),
  VentilationParameter(key: 'te', regexName: 'VentTe', shortLabel: 'Te'),
  VentilationParameter(key: 'ie', regexName: 'VentIE', shortLabel: 'I:E'),
  VentilationParameter(key: 'fio2', regexName: 'VentFiO2', shortLabel: 'FiO2'),
  VentilationParameter(key: 'peep', regexName: 'VentPeep', shortLabel: 'PEEP'),
  VentilationParameter(key: 'pinsp', regexName: 'VentPinsp', shortLabel: 'Pinsp'),
  VentilationParameter(key: 'deltaPinsp', regexName: 'VentDeltaPinsp', shortLabel: 'ΔPinsp'),
  VentilationParameter(key: 'deltaPsupp', regexName: 'VentDeltaPsupp', shortLabel: 'ΔPsupp'),
  VentilationParameter(key: 'pmax', regexName: 'VentPmax', shortLabel: 'Pmax'),
  VentilationParameter(key: 'flow', regexName: 'VentFlow', shortLabel: 'Flow'),
  VentilationParameter(key: 'fhf', regexName: 'VentFhf', shortLabel: 'fHF'),
  VentilationParameter(key: 'amplitude', regexName: 'VentAmplitude', shortLabel: 'Amplitude'),
  VentilationParameter(key: 'map', regexName: 'VentMap', shortLabel: 'MAP'),
];

final Map<String, VentilationParameter> kVentilationParametersByKey = {
  for (final p in kVentilationParameters) p.key: p,
};

const Set<String> kVentilationExclusiveParameters = {'pinsp', 'deltaPinsp'};

const Map<String, List<String>> kVentilationParameterGroups = {
  'timing': ['af', 'ti', 'te', 'ie'],
  'volume': ['vt', 'flow'],
  'pressure': ['peep', 'pinsp', 'deltaPinsp', 'deltaPsupp', 'pmax'],
  'oxygen': ['fio2'],
  'hfo': ['fhf', 'amplitude', 'map'],
};

int _ventilationParameterIndex(String key) {
  final idx = kVentilationParameters.indexWhere((p) => p.key == key);
  return idx == -1 ? kVentilationParameters.length : idx;
}

List<String> sortVentilationParameters(Iterable<String> keys) {
  return keys.toList()
    ..sort((a, b) => _ventilationParameterIndex(a).compareTo(_ventilationParameterIndex(b)));
}

String normalizeVentilationModeName(String name) => name.trim().toLowerCase();

class VentilationMode {
  final String name;
  final List<String> parameters;

  const VentilationMode({required this.name, required this.parameters});

  static VentilationMode? fromOption(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['Type'] != kVentilationModeOptionType) return null;
      final params = decoded['Parameters'];
      return VentilationMode(
        name: (decoded['Name'] ?? '').toString(),
        parameters: params is List ? params.map((e) => e.toString()).toList() : const [],
      );
    } catch (_) {
      return null;
    }
  }

  String toOption() {
    return jsonEncode({
      'Type': kVentilationModeOptionType,
      'Name': name,
      'Parameters': parameters,
    });
  }
}

List<VentilationMode> parseVentilationModes(List<String> options) {
  return options.map(VentilationMode.fromOption).whereType<VentilationMode>().toList();
}

VentilationMode? findVentilationMode(List<VentilationMode> modes, String name) {
  final normalized = normalizeVentilationModeName(name);
  if (normalized.isEmpty) return null;
  for (final mode in modes) {
    if (normalizeVentilationModeName(mode.name) == normalized) return mode;
  }
  return null;
}

enum VentilationModeIssue {
  emptyName,
  duplicateName,
  noParameters,
  unknownParameter,
  duplicateParameter,
  pinspConflict,
}

Set<VentilationModeIssue> ventilationModeIssues(VentilationMode mode, List<VentilationMode> allModes) {
  final issues = <VentilationModeIssue>{};
  final normalized = normalizeVentilationModeName(mode.name);

  if (normalized.isEmpty) {
    issues.add(VentilationModeIssue.emptyName);
  } else if (allModes.where((m) => normalizeVentilationModeName(m.name) == normalized).length > 1) {
    issues.add(VentilationModeIssue.duplicateName);
  }
  if (mode.parameters.isEmpty) {
    issues.add(VentilationModeIssue.noParameters);
  }
  if (mode.parameters.any((p) => !kVentilationParametersByKey.containsKey(p))) {
    issues.add(VentilationModeIssue.unknownParameter);
  }
  if (mode.parameters.toSet().length != mode.parameters.length) {
    issues.add(VentilationModeIssue.duplicateParameter);
  }
  if (kVentilationExclusiveParameters.every(mode.parameters.contains)) {
    issues.add(VentilationModeIssue.pinspConflict);
  }
  return issues;
}

bool ventilationTemplateValid(List<VentilationMode> modes) {
  return modes.isNotEmpty && modes.every((m) => ventilationModeIssues(m, modes).isEmpty);
}

const String kVentilationTimestampKey = 'timestamp';
const String kVentilationModeKey = 'mode';

bool ventilationEntryValid(String raw, List<VentilationMode> modes) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return false;

    final timestamp = decoded[kVentilationTimestampKey];
    if (timestamp is! String || DateTime.tryParse(timestamp.trim()) == null) return false;

    final modeName = decoded[kVentilationModeKey];
    if (modeName is! String) return false;
    final mode = findVentilationMode(modes, modeName);
    if (mode == null) return false;

    for (final entry in decoded.entries) {
      if (entry.key == kVentilationTimestampKey || entry.key == kVentilationModeKey) continue;
      if (!mode.parameters.contains(entry.key)) return false;
      if (entry.value != null && entry.value is! String) return false;
    }
    return true;
  } catch (_) {
    return false;
  }
}

bool ventilationFieldFilled(List<String> values, List<String> options) {
  final modes = parseVentilationModes(options);
  final entries = values.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  return entries.isNotEmpty && entries.every((e) => ventilationEntryValid(e, modes));
}

class VentilationParameterRule {
  final String regex;
  final String unit;

  const VentilationParameterRule({required this.regex, required this.unit});

  bool matches(String value) {
    if (regex.isEmpty) return true;
    try {
      return RegExp(regex).hasMatch(value);
    } catch (_) {
      return false;
    }
  }
}

Map<String, VentilationParameterRule> resolveVentilationRules(Map<String, Map<String, dynamic>> storedRegexes) {
  final rules = <String, VentilationParameterRule>{};
  for (final p in kVentilationParameters) {
    final stored = storedRegexes[p.regexName];
    if (stored == null) continue;
    rules[p.key] = VentilationParameterRule(
      regex: (stored['regex'] ?? '').toString(),
      unit: (stored['unit'] ?? '').toString(),
    );
  }
  return rules;
}

// Reads a number with comma or dot as decimal separator.
double? parseVentilationNumber(String value) {
  return double.tryParse(value.trim().replaceAll(',', '.'));
}
