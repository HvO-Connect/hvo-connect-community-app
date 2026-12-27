import 'dart:convert';

// Parts of a trip that have to be filled in.
const List<String> kVehicleTripRequiredTypes = [
  'VehicleId',
  'Start',
  'End',
  'UsageStart',
  'UsageEnd',
  'Purpose',
  'DriverName',
];

// Free text is allowed without template options, otherwise only one of the options.
bool vehicleTripPurposeAllowed(String purpose, List<String> options) {
  if (options.isEmpty) return true;
  final trimmed = purpose.trim();
  return options.any((option) => option.trim() == trimmed);
}

// Whether all required parts are filled in and the purpose is allowed.
bool vehicleTripFieldFilled(List<String> values, List<String> options) {
  final valuesByType = <String, String>{};
  for (final raw in values) {
    final s = raw.trim();
    if (s.isEmpty) continue;
    try {
      final decoded = jsonDecode(s);
      if (decoded is Map<String, dynamic>) {
        final type = (decoded['Type'] ?? '').toString();
        if (type.isNotEmpty) valuesByType[type] = (decoded['Value'] ?? '').toString().trim();
      }
    } catch (_) {}
  }
  if (!kVehicleTripRequiredTypes.every((type) => (valuesByType[type] ?? '').isNotEmpty)) return false;
  return vehicleTripPurposeAllowed(valuesByType['Purpose']!, options);
}
