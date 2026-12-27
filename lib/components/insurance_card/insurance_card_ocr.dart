// Letters and digits that are often confused by the text recognition.

const Map<String, String> _toDigit = {'O': '0', 'o': '0', 'I': '1', 'l': '1', 'S': '5', 'B': '8'};

const Map<String, String> _toLetter = {'0': 'O', '1': 'I', '5': 'S', '8': 'B'};

// Characters accepted in number fields.
const String kOcrDigitClass = '[0-9OoIlSB]';

// Replaces letters that look like digits.
String ocrToDigits(String input) => input.split('').map((c) => _toDigit[c] ?? c).join();

// Replaces digits that look like letters.
String ocrToLetters(String input) => input.split('').map((c) => _toLetter[c] ?? c).join();

// Writes names printed in capitals with normal spelling.
String ocrNameCase(String input) {
  final trimmed = input.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (trimmed != trimmed.toUpperCase()) return trimmed;
  final lower = trimmed.toLowerCase();
  final buffer = StringBuffer();
  for (var i = 0; i < lower.length; i++) {
    final startsWord = i == 0 || lower[i - 1] == ' ' || lower[i - 1] == '-';
    buffer.write(startsWord ? lower[i].toUpperCase() : lower[i]);
  }
  return buffer.toString();
}
