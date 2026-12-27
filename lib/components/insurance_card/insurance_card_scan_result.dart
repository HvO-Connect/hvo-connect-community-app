import 'package:app/components/category_handler/personal_data.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

// Data fields of the health card.
enum InsuranceCardField {
  lastname,
  firstname,
  birthday,
  insuranceNumber,
  insuranceIk,
  insuranceName,
  cardNumber,
  expiryDate,
}

// The scan finishes once all of these fields are stable.
const List<InsuranceCardField> kInsuranceCardRequiredFields = [
  InsuranceCardField.lastname,
  InsuranceCardField.firstname,
  InsuranceCardField.birthday,
  InsuranceCardField.insuranceNumber,
  InsuranceCardField.insuranceIk,
  InsuranceCardField.insuranceName,
];

// Personal data type per card field.
const Map<InsuranceCardField, String> kInsuranceCardPersonalTypes = {
  InsuranceCardField.lastname: kPersonalLastname,
  InsuranceCardField.firstname: kPersonalFirstname,
  InsuranceCardField.birthday: kPersonalBirthday,
  InsuranceCardField.insuranceNumber: kPersonalInsuranceNumber,
  InsuranceCardField.insuranceIk: kPersonalInsuranceIk,
  InsuranceCardField.insuranceName: kPersonalInsuranceName,
};

// Values read from the card. The birthday has the format yyyy-MM-dd.
@immutable
class InsuranceCardScanResult {
  final String? lastname;
  final String? firstname;
  final String? birthday;
  // Only available from the chip.
  final String? gender;
  final String? street;
  final String? houseNumber;
  final String? zipCode;
  final String? city;
  final String? insuranceNumber;
  final String? insuranceIk;
  final String? insuranceName;

  const InsuranceCardScanResult({
    this.lastname,
    this.firstname,
    this.birthday,
    this.gender,
    this.street,
    this.houseNumber,
    this.zipCode,
    this.city,
    this.insuranceNumber,
    this.insuranceIk,
    this.insuranceName,
  });

  factory InsuranceCardScanResult.fromFields(Map<InsuranceCardField, String> fields) {
    return InsuranceCardScanResult(
      lastname: fields[InsuranceCardField.lastname],
      firstname: fields[InsuranceCardField.firstname],
      birthday: fields[InsuranceCardField.birthday],
      insuranceNumber: fields[InsuranceCardField.insuranceNumber],
      insuranceIk: fields[InsuranceCardField.insuranceIk],
      insuranceName: fields[InsuranceCardField.insuranceName],
    );
  }

  // Values by personal data type.
  Map<String, String> get personalDataValues => {
    kPersonalLastname: ?lastname,
    kPersonalFirstname: ?firstname,
    kPersonalBirthday: ?birthday,
    kPersonalGender: ?gender,
    kPersonalStreet: ?street,
    kPersonalHouseNumber: ?houseNumber,
    kPersonalZipCode: ?zipCode,
    kPersonalCity: ?city,
    kPersonalInsuranceNumber: ?insuranceNumber,
    kPersonalInsuranceIk: ?insuranceIk,
    kPersonalInsuranceName: ?insuranceName,
  };

  bool get isEmpty => personalDataValues.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is InsuranceCardScanResult &&
      const MapEquality<String, String>().equals(personalDataValues, other.personalDataValues);

  @override
  int get hashCode => const MapEquality<String, String>().hash(personalDataValues);
}

// Changes of a scan result to the personal data field.
@immutable
class InsuranceCardApplyPlan {
  // New values by type.
  final Map<String, String> changes;

  // Types that already have a different value.
  final Set<String> overwrites;

  const InsuranceCardApplyPlan({required this.changes, required this.overwrites});

  // The changes without overwriting existing values.
  Map<String, String> get onlyEmpty => {
    for (final e in changes.entries)
      if (!overwrites.contains(e.key)) e.key: e.value,
  };
}

InsuranceCardApplyPlan insuranceCardApplyPlan(
  InsuranceCardScanResult result,
  List<String> options,
  Map<String, String> current,
) {
  final offered = options.map(personalDataType).toSet();
  final changes = <String, String>{};
  final overwrites = <String>{};
  result.personalDataValues.forEach((type, value) {
    if (!offered.contains(type)) return;
    final existing = (current[type] ?? '').trim();
    if (existing == value) return;
    changes[type] = value;
    if (existing.isNotEmpty) overwrites.add(type);
  });
  return InsuranceCardApplyPlan(changes: changes, overwrites: overwrites);
}
