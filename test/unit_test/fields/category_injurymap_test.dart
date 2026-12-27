import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:app/components/category_handler/category.dart';

void main() {
  group('InjuryMap mandatory validation', () {
    test('empty value => counted as not filled', () {
      final field = Field(
        id: 'f1',
        value: [],
        deactivateMandatory: false,
        isMandatory: true,
        type: 'InjuryMap',
        options: [],
      );

      final category = Category(
        name: 'c',
        comment: '',
        elements: [field],
      );

      category.updateMandatoryStatus();

      expect(category.notFilledButMandatory, 1);
      expect(category.allMandatoryFilled, false);
    });

    test('entry with non-empty text => filled', () {
      final payload = {'id': '1', 'x': 0.5, 'y': 0.5, 'view': 'front', 'text': 'pain', 'image': null};
      final field = Field(
        id: 'f1',
        value: [jsonEncode(payload)],
        deactivateMandatory: false,
        isMandatory: true,
        type: 'InjuryMap',
        options: [],
      );

      final category = Category(
        name: 'c',
        comment: '',
        elements: [field],
      );

      category.updateMandatoryStatus();

      expect(category.notFilledButMandatory, 0);
      expect(category.allMandatoryFilled, true);
    });

    test('entry with image => filled', () {
      final payload = {'id': '1', 'x': 0.5, 'y': 0.5, 'view': 'back', 'text': '', 'image': 'data:image/jpeg;base64,AAA'};
      final field = Field(
        id: 'f1',
        value: [jsonEncode(payload)],
        deactivateMandatory: false,
        isMandatory: true,
        type: 'InjuryMap',
        options: [],
      );

      final category = Category(
        name: 'c',
        comment: '',
        elements: [field],
      );

      category.updateMandatoryStatus();

      expect(category.notFilledButMandatory, 0);
      expect(category.allMandatoryFilled, true);
    });

    test('entry with empty text and no image => not filled', () {
      final payload = {'id': '1', 'x': 0.5, 'y': 0.5, 'view': 'front', 'text': '', 'image': ''};
      final field = Field(
        id: 'f1',
        value: [jsonEncode(payload)],
        deactivateMandatory: false,
        isMandatory: true,
        type: 'InjuryMap',
        options: [],
      );

      final category = Category(
        name: 'c',
        comment: '',
        elements: [field],
      );

      category.updateMandatoryStatus();

      expect(category.notFilledButMandatory, 1);
      expect(category.allMandatoryFilled, false);
    });
  });
}

