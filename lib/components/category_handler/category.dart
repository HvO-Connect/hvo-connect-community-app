import 'dart:convert';
import 'ventilation.dart';
import 'vascular_access.dart';
import 'blood_gas.dart';
import 'personal_data.dart';
import 'vehicle_trip.dart';

// Status times that are always part of the field.
const List<String> _kStatusTimesFixedTypes = [
  'Status3',
  'Status4',
  'Status7',
  'Status8',
  'Einsatzende',
];

const List<String> _kStatusTimesExtraTypes = ['Alarmzeit', 'Datum'];

Set<String> _statusTimesConfiguredExtraTypes(List<String> options) {
  final types = <String>{};

  for (final option in options) {
    try {
      final decoded = jsonDecode(option);
      if (decoded is Map<String, dynamic>) {
        final type = (decoded['Type'] ?? '').toString();
        if (_kStatusTimesExtraTypes.contains(type)) {
          types.add(type);
        }
      }
    } catch (_) {}
  }

  return types;
}

Map<String, String> _statusTimesValuesByType(List<String> values) {
  final Map<String, String> valuesByType = {};

  for (final raw in values) {
    final value = raw.toString().trim();
    if (value.isEmpty) continue;

    try {
      final decoded = jsonDecode(value);
      if (decoded is Map<String, dynamic>) {
        final type = (decoded['Type'] ?? '').toString();
        final fieldValue = (decoded['Value'] ?? '').toString().trim();
        if (type.isNotEmpty) {
          valuesByType[type] = fieldValue;
        }
      }
    } catch (_) {}
  }

  return valuesByType;
}

bool statusTimesFieldMissing(Field field) {
  if (!field.isMandatory) {
    return false;
  }

  final extraTypes = _statusTimesConfiguredExtraTypes(field.options);
  final valuesByType = _statusTimesValuesByType(field.value);

  if (field.effectiveDeactivateMandatory) {
    return extraTypes.any((type) => (valuesByType[type] ?? '').isEmpty);
  }

  final expected = {..._kStatusTimesFixedTypes, ...extraTypes};
  return expected.any((type) => (valuesByType[type] ?? '').isEmpty);
}

const String kGcsEyeClosed = 'C';
const String kGcsVerbalTube = 'T';
const List<String> kGcsEyeValues = ['4', '3', '2', '1', kGcsEyeClosed];
const List<String> kGcsVerbalValues = ['5', '4', '3', '2', '1', kGcsVerbalTube];
const List<String> kGcsMotorValues = ['6', '5', '4', '3', '2', '1'];

bool glasgowComaScaleEntryValid(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return false;
    String read(String key) => (decoded[key] ?? '').toString().trim().toUpperCase();
    return DateTime.tryParse((decoded['timestamp'] ?? '').toString().trim()) != null &&
        kGcsEyeValues.contains(read('eye')) &&
        kGcsVerbalValues.contains(read('verbal')) &&
        kGcsMotorValues.contains(read('motor'));
  } catch (_) {
    return false;
  }
}

bool glasgowComaScaleFieldFilled(Field field) {
  final entries = field.value.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  return entries.isNotEmpty && entries.every(glasgowComaScaleEntryValid);
}

class Category {
  final String name;
  String comment;
  final List<Field> elements;

  bool allMandatoryFilled = false;
  int notFilledButMandatory = 0;
  Set<String> notFilledMandatoryFieldIds = const {};

  Category({
    required this.name,
    required this.comment,
    required this.elements,
  }){
    updateMandatoryStatus();
  }

  // Conditions come from the template only. Rules stored in the protocol are ignored.
  factory Category.fromJson(Map<String, dynamic> json, Map<String, FieldMeta> fieldMetaMap) {
    return Category(
      name: json['Name'] ?? '',
      comment: json['comment'] ?? '',
      elements: (json['Elements'] as List<dynamic>)
          .map((element) => Field.fromJson(Map<String, dynamic>.from(element), fieldMetaMap))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'comment': comment,
      'Elements': elements.map((element) => element.toJson()).toList(),
    };
  }

