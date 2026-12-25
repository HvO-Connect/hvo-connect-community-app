import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
class RegexSelector {
  static Map<String, String> getPredefinedRegexes(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    String onlyLetters = localizations.regexOnlyLetters;
    String onlyNumbers = localizations.regexOnlyNumbers;
    String onlyLettersAndNumbers = localizations.regexLettersAndNumbers;
    return {
      onlyLetters: r'^[a-zA-Z]+$',
      onlyNumbers: r'^[0-9]+$',
      onlyLettersAndNumbers: r'^[a-zA-Z0-9]+$',
    };
  }

  // Each regex is checked only once.
  static final Map<String, TextInputType> _keyboardCache = {};

  // Sample values used to find the matching keyboard.
  static final List<String> _wholeProbes = [
    for (var n = 0; n <= 20; n++) '$n',
    for (var n = 25; n < 100; n += 5) '$n',
    for (var n = 100; n < 1000; n += 50) '$n',
    for (var length = 4; length <= 20; length++) '1${'0' * (length - 1)}',
  ];

  // Decimals with one or two digits, with dot or comma.
  static final List<String> _decimalProbes = [
    for (final whole in const [0, 1, 2, 5, 8, 10, 15, 20, 25, 30, 35, 40, 45, 50, 60, 70, 80, 90, 100, 200, 500])
      for (final fraction in const ['.5', ',5', '.55', ',55']) '$whole$fraction',
  ];

  static TextInputType keyboardTypeForRegex(String regex) {
    if (regex.isEmpty) return TextInputType.text;
    if (kIsWeb) return TextInputType.text;
    return _keyboardCache.putIfAbsent(regex, () => _keyboardFor(regex));
  }

  static TextInputType _keyboardFor(String regex) {
    try {
      final regExp = RegExp(regex);
      if (_allowsLetters(regExp, regex)) return TextInputType.text;
      final literals = _literalCharacters(regex);
      if (literals.other) return TextInputType.text;
      final whole = _wholeProbes.where(regExp.hasMatch).firstOrNull;
      final decimal = _decimalProbes.where(regExp.hasMatch).firstOrNull;
      if (whole != null || decimal != null) {
        final allowsSign =
            literals.minus || [whole, decimal, '5', '5.5', '5,5'].any((p) => p != null && regExp.hasMatch('-$p'));
        return TextInputType.numberWithOptions(decimal: decimal != null, signed: allowsSign);
      }
    } catch (_) {
      // Invalid regex, use the default keyboard.
    }
    return TextInputType.text;
  }

  // Whether the regex accepts letters.
  // If in doubt, the full keyboard is used.
  static bool _allowsLetters(RegExp regExp, String regex) {
    if (regExp.hasMatch('a') || regExp.hasMatch('A')) return true;
    final pattern = regex
        .replaceAll(RegExp(r'\(\?<[A-Za-z][A-Za-z0-9]*>|\\k<[A-Za-z0-9]+>'), '')
        .replaceAll(RegExp(r'\\u[0-9A-Fa-f]{4}|\\x[0-9A-Fa-f]{2}|\\.'), '')
        .replaceAll(RegExp(r'\[\^[^\]]*\]'), '');
    return RegExp('[A-Za-z]').hasMatch(pattern);
  }

  static ({bool other, bool minus}) _literalCharacters(String regex) {
    bool isOther(String char) => !'.,-'.contains(char) && !_isAlphanumeric(char);
    var minus = false;
    var inClass = false;
    var negatedClass = false;
    var classStart = 0;
    for (var i = 0; i < regex.length; i++) {
      final char = regex[i];
      final next = i + 1 < regex.length ? regex[i + 1] : '';
      if (char == r'\') {
        i++;
        if (next == 'k' && regex.startsWith('<', i + 1)) {
          final end = regex.indexOf('>', i);
          if (end != -1) i = end;
        }
        if (negatedClass) continue;
        if (next == '-') minus = true;
        if (next.isNotEmpty && isOther(next)) return (other: true, minus: minus);
        continue;
      }
      if (inClass) {
        if (char == ']') {
          inClass = false;
          negatedClass = false;
        } else if (negatedClass) {
          continue;
        } else if (char == '-') {
          if (i == classStart || next == ']') minus = true;
        } else if (isOther(char)) {
          return (other: true, minus: minus);
        }
        continue;
      }
      switch (char) {
        case '[':
          inClass = true;
          negatedClass = next == '^';
          if (negatedClass) i++;
          classStart = i + 1;
        case '(':
          if (next != '?') continue;
          if (regex.startsWith('<=', i + 2) || regex.startsWith('<!', i + 2)) {
            i += 3;
          } else if (regex.startsWith('<', i + 2)) {
            final end = regex.indexOf('>', i);
            if (end != -1) i = end;
          } else {
            i += 2;
          }
        case '{':
          final end = regex.indexOf('}', i);
          if (end != -1) i = end;
        case '^' || r'$' || '.' || '*' || '+' || '?' || ')' || '|':
          continue;
        case '-':
          minus = true;
        default:
          if (isOther(char)) return (other: true, minus: minus);
      }
    }
    return (other: false, minus: minus);
  }

  static bool _isAlphanumeric(String char) {
    final code = char.codeUnitAt(0);
    return (code >= 0x30 && code <= 0x39) || (code >= 0x41 && code <= 0x5A) || (code >= 0x61 && code <= 0x7A);
  }

  static Widget regexDropdown({
    required BuildContext context,
    required String selectedLabel,
    required TextEditingController customRegexController,
    required Function(String) onRegexSelected,
    required Function(String) onLabelChange,
    required Function() updateFields,
  }) {
    final predefinedRegexes = getPredefinedRegexes(context);
    final customOptionLabel = AppLocalizations.of(context)!.regexCustomLabel;

    return Column(
      children: [
        DropdownButtonFormField<String>(
          initialValue: selectedLabel,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context)!.protocolTemplateFieldRegexLable,
            border: const OutlineInputBorder(),
          ),
          items: [
            ...predefinedRegexes.keys.map(
                  (key) => DropdownMenuItem(
                value: key,
                child: Text(key),
              ),
            ),
            DropdownMenuItem(
              value: customOptionLabel,
              child: Text(customOptionLabel),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              if (value == customOptionLabel) {
                onRegexSelected(customRegexController.text);
              } else {
                final regex = predefinedRegexes[value]!;
                customRegexController.text = regex;
                onRegexSelected(regex);
              }
              onLabelChange(value);
              updateFields();
            }
          },
        ),
        if (selectedLabel == customOptionLabel)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: TextField(
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.regexCustomLabel,
                border: const OutlineInputBorder(),
              ),
              controller: customRegexController,
              onChanged: (value) {
                onRegexSelected(value);
                updateFields();
              },
            ),
          ),
      ],
    );
  }
}
