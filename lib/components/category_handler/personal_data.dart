import 'dart:convert';

// Option types of the personal data field.
const String kPersonalFirstname = 'Firstname';
const String kPersonalLastname = 'Lastname';
const String kPersonalBirthday = 'Birthday';
const String kPersonalGender = 'Gender';
const String kPersonalInsuranceName = 'InsuranceName';
const String kPersonalInsuranceIk = 'InsuranceIk';
const String kPersonalInsuranceNumber = 'InsuranceNumber';
const String kPersonalStreet = 'Street';
const String kPersonalHouseNumber = 'HouseNumber';
const String kPersonalZipCode = 'ZipCode';
const String kPersonalCity = 'City';
const String kPersonalSelfPayer = 'SelfPayer';

const List<String> kPersonalBaseTypes = [kPersonalFirstname, kPersonalLastname, kPersonalBirthday, kPersonalGender];
// Not printed on the card, filled in manually or read from the chip.
const List<String> kPersonalAddressTypes = [kPersonalStreet, kPersonalHouseNumber, kPersonalZipCode, kPersonalCity];
const List<String> kPersonalInsuranceTypes = [kPersonalInsuranceName, kPersonalInsuranceIk, kPersonalInsuranceNumber];
const List<String> kPersonalInsuranceSwitchTypes = [...kPersonalInsuranceTypes, kPersonalSelfPayer];

// Required for a mandatory field if the template offers them.
const List<String> kPersonalMandatoryTypes = [kPersonalFirstname, kPersonalLastname, kPersonalInsuranceName];

// Values of these types must match the regex of the same name.
const Set<String> kPersonalRegexTypes = {kPersonalGender, kPersonalInsuranceIk, kPersonalInsuranceNumber};

const String kGenderMale = 'M';
const String kGenderFemale = 'W';

const String kSelfPayerTrue = 'true';
const String kSelfPayerFalse = 'false';

Map<String, dynamic> _decode(String raw) {
  if (raw.trim().isEmpty) return {};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
  } catch (_) {}
  return {};
}

String personalDataType(String raw) => (_decode(raw)['Type'] ?? '').toString();

String _option(String type, String name) => jsonEncode({'Name': name, 'Type': type});

// The insurance switch is on when the template contains the insurance name.
bool personalDataHasInsurance(List<String> options) =>
    options.any((o) => personalDataType(o) == kPersonalInsuranceName);

// Adds the gender option to older templates that do not have it.
List<String> personalDataWithGender(List<String> options, {String name = ''}) {
  if (options.any((o) => personalDataType(o) == kPersonalGender)) return List.of(options);
  final result = List.of(options);
  final insuranceIndex = result.indexWhere((o) => kPersonalInsuranceTypes.contains(personalDataType(o)));
  result.insert(insuranceIndex == -1 ? result.length : insuranceIndex, _option(kPersonalGender, name));
  return result;
}

// Adds or removes all insurance options together.
List<String> personalDataSetInsurance(List<String> options, bool enabled, {Map<String, String> names = const {}}) {
  final result = options.where((o) => !kPersonalInsuranceSwitchTypes.contains(personalDataType(o))).toList();
  if (enabled) {
    result.addAll(kPersonalInsuranceSwitchTypes.map((type) => _option(type, names[type] ?? '')));
  }
  return result;
}

// The address switch is on when the template contains the street.
bool personalDataHasAddress(List<String> options) => options.any((o) => personalDataType(o) == kPersonalStreet);

// Adds or removes the four address options together.
List<String> personalDataSetAddress(List<String> options, bool enabled, {Map<String, String> names = const {}}) {
  final result = options.where((o) => !kPersonalAddressTypes.contains(personalDataType(o))).toList();
  if (enabled) {
    final insuranceIndex = result.indexWhere((o) => kPersonalInsuranceTypes.contains(personalDataType(o)));
    result.insertAll(
      insuranceIndex == -1 ? result.length : insuranceIndex,
      kPersonalAddressTypes.map((type) => _option(type, names[type] ?? '')),
    );
  }
  return result;
}

// Renames one option; the type stays fixed.
List<String> personalDataRenameOption(List<String> options, int index, String name) {
  final result = List.of(options);
  final decoded = _decode(result[index]);
  decoded['Name'] = name;
  result[index] = jsonEncode(decoded);
  return result;
}

// One value per option in template order. The name comes from the option.
List<String> personalDataValuesFromOptions(List<String> options, List<String> values) {
  final existingByType = <String, String>{};
  for (final raw in values) {
    final decoded = _decode(raw);
    final type = (decoded['Type'] ?? '').toString();
    if (type.isNotEmpty) existingByType[type] = (decoded['Value'] ?? '').toString();
  }

  return options.map((raw) {
    final option = _decode(raw);
    final type = (option['Type'] ?? '').toString();
    return jsonEncode({
      'Name': (option['Name'] ?? '').toString(),
      'Type': type,
      'Value': type == kPersonalSelfPayer
          ? (existingByType[type] == kSelfPayerTrue ? kSelfPayerTrue : kSelfPayerFalse)
          : existingByType[type] ?? '',
    });
  }).toList();
}

Map<String, String> personalDataValuesByType(List<String> values) {
  final result = <String, String>{};
  for (final raw in values) {
    final decoded = _decode(raw.toString());
    final type = (decoded['Type'] ?? '').toString();
    final value = (decoded['Value'] ?? '').toString().trim();
    if (type.isNotEmpty) result[type] = value;
  }
  return result;
}

// A mandatory field needs first name, last name and insurance name if offered.
// Self-payers do not need an insurance name.
bool personalDataFieldFilled(List<String> values, List<String> options) {
  final optionTypes = options.map(personalDataType).toSet();
  final required = kPersonalMandatoryTypes.where(optionTypes.contains).toList();
  final valuesByType = personalDataValuesByType(values);

  if (required.isEmpty) {
    return valuesByType.values.any((v) => v.isNotEmpty);
  }
  final selfPayer = valuesByType[kPersonalSelfPayer] == kSelfPayerTrue;
  return required
      .where((type) => !(selfPayer && type == kPersonalInsuranceName))
      .every((type) => (valuesByType[type] ?? '').isNotEmpty);
}

// Empty values and types without a regex are not checked.
bool personalDataValueValid(String type, String value, Map<String, String> regexes) {
  if (value.isEmpty || !kPersonalRegexTypes.contains(type)) return true;
  final regex = regexes[type] ?? '';
  if (regex.isEmpty) return true;
  return RegExp(regex).hasMatch(value);
}

// Keeps the digits only.
String normalizeInsuranceIk(String input) => input.replaceAll(RegExp(r'\D'), '');

// Upper case without spaces.
String normalizeInsuranceNumber(String input) => input.replaceAll(RegExp(r'\s'), '').toUpperCase();
