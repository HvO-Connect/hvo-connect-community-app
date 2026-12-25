import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/field_handler/fields/glasgow_coma_scale_field.dart';

String _entry({String? timestamp = '2026-09-26T14:00:00', String eye = '4', String verbal = '5', String motor = '6'}) {
  return jsonEncode({
    'timestamp': ?timestamp,
    'eye': eye,
    'verbal': verbal,
    'motor': motor,
  });
}

Category _category(List<String> value, {bool deactivateMandatory = false}) {
  return Category(
    name: 'c',
    comment: '',
    elements: [
      Field(
        id: 'f1',
        value: value,
        deactivateMandatory: deactivateMandatory,
        isMandatory: true,
        type: 'GlasgowComaScale',
        options: [],
      ),
    ],
  );
}

void main() {
  group('GlasgowComaScale sum label', () {
    test('matches backend notation', () {
      expect(glasgowComaScaleSumLabel('4', '5', '6'), '15');
      expect(glasgowComaScaleSumLabel('3', 'T', '5'), '8T');
      expect(glasgowComaScaleSumLabel('C', '4', '5'), '9C');
      expect(glasgowComaScaleSumLabel('C', 'T', '5'), '5CT');
    });
  });

  group('GlasgowComaScale entry', () {
    test('serializes all values as strings without sum', () {
      final entry = GlasgowComaScaleEntry(
        timestamp: LocalDateTimeCodec.encodeDateTimeSeconds(DateTime(2026, 9, 26, 14, 30)),
        eye: '3',
        verbal: 'T',
        motor: '5',
      );
      expect(jsonDecode(entry.toJsonString()), {
        'timestamp': '2026-09-26T14:30:00',
        'eye': '3',
        'verbal': 'T',
        'motor': '5',
      });
    });

    test('normalizes lower-case special values', () {
      final entry = GlasgowComaScaleEntry.fromJsonString(_entry(eye: 'c', verbal: 't'));
      expect(entry.eye, 'C');
      expect(entry.verbal, 'T');
      expect(entry.isValid, true);
    });

    test('rejects invalid values', () {
      expect(glasgowComaScaleEntryValid(_entry(eye: '04')), false);
      expect(glasgowComaScaleEntryValid(_entry(eye: '5')), false);
      expect(glasgowComaScaleEntryValid(_entry(eye: 'T')), false);
      expect(glasgowComaScaleEntryValid(_entry(verbal: 'C')), false);
      expect(glasgowComaScaleEntryValid(_entry(motor: 'T')), false);
      expect(glasgowComaScaleEntryValid(_entry(motor: '7')), false);
      expect(glasgowComaScaleEntryValid(_entry(verbal: '')), false);
      expect(glasgowComaScaleEntryValid(_entry(timestamp: null)), false);
      expect(glasgowComaScaleEntryValid(_entry()), true);
    });
  });

  group('GlasgowComaScale mandatory validation', () {
    test('empty value => not filled', () {
      final category = _category([]);
      expect(category.notFilledButMandatory, 1);
      expect(category.allMandatoryFilled, false);
    });

    test('valid entries => filled', () {
      final category = _category([_entry(), _entry(timestamp: '2026-09-26T14:30:00', eye: '3', verbal: 'T', motor: '5')]);
      expect(category.notFilledButMandatory, 0);
      expect(category.allMandatoryFilled, true);
    });

    test('one invalid entry => not filled', () {
      final category = _category([_entry(), _entry(motor: '')]);
      expect(category.notFilledButMandatory, 1);
      expect(category.allMandatoryFilled, false);
    });

    test('deactivated mandatory => empty allowed', () {
      final category = _category([], deactivateMandatory: true);
      expect(category.notFilledButMandatory, 0);
      expect(category.allMandatoryFilled, true);
    });
  });
}
