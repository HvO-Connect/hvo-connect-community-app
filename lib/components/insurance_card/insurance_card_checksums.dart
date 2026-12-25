// Sum of the digits of a number.

int _crossSum(int value) => value ~/ 10 + value % 10;

// Checks the insurance number: one letter, 8 digits and a check digit.
// The letter becomes a two-digit number, the digits are weighted 1, 2, 1, 2.
bool isValidInsuranceNumberChecksum(String value) {
  if (!RegExp(r'^[A-Z]\d{9}$').hasMatch(value)) return false;
  final letter = value.codeUnitAt(0) - 'A'.codeUnitAt(0) + 1;
  final digits = [letter ~/ 10, letter % 10, for (var i = 1; i < 9; i++) int.parse(value[i])];
  var sum = 0;
  for (var i = 0; i < digits.length; i++) {
    sum += _crossSum(digits[i] * (i.isEven ? 1 : 2));
  }
  return sum % 10 == int.parse(value[9]);
}

// Checks the institution code: 9 digits, the last one is the check digit.
// The first two digits are not included.
bool isValidInstitutionCodeChecksum(String value) {
  if (!RegExp(r'^\d{9}$').hasMatch(value)) return false;
  var sum = 0;
  for (var i = 2; i < 8; i++) {
    sum += _crossSum(int.parse(value[i]) * (i.isEven ? 2 : 1));
  }
  return sum % 10 == int.parse(value[8]);
}