  // A category whose fields are all hidden is left out.
  bool get isVisible => elements.isEmpty || elements.any((field) => !field.hiddenByRuleset);

  void updateMandatoryStatus() {
    notFilledMandatoryFieldIds = missingMandatoryFieldIds.toSet();
    notFilledButMandatory = notFilledMandatoryFieldIds.length;
    allMandatoryFilled = allMandatoryFieldsFilled();
  }

  bool isMandatoryFieldMissing(Field field) {
    if (field.type == 'StatusTimes') {
      return statusTimesFieldMissing(field);
    }

    if (!field.isMandatory || field.effectiveDeactivateMandatory) {
      return false;
    }

    if (field.type == 'MultipleCheckbox') {
      final normalizedValues = field.value
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet();

      final normalizedOptions = field.options
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet();

      return !normalizedOptions.every(normalizedValues.contains);
    }

    if (field.type == 'Odometer') {
      final Map<String, String> valuesByType = {};

      for (final raw in field.value) {
        final value = raw.toString().trim();

        if (value.isEmpty) {
          continue;
        }

        try {
          final decoded = jsonDecode(value);

          if (decoded is Map<String, dynamic>) {
            final type = (decoded['Type'] ?? '').toString();
            final fieldValue =
            (decoded['Value'] ?? '').toString().trim();

            if (type.isNotEmpty) {
              valuesByType[type] = fieldValue;
            }
          }
        } catch (_) {}
      }

      final vehicle = valuesByType['Vehicle'] ?? '';
      final start = valuesByType['Start'] ?? '';
      final end = valuesByType['End'] ?? '';

      final allFilled =
          vehicle.isNotEmpty &&
              start.isNotEmpty &&
              end.isNotEmpty;

      return !allFilled;
    }

    if (field.type == 'VehicleTrip') {
      return !vehicleTripFieldFilled(field.value, field.options);
    }

    if (field.type == 'MultipleAidServices') {
      if (field.value.isEmpty) {
        return true;
      }

      for (final raw in field.value) {
        final value = raw.toString().trim();

        if (value.isEmpty) {
          return true;
        }

        try {
          final decoded = jsonDecode(value);

          if (decoded is! Map<String, dynamic>) {
            return true;
          }

          final patient =
          (decoded['PatientName'] ?? '').toString().trim();

          final time =
          (decoded['Time'] ?? '').toString().trim();

          final description =
          (decoded['AidDescription'] ?? '').toString().trim();

          if (patient.isEmpty ||
              time.isEmpty ||
              description.isEmpty) {
            return true;
          }
        } catch (_) {
          return true;
        }
      }

      return false;
    }

    if (field.type == 'MultipleHelperHours') {
      if (field.value.isEmpty) {
        return true;
      }

      for (final raw in field.value) {
        final value = raw.toString().trim();

        if (value.isEmpty) {
          return true;
        }

        try {
          final decoded = jsonDecode(value);

          if (decoded is! Map<String, dynamic>) {
            return true;
          }

          final userName = (decoded['UserName'] ?? '').toString().trim();
          final start = (decoded['Start'] ?? '').toString().trim();
          final end = (decoded['End'] ?? '').toString().trim();

          if (userName.isEmpty || start.isEmpty || end.isEmpty) {
            return true;
          }
        } catch (_) {
          return true;
        }
      }

      return false;
    }

    if (field.type == 'InjuryMap') {
      if (field.value.isEmpty) {
        return true;
      }

      for (final raw in field.value) {
        final value = raw.toString().trim();

        if (value.isEmpty) {
          continue;
        }

        try {
          final decoded = jsonDecode(value);

          if (decoded is Map<String, dynamic>) {
            final text =
            (decoded['text'] ?? '').toString().trim();

            final image =
            (decoded['image'] ?? '').toString().trim();

            if (text.isNotEmpty || image.isNotEmpty) {
              return false;
            }
          }
        } catch (_) {}
      }

      return true;
    }

    if (field.type == 'GlasgowComaScale') {
      return !glasgowComaScaleFieldFilled(field);
    }

    if (field.type == 'Ventilation') {
      return !ventilationFieldFilled(field.value, field.options);
    }

    if (field.type == 'VascularAccess') {
      return !vascularAccessFieldFilled(field.value, field.options);
    }

    if (field.type == 'BloodGas') {
      return !bloodGasFieldFilled(field.value, field.options);
    }

    if (field.type == 'Personaldata') {
      return !personalDataFieldFilled(field.value, field.options);
    }

    if (field.type == 'AlarmAutofill' ||
        field.type == 'Measurement' ||
        field.type == 'Address') {
      final expectedTypes = <String>{};

      for (final option in field.options) {
        try {
          final decoded = jsonDecode(option);

          if (decoded is Map<String, dynamic>) {
            final type =
            (decoded['Type'] ?? '').toString();

            if (type.isNotEmpty) {
              expectedTypes.add(type);
            }
          }
        } catch (_) {}
      }

      if (field.type == 'Address') {
        expectedTypes.remove('Country');
      }

      if (expectedTypes.isEmpty) {
        if (field.value.isEmpty) {
          return true;
        }

        final hasAnyValue = field.value.any(
              (value) => value.toString().trim().isNotEmpty,
        );

        return !hasAnyValue;
      }

      final Map<String, String> valuesByType = {};

      for (final raw in field.value) {
        final value = raw.toString().trim();

        if (value.isEmpty) {
          continue;
        }

        try {
          final decoded = jsonDecode(value);

          if (decoded is Map<String, dynamic>) {
            final type =
            (decoded['Type'] ?? '').toString();

            final fieldValue =
            (decoded['Value'] ?? '').toString().trim();

            if (type.isNotEmpty) {
              valuesByType[type] = fieldValue;
            }
          }
        } catch (_) {}
      }

      final allFilled = expectedTypes.every(
            (type) => (valuesByType[type] ?? '').isNotEmpty,
      );

      return !allFilled;
    }

    if (field.type == 'VolumeIn' ||
        field.type == 'VolumeOut') {
      for (final raw in field.value) {
        final value = raw.toString().trim();

        if (value.isEmpty) {
          continue;
        }

        try {
          final decoded = jsonDecode(value);

          if (decoded is Map<String, dynamic>) {
            final entryType = (
                decoded['entryType'] ??
                    decoded['EntryType'] ??
                    decoded['type'] ??
                    decoded['Type'] ??
                    ''
            ).toString().trim();

            if (entryType.isNotEmpty) {
              return false;
            }
          }
        } catch (_) {}
      }

      return true;
    }

    if (field.value.isEmpty) {
      return true;
    }

    final hasValidEntry = field.value.any((rawValue) {
      final value = rawValue.toString().trim();

      if (value.toLowerCase() == 'false') {
        return true;
      }

      try {
        final decoded = jsonDecode(value);

        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('Value')) {
            final innerValue = decoded['Value'];
            final innerString =
                innerValue?.toString().trim() ?? '';

            return innerString.isNotEmpty;
          }

          if (decoded.containsKey('w') &&
              decoded.containsKey('h') &&
              decoded.containsKey('b')) {
            final signatureData = decoded['b'];

            return signatureData != null &&
                signatureData
                    .toString()
                    .trim()
                    .isNotEmpty;
          }
          return false;
        }
      } catch (_) {}

      return value.isNotEmpty;
    });

    return !hasValidEntry;
  }

  List<String> get missingMandatoryFieldIds {
    return elements
        .where(isMandatoryFieldMissing)
        .map((field) => field.id)
        .toList();
  }

  int countMandatoryFields() {
    return elements
        .where(isMandatoryFieldMissing)
        .length;
  }

  bool allMandatoryFieldsFilled() {
    return elements.where((field) => field.isMandatory).every((field) {
      if (field.type == 'StatusTimes') {
        return !statusTimesFieldMissing(field);
      }

      if (field.effectiveDeactivateMandatory) return true;

      if (field.type == 'MultipleCheckbox') {
        final normalizedValues = field.value
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toSet();

        final normalizedOptions = field.options
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toSet();

        return normalizedOptions.every(normalizedValues.contains);
      }

      if (field.type == 'InjuryMap') {
        if (field.value.isEmpty) return false;
        for (final raw in field.value) {
          final s = raw.toString().trim();
          if (s.isEmpty) continue;
          try {
            final decoded = jsonDecode(s);
            if (decoded is Map<String, dynamic>) {
              final text = (decoded['text'] ?? '').toString().trim();
              final image = (decoded['image'] ?? '').toString().trim();
              if (text.isNotEmpty || image.isNotEmpty) return true;
            }
          } catch (_) {}
        }
        return false;
      }

      if (field.type == 'Odometer') {
        final Map<String, String> valuesByType = {};
        for (final raw in field.value) {
          final s = raw.toString().trim();
          if (s.isEmpty) continue;
          try {
            final decoded = jsonDecode(s);
            if (decoded is Map<String, dynamic>) {
              final type = (decoded['Type'] ?? '').toString();
              final val = (decoded['Value'] ?? '').toString().trim();
              if (type.isNotEmpty) valuesByType[type] = val;
            }
          } catch (_) {
          }
        }

        final vehicle = valuesByType['Vehicle'] ?? '';
        final start = valuesByType['Start'] ?? '';
        final end = valuesByType['End'] ?? '';

        final allFilled = vehicle.isNotEmpty && start.isNotEmpty && end.isNotEmpty;
        return allFilled;
      }

      if (field.type == 'VehicleTrip') {
        return vehicleTripFieldFilled(field.value, field.options);
      }

      if (field.type == 'MultipleAidServices') {
        if (field.value.isEmpty) return false;
        for (final raw in field.value) {
          final s = raw.toString().trim();
          if (s.isEmpty) return false;
          try {
            final decoded = jsonDecode(s);
            if (decoded is Map<String, dynamic>) {
              final patient = (decoded['PatientName'] ?? '').toString().trim();
              final time = (decoded['Time'] ?? '').toString().trim();
              final desc = (decoded['AidDescription'] ?? '').toString().trim();
              if (patient.isEmpty || time.isEmpty || desc.isEmpty) return false;
            } else {
              return false;
            }
          } catch (_) {
            return false;
          }
        }
        return true;
      }

      if (field.type == 'MultipleHelperHours') {
        if (field.value.isEmpty) return false;
        for (final raw in field.value) {
          final s = raw.toString().trim();
          if (s.isEmpty) return false;
          try {
            final decoded = jsonDecode(s);
            if (decoded is Map<String, dynamic>) {
              final userName = (decoded['UserName'] ?? '').toString().trim();
              final start = (decoded['Start'] ?? '').toString().trim();
              final end = (decoded['End'] ?? '').toString().trim();
              if (userName.isEmpty || start.isEmpty || end.isEmpty) return false;
            } else {
              return false;
            }
          } catch (_) {
            return false;
          }
        }
        return true;
      }

      if (field.type == 'GlasgowComaScale') {
        return glasgowComaScaleFieldFilled(field);
      }

      if (field.type == 'Ventilation') {
        return ventilationFieldFilled(field.value, field.options);
      }

      if (field.type == 'VascularAccess') {
        return vascularAccessFieldFilled(field.value, field.options);
      }

      if (field.type == 'BloodGas') {
        return bloodGasFieldFilled(field.value, field.options);
      }

      if (field.type == 'Personaldata') {
        return personalDataFieldFilled(field.value, field.options);
      }

      if (field.type == 'AlarmAutofill' || field.type == 'Measurement' || field.type == 'Address') {
        final expectedTypes = <String>{};
        for (final opt in field.options) {
          try {
            final decoded = jsonDecode(opt);
            if (decoded is Map<String, dynamic>) {
              final t = (decoded['Type'] ?? '').toString();
              if (t.isNotEmpty) expectedTypes.add(t);
            }
          } catch (_) {}
        }

        if (field.type == 'Address') {
          expectedTypes.remove('Country');
        }

        if (expectedTypes.isEmpty) {
          if (field.value.isEmpty) return false;
          final hasAny = field.value.any((v) => v.toString().trim().isNotEmpty);
          return hasAny;
        }

        final Map<String, String> valuesByType = {};
        for (final raw in field.value) {
          final s = raw.toString().trim();
          if (s.isEmpty) continue;
          try {
            final decoded = jsonDecode(s);
            if (decoded is Map<String, dynamic>) {
              final type = (decoded['Type'] ?? '').toString();
              final val = (decoded['Value'] ?? '').toString().trim();
              if (type.isNotEmpty) valuesByType[type] = val;
            }
          } catch (_) {}
        }

        final allFilled = expectedTypes.every((t) => (valuesByType[t] ?? '').isNotEmpty);
        return allFilled;
      }

      if (field.type == 'VolumeIn' || field.type == 'VolumeOut') {
        for (final raw in field.value) {
          final s = raw.toString().trim();
          if (s.isEmpty) continue;

          try {
            final decoded = jsonDecode(s);

            if (decoded is Map<String, dynamic>) {
              final entryType = (decoded['entryType'] ??
                  decoded['EntryType'] ??
                  decoded['type'] ??
                  decoded['Type'] ??
                  '')
                  .toString()
                  .trim();

              if (entryType.isNotEmpty) {
                return true;
              }
            }
          } catch (_) {}
        }

        return false;
      }

      if (field.value.isEmpty) return false;

      final hasValidEntry = field.value.any((val) {
        final str = val.toString().trim();
        if (str.toLowerCase() == 'false') return true;
        try {
          final decoded = jsonDecode(str);
          if (decoded is Map<String, dynamic>) {
            if (decoded.containsKey('Value')) {
              final innerValue = decoded['Value'];
              final innerStr = innerValue?.toString().trim() ?? '';
              return innerStr.isNotEmpty && innerStr != 'false';
            }
            if (decoded.containsKey('w') && decoded.containsKey('h') && decoded.containsKey('b')) {
              final b = decoded['b'];
              return b != null && b.toString().trim().isNotEmpty;
            }
            return false;
          }
        } catch (_) {
        }

        return str.isNotEmpty;
      });

      return hasValidEntry;
    });
  }
}

