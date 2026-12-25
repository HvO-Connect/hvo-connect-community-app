import 'package:app/components/regex_selector.dart';
import 'package:app/components/upper_case_text_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TextInputType keyboard(String regex) => RegexSelector.keyboardTypeForRegex(regex);

  group('keyboardTypeForRegex', () {
    test('digits only: number pad, with decimal and sign as the regex allows', () {
      expect(keyboard(r'^[0-9]+$'), const TextInputType.numberWithOptions());
      expect(keyboard(r'^\d+$'), const TextInputType.numberWithOptions());
      expect(keyboard(r'^\d+([.,]\d{1,2})?$'), const TextInputType.numberWithOptions(decimal: true));
      expect(keyboard(r'^-?\d+$'), const TextInputType.numberWithOptions(signed: true));
    });

    test('minimum lengths and value ranges: number pad as well', () {
      expect(keyboard(r'^\d{2,3}$'), const TextInputType.numberWithOptions());
      expect(keyboard(r'^[12]\d{2}$'), const TextInputType.numberWithOptions());
      expect(keyboard(r'^(3\d|4[0-2])[.,]\d$'), const TextInputType.numberWithOptions(decimal: true));
      expect(keyboard(r'^\d{12}$'), const TextInputType.numberWithOptions());
    });

    test('digits or words like LOW/HIGH (blood sugar): full keyboard', () {
      expect(keyboard(r'^(\d{1,3}|LOW|HIGH)$'), TextInputType.text);
      expect(keyboard(r'^(LOW|HIGH|[0-9]{2,3})$'), TextInputType.text);
    });

    test('capital letters only: full keyboard', () {
      expect(keyboard(r'^[A-Z]\d{9}$'), TextInputType.text);
      expect(keyboard(r'^[A-Z0-9]+$'), TextInputType.text);
    });

    test('letters, other formats, no regex or invalid regex: full keyboard', () {
      expect(keyboard(r'^[a-zA-Z]+$'), TextInputType.text);
      expect(keyboard(r'^\w+$'), TextInputType.text);
      expect(keyboard(r'^\d{2}\.\d{2}\.\d{4}$'), TextInputType.text);
      expect(keyboard(''), TextInputType.text);
      expect(keyboard('[0-9'), TextInputType.text);
    });

    test('escapes, group names and excluded classes are no letters', () {
      expect(keyboard(r'^\d{2}°$'), TextInputType.text, reason: 'needs the degree sign, no plain number');
      expect(keyboard(r'^(?<value>\d+)$'), const TextInputType.numberWithOptions());
      expect(keyboard(r'^[^a-zA-Z]+$'), const TextInputType.numberWithOptions(decimal: true, signed: true));
      expect(keyboard(r'^\x35\d*$'), const TextInputType.numberWithOptions());
    });

    test('characters the number pad lacks (slash, colon, plus, <, %, space): full keyboard', () {
      expect(keyboard(r'^(?:(?:[3-9]\d|[12]\d{2}|300)(?:/(?:[1-9]\d|1\d{2}|200))?)$'), TextInputType.text);
      expect(keyboard(r'^\d+(\/\d+)?$'), TextInputType.text);
      expect(keyboard(r'^\d+(:\d+)?$'), TextInputType.text);
      expect(keyboard(r'^\+?\d+$'), TextInputType.text);
      expect(keyboard(r'^[<>]?\d+$'), TextInputType.text);
      expect(keyboard(r'^\d+%?$'), TextInputType.text);
      expect(keyboard(r'^\d+( \d+)?$'), TextInputType.text);
      expect(keyboard(r'^[\d/]+$'), TextInputType.text);
    });

    test('regex syntax is no character to type: number pad stays', () {
      expect(keyboard(r'^(?:0|[1-9]\d?|[12]\d{2}|300)$'), const TextInputType.numberWithOptions());
      expect(keyboard(r'^(?=\d)\d{1,3}$'), const TextInputType.numberWithOptions());
      expect(keyboard(r'^(?<v>\d+)\k<v>?$'), const TextInputType.numberWithOptions());
      expect(keyboard(r'^(?<!/)\d+$'), TextInputType.text, reason: 'lookarounds count: full keyboard when in doubt');
      expect(keyboard(r'^-?\d+([.,]\d+)?$'), const TextInputType.numberWithOptions(decimal: true, signed: true));
    });

    test('backend measurement regexes', () {
      const numberPad = TextInputType.numberWithOptions();
      const decimalPad = TextInputType.numberWithOptions(decimal: true);
      const expected = {
        r'^(?:0|[1-9]\d?|[12]\d{2}|300)$': numberPad,
        r'^(?:(?:2\d|3\d|4[0-4])(?:[.,]\d{1,2})?|45(?:[.,]0{1,2})?)$': decimalPad,
        r'^(?:(?:[3-9]\d|[12]\d{2}|300)(?:/(?:[1-9]\d|1\d{2}|200))?)$': TextInputType.text,
        r'^(?:[3-9]\d|[12]\d{2}|300)$': numberPad,
        r'^(?:[1-9]\d|1\d{2}|200)$': numberPad,
        r'^(?:100|[1-9]?\d)$': numberPad,
        r'^(?:100|[1-9]?\d(?:[.,]\d{1,2})?)$': decimalPad,
        r'^(?:(?:0|[1-9]\d{0,2})(?:[.,]\d{1,2})?|HIGH|LOW)$': TextInputType.text,
        r'^\d{9}$': numberPad,
        r'^(?:[1-9]\d?(?:[.,]\d{1,2})?|[12]\d{2}(?:[.,]\d{1,2})?|300(?:[.,]0{1,2})?):(?:[1-9]\d?(?:[.,]\d{1,2})?|[12]\d{2}(?:[.,]\d{1,2})?|300(?:[.,]0{1,2})?)$':
            TextInputType.text,
        r'^(?:(?:\d|[1-5]\d)(?:[.,]\d)?|60(?:[.,]0)?)$': decimalPad,
      };
      expected.forEach((regex, keyboardType) => expect(keyboard(regex), keyboardType, reason: regex));
    });

    test('a minus inside the value (range like 5-7) gets the minus key', () {
      const signed = TextInputType.numberWithOptions(signed: true);
      expect(keyboard(r'^\d+(-\d+)?$'), signed);
      expect(keyboard(r'^\d+(\-\d+)?$'), signed);
      expect(keyboard(r'^[\d-]+$'), signed);
      expect(keyboard(r'^[-\d]+$'), signed);
      expect(keyboard(r'^\d+([.,]\d)?(-\d+([.,]\d)?)?$'), const TextInputType.numberWithOptions(decimal: true, signed: true));
      expect(keyboard(r'^[0-9]+$'), const TextInputType.numberWithOptions());
      expect(keyboard(r'^[1-9]\d?$'), const TextInputType.numberWithOptions());
    });

    test('integer without leading zeros still gets the minus key', () {
      expect(keyboard(r'^(0|-?[1-9]\d*)$'), const TextInputType.numberWithOptions(signed: true));
    });

    TextInputType legacy(String regex) {
      if (regex.isEmpty) return TextInputType.text;
      try {
        final r = RegExp(regex);
        if (r.hasMatch('5') && !r.hasMatch('a')) {
          return TextInputType.numberWithOptions(
            decimal: r.hasMatch('5.5') || r.hasMatch('5,5'),
            signed: r.hasMatch('-5'),
          );
        }
      } catch (_) {}
      return TextInputType.text;
    }

    test('compared to the former check: number pad kept, decimal and sign never lost', () {
      const regexes = [
        r'^[0-9]+$', r'^\d+$', r'^\d*$', r'^\d{1,3}$', r'^[0-9]{1,2}$', r'^\d+([.,]\d+)?$',
        r'^\d+([.,]\d{1,2})?$', r'^\d{1,3}([.,]\d)?$', r'^-?\d+$', r'^-?\d+([.,]\d+)?$',
        r'^(0|-?[1-9]\d*)$', r'^\d+(\.\d+)?$', r'^\d+(,\d+)?$', r'^([0-9]|[1-9][0-9]|100)$',
        r'^(100|[1-9]?[0-9])$', r'^\d+\s?$', r'^[0-9]+([.,][0-9]{0,2})?$', r'\d', r'^(\d|1[0-5])$',
        r'^(?<value>\d+)$', r'^[^a-zA-Z]+$', r'^\d{2}°$', r'^\x35\d*$',
      ];
      for (final regex in regexes) {
        final before = legacy(regex);
        final after = keyboard(regex);
        if (before.index != TextInputType.number.index) continue;
        expect(after.index, TextInputType.number.index, reason: regex);
        if (before.decimal!) expect(after.decimal, isTrue, reason: '$regex: decimal');
        if (before.signed!) expect(after.signed, isTrue, reason: '$regex: sign');
      }
    });

    test('compared to the former check: changes only where letters are needed or numbers were missed', () {
      for (final regex in [r'^(\d{1,3}|LOW|HIGH)$', r'^[0-9A-F]+$', r'^\d+(/\d+)?$', r'^[+-]?\d+$']) {
        expect(legacy(regex).index, TextInputType.number.index, reason: regex);
        expect(keyboard(regex), TextInputType.text, reason: regex);
      }
      for (final regex in [r'^\d{2,3}$', r'^[12]\d{2}$', r'^(3\d|4[0-2])[.,]\d$']) {
        expect(legacy(regex), TextInputType.text, reason: regex);
        expect(keyboard(regex).index, TextInputType.number.index, reason: regex);
      }
    });

    test('same regex again: same result from the cache', () {
      final first = keyboard(r'^\d{2,3}$');
      final stopwatch = Stopwatch()..start();
      for (var i = 0; i < 1000; i++) {
        keyboard(r'^\d{2,3}$');
      }
      expect(keyboard(r'^\d{2,3}$'), first);
      expect(stopwatch.elapsedMilliseconds, lessThan(50));
    });
  });

  group('UpperCaseTextFormatter', () {
    TextEditingValue format(String text) => const UpperCaseTextFormatter().formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length)),
        );

    test('letters become capitals, digits and signs stay, cursor stays', () {
      expect(format('low').text, 'LOW');
      expect(format('High').text, 'HIGH');
      expect(format('-12,5').text, '-12,5');
      expect(format('low').selection, const TextSelection.collapsed(offset: 3));
    });

    test('ß stays as typed (would change the length)', () {
      expect(format('ß').text, 'ß');
    });
  });
}
