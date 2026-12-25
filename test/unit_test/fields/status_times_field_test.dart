import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/components/field_handler/fields/status_times_field.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/category_handler/template_conditions.dart';

void main() {
  group('StatusTimesFieldTemplate', () {
    test('should create instance with required parameters', () {
      final field = StatusTimesFieldTemplate(
        name: 'Statuszeiten',
        id: 'status_times_1',
        mandatory: true,
        ableToDeactivateMandatory: false,
      );

      expect(field.name, 'Statuszeiten');
      expect(field.id, 'status_times_1');
      expect(field.type, 'StatusTimes');
      expect(field.mandatory, true);
      expect(field.options, isEmpty);
    });

    test('should serialize to JSON correctly with options', () {
      final options = [
        json.encode({'Name': 'Alarmzeit', 'Type': 'Alarmzeit'}),
        json.encode({'Name': 'Datum', 'Type': 'Datum'}),
      ];

      final field = StatusTimesFieldTemplate(
        name: 'Statuszeiten',
        id: 'status_times_2',
        mandatory: true,
        ableToDeactivateMandatory: false,
        options: options,
      );

      final jsonMap = field.toJson();

      expect(jsonMap['ID'], 'status_times_2');
      expect(jsonMap['Type'], 'StatusTimes');
      expect(jsonMap['Mandatory'], true);
      expect(jsonMap['Options'], options);
    });
  });

  group('StatusTimesFieldFillable', () {
    test('should serialize to JSON in strict positional order', () {
      final options = [
        json.encode({'Name': 'Datum', 'Type': 'Datum'}),
        json.encode({'Name': 'Alarmzeit', 'Type': 'Alarmzeit'}),
      ];

      final value = [
        json.encode({'Type': 'Datum', 'Value': '2026-02-07'}),
        json.encode({'Type': 'Alarmzeit', 'Value': '09:00'}),
        json.encode({'Type': 'Status3', 'Value': '09:15'}),
        json.encode({'Type': 'Status4', 'Value': '09:30'}),
        json.encode({'Type': 'Status7', 'Value': '10:00'}),
        json.encode({'Type': 'Status8', 'Value': '10:30'}),
        json.encode({'Type': 'Einsatzende', 'Value': '11:00'}),
      ];

      final category = Category(name: 'Einsatz', comment: '', elements: []);

      final field = StatusTimesFieldFillable(
        category: category,
        id: 'status_times_fillable_1',
        name: 'Statuszeiten',
        mandatory: true,
        ableToDeactivateMandatory: false,
        options: options,
        value: value,
      );

      final jsonMap = field.toJson();

      expect(jsonMap['ID'], 'status_times_fillable_1');
      expect(jsonMap['Value'], value);

      final decodedTypes = value.map((v) => json.decode(v)['Type']).toList();
      expect(decodedTypes, [
        'Datum',
        'Alarmzeit',
        'Status3',
        'Status4',
        'Status7',
        'Status8',
        'Einsatzende',
      ]);
    });

    test('time and date values use plain HH:mm / yyyy-MM-dd formats, no ISO datetime', () {
      final value = [
        json.encode({'Type': 'Status3', 'Value': '09:15'}),
        json.encode({'Type': 'Einsatzende', 'Value': '11:00'}),
      ];

      for (final entry in value) {
        final decoded = json.decode(entry);
        final val = decoded['Value'] as String;
        expect(val, matches(RegExp(r'^\d{2}:\d{2}$')));
        expect(val.contains('T'), isFalse);
      }

      final dateValue = json.encode({'Type': 'Datum', 'Value': '2026-02-07'});
      final decodedDate = json.decode(dateValue);
      expect(decodedDate['Value'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
    });
  });

  group('Category mandatory validation for StatusTimes', () {
    Map<String, FieldMeta> buildMeta(List<String> options) {
      return {
        'status_times': FieldMeta(
          isMandatory: true,
          type: 'StatusTimes',
          options: options,
        ),
      };
    }

    test('missing when the five fixed entries are not all filled', () {
      final fieldMetaMap = buildMeta(const []);

      final field = Field.fromJson({
        'ID': 'status_times',
        'Value': [
          json.encode({'Type': 'Status3', 'Value': '09:15'}),
          json.encode({'Type': 'Status4', 'Value': '09:30'}),
          json.encode({'Type': 'Status7', 'Value': ''}),
          json.encode({'Type': 'Status8', 'Value': '10:30'}),
          json.encode({'Type': 'Einsatzende', 'Value': '11:00'}),
        ],
        'DeactivateMandatory': false,
      }, fieldMetaMap);

      final category = Category(
        name: 'Einsatz',
        comment: '',
        elements: [field],
      );

      expect(category.allMandatoryFilled, false);
      expect(category.missingMandatoryFieldIds, contains('status_times'));
    });

    test('filled when all five fixed entries have values and no extras are configured', () {
      final fieldMetaMap = buildMeta(const []);

      final field = Field.fromJson({
        'ID': 'status_times',
        'Value': [
          json.encode({'Type': 'Status3', 'Value': '09:15'}),
          json.encode({'Type': 'Status4', 'Value': '09:30'}),
          json.encode({'Type': 'Status7', 'Value': '10:00'}),
          json.encode({'Type': 'Status8', 'Value': '10:30'}),
          json.encode({'Type': 'Einsatzende', 'Value': '11:00'}),
        ],
        'DeactivateMandatory': false,
      }, fieldMetaMap);

      final category = Category(
        name: 'Einsatz',
        comment: '',
        elements: [field],
      );

      expect(category.allMandatoryFilled, true);
      expect(category.missingMandatoryFieldIds, isEmpty);
    });

    test('missing when an activated extra field (Alarmzeit/Datum) is empty, even if the five fixed entries are filled', () {
      final options = [
        json.encode({'Name': 'Alarmzeit', 'Type': 'Alarmzeit'}),
        json.encode({'Name': 'Datum', 'Type': 'Datum'}),
      ];
      final fieldMetaMap = buildMeta(options);

      final field = Field.fromJson({
        'ID': 'status_times',
        'Value': [
          json.encode({'Type': 'Alarmzeit', 'Value': '09:00'}),
          json.encode({'Type': 'Datum', 'Value': ''}),
          json.encode({'Type': 'Status3', 'Value': '09:15'}),
          json.encode({'Type': 'Status4', 'Value': '09:30'}),
          json.encode({'Type': 'Status7', 'Value': '10:00'}),
          json.encode({'Type': 'Status8', 'Value': '10:30'}),
          json.encode({'Type': 'Einsatzende', 'Value': '11:00'}),
        ],
        'DeactivateMandatory': false,
      }, fieldMetaMap);

      final category = Category(
        name: 'Einsatz',
        comment: '',
        elements: [field],
      );

      expect(category.allMandatoryFilled, false);
    });

    test('filled when both extras and all five fixed entries are filled', () {
      final options = [
        json.encode({'Name': 'Alarmzeit', 'Type': 'Alarmzeit'}),
        json.encode({'Name': 'Datum', 'Type': 'Datum'}),
      ];
      final fieldMetaMap = buildMeta(options);

      final field = Field.fromJson({
        'ID': 'status_times',
        'Value': [
          json.encode({'Type': 'Alarmzeit', 'Value': '09:00'}),
          json.encode({'Type': 'Datum', 'Value': '2026-02-07'}),
          json.encode({'Type': 'Status3', 'Value': '09:15'}),
          json.encode({'Type': 'Status4', 'Value': '09:30'}),
          json.encode({'Type': 'Status7', 'Value': '10:00'}),
          json.encode({'Type': 'Status8', 'Value': '10:30'}),
          json.encode({'Type': 'Einsatzende', 'Value': '11:00'}),
        ],
        'DeactivateMandatory': false,
      }, fieldMetaMap);

      final category = Category(
        name: 'Einsatz',
        comment: '',
        elements: [field],
      );

      expect(category.allMandatoryFilled, true);
    });

    test('stage 1: field not mandatory at all -> nothing required, even when empty', () {
      final fieldMetaMap = {
        'status_times': FieldMeta(isMandatory: false, type: 'StatusTimes', options: const []),
      };

      final field = Field.fromJson({
        'ID': 'status_times',
        'Value': [],
        'DeactivateMandatory': false,
      }, fieldMetaMap);

      final category = Category(
        name: 'Einsatz',
        comment: '',
        elements: [field],
      );

      expect(category.allMandatoryFilled, true);
      expect(category.missingMandatoryFieldIds, isEmpty);
    });

    test('stage 2: mandatory but deactivated -> all five fixed entries may stay empty', () {
      final fieldMetaMap = buildMeta(const []);

      final field = Field.fromJson({
        'ID': 'status_times',
        'Value': [
          json.encode({'Type': 'Status3', 'Value': ''}),
          json.encode({'Type': 'Status4', 'Value': ''}),
          json.encode({'Type': 'Status7', 'Value': ''}),
          json.encode({'Type': 'Status8', 'Value': ''}),
          json.encode({'Type': 'Einsatzende', 'Value': ''}),
        ],
        'DeactivateMandatory': true,
      }, fieldMetaMap);

      final category = Category(
        name: 'Einsatz',
        comment: '',
        elements: [field],
      );

      expect(category.allMandatoryFilled, true);
      expect(category.missingMandatoryFieldIds, isEmpty);
    });

    test('stage 2: mandatory but deactivated -> an activated extra (Alarmzeit) is still required', () {
      final options = [
        json.encode({'Name': 'Alarmzeit', 'Type': 'Alarmzeit'}),
      ];
      final fieldMetaMap = buildMeta(options);

      final field = Field.fromJson({
        'ID': 'status_times',
        'Value': [
          json.encode({'Type': 'Alarmzeit', 'Value': ''}),
          json.encode({'Type': 'Status3', 'Value': ''}),
          json.encode({'Type': 'Status4', 'Value': ''}),
        ],
        'DeactivateMandatory': true,
      }, fieldMetaMap);

      final category = Category(
        name: 'Einsatz',
        comment: '',
        elements: [field],
      );

      expect(category.allMandatoryFilled, false);

      field.value = [
        json.encode({'Type': 'Alarmzeit', 'Value': '09:00'}),
        json.encode({'Type': 'Status3', 'Value': ''}),
        json.encode({'Type': 'Status4', 'Value': ''}),
      ];
      category.updateMandatoryStatus();

      expect(category.allMandatoryFilled, true);
    });

    test('stage 2 deactivated via condition behaves the same as manual deactivation', () {
      final options = [
        json.encode({'Name': 'Datum', 'Type': 'Datum'}),
      ];
      final fieldMetaMap = {
        'status_times': FieldMeta(isMandatory: true, type: 'StatusTimes', options: options),
        'trigger': FieldMeta(isMandatory: false, type: 'Checkbox', options: const []),
      };

      final statusField = Field.fromJson({
        'ID': 'status_times',
        'Value': [
          json.encode({'Type': 'Datum', 'Value': ''}),
          json.encode({'Type': 'Status3', 'Value': ''}),
          json.encode({'Type': 'Status4', 'Value': '09:30'}),
        ],
        'DeactivateMandatory': false,
      }, fieldMetaMap);

      final triggerField = Field.fromJson({
        'ID': 'trigger',
        'Value': ['true'],
        'DeactivateMandatory': false,
      }, fieldMetaMap);

      final conditions = TemplateConditions.fromSchema([
        {
          'Name': 'Einsatz',
          'Elements': [
            {
              'ID': 'status_times',
              'MandatoryOffIf': {
                'Match': 'any',
                'Conditions': [
                  {'FieldId': 'trigger', 'Operator': 'equals', 'Value': 'true'},
                ],
              },
            },
            {'ID': 'trigger'},
          ],
        },
      ]);

      final category = Category(
        name: 'Einsatz',
        comment: '',
        elements: [statusField, triggerField],
      );
      conditions.apply([category]);

      expect(statusField.mandatoryDeactivatedByRuleset, true);

      expect(category.allMandatoryFilled, false);

      statusField.value = [
        json.encode({'Type': 'Datum', 'Value': '2026-02-07'}),
        json.encode({'Type': 'Status3', 'Value': ''}),
        json.encode({'Type': 'Status4', 'Value': '09:30'}),
      ];
      category.updateMandatoryStatus();

      expect(category.allMandatoryFilled, true);
    });
  });

  group('statusTimesDuplicateValueTypes', () {
    test('no duplicates when all times differ', () {
      final duplicates = statusTimesDuplicateValueTypes({
        'Alarmzeit': '09:00',
        'Status3': '09:10',
        'Status4': '09:20',
      });

      expect(duplicates, isEmpty);
    });

    test('two entries with the same time are both marked', () {
      final duplicates = statusTimesDuplicateValueTypes({
        'Status3': '09:10',
        'Status4': '09:10',
        'Status7': '09:40',
      });

      expect(duplicates, {'Status3', 'Status4'});
    });

    test('three or more entries sharing a value are all marked', () {
      final duplicates = statusTimesDuplicateValueTypes({
        'Alarmzeit': '09:00',
        'Status3': '09:00',
        'Status4': '09:00',
        'Status7': '09:40',
      });

      expect(duplicates, {'Alarmzeit', 'Status3', 'Status4'});
    });

    test('empty entries are ignored', () {
      final duplicates = statusTimesDuplicateValueTypes({
        'Status3': '',
        'Status4': '',
      });

      expect(duplicates, isEmpty);
    });

    test('Datum is never compared, even if it happens to match a time string', () {
      final duplicates = statusTimesDuplicateValueTypes({
        'Datum': '09:10',
        'Status3': '09:10',
      });

      expect(duplicates, isEmpty);
    });

    test('empty map has no duplicates', () {
      expect(statusTimesDuplicateValueTypes({}), isEmpty);
    });
  });
}