class Field {
  final String id;
  List<String> value;
  bool deactivateMandatory;
  bool mandatoryDeactivatedByRuleset;
  final bool isMandatory;
  bool hiddenByRuleset;
  final String type;
  final List<String> options;

  Field({
    required this.id,
    required this.value,
    required this.deactivateMandatory,
    this.mandatoryDeactivatedByRuleset = false,
    this.isMandatory = false,
    this.hiddenByRuleset = false,
    required this.type,
    required this.options,
  });

  factory Field.fromJson(Map<String, dynamic> json, Map<String, FieldMeta> fieldMetaMap) {
    final id = json['ID'] ?? '';
    final meta = fieldMetaMap[id];

    return Field(
      id: json['ID'] ?? '',
      value: List<String>.from(json['Value'] ?? []),
      deactivateMandatory: json['DeactivateMandatory'] ?? false,
      mandatoryDeactivatedByRuleset: json['MandatoryDeactivatedByRuleset'] ?? false,
      isMandatory: meta?.isMandatory ?? false,
      hiddenByRuleset: json['HiddenByRuleset'] ?? false,
      type: meta?.type ?? '',
      options: meta?.options ?? const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Value': value,
      'DeactivateMandatory': deactivateMandatory,
      'MandatoryDeactivatedByRuleset': mandatoryDeactivatedByRuleset,
      'HiddenByRuleset': hiddenByRuleset,
    };
  }

  // A hidden mandatory field does not block the validation.
  bool get effectiveDeactivateMandatory {
    return deactivateMandatory || mandatoryDeactivatedByRuleset || hiddenByRuleset;
  }
}

class FieldMeta {
  final bool isMandatory;
  final String type;
  final List<String> options;

  FieldMeta({
    required this.isMandatory,
    required this.type,
    required this.options,
  });
}
