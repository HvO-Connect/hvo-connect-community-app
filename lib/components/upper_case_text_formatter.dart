import 'package:flutter/services.dart';

// Turns typed letters into capitals.
class UpperCaseTextFormatter extends TextInputFormatter {
  const UpperCaseTextFormatter();

  // The input stays unchanged if its length would change.
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final upper = newValue.text.toUpperCase();
    if (upper.length != newValue.text.length) return newValue;
    return newValue.copyWith(text: upper);
  }
}
