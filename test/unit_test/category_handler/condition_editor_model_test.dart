import 'package:app/components/category_handler/condition_editor_model.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _cond(String fieldId) => {'FieldId': fieldId, 'Operator': 'equals', 'Value': 'true'};

Map<String, dynamic> _showIf(List<String> triggers) =>
    {'Mode': 'showIf', 'Match': 'any', 'Conditions': [for (final t in triggers) _cond(t)]};

List<Map<String, dynamic>> _schema() => [
      {
        'Name': 'A',
        'Elements': [
          {'ID': 'a1', 'Name': 'A1', 'Type': 'Checkbox'},
          {'ID': 'a2', 'Name': 'A2', 'Type': 'YesNo', 'Visibility': _showIf(['b1'])},
          {'ID': 'aText', 'Name': 'Text', 'Type': 'Text'},
        ],
      },
      {
        'Name': 'B',
        'Visibility': _showIf(['a1']),
        'Elements': [
          {'ID': 'b1', 'Name': 'B1', 'Type': 'Checkbox'},
          {'ID': 'b2', 'Name': 'B2', 'Type': 'Text', 'MandatoryOffIf': {'Match': 'any', 'Conditions': [_cond('a2')]}},
        ],
      },
    ];

TemplateConditionIndex _index() => TemplateConditionIndex(_schema().map(EditorCategory.fromJson).toList());

List<String> _ids(List<TriggerOptionGroup> groups) => [for (final g in groups) ...g.triggers.map((t) => t.id)];

void main() {
  test('nur Ja/Nein und Checkbox, nie das Feld selbst', () {
    final options = _index().triggerOptions(const ConditionTarget.field('b2'), forVisibility: false);
    expect(_ids(options), ['a1', 'a2', 'b1']);
    expect(_ids(_index().triggerOptions(const ConditionTarget.field('a1'), forVisibility: false)), isNot(contains('a1')));
  });

  test('Kategorie-Bedingung: keine Felder der eigenen Kategorie', () {
    final options = _index().triggerOptions(const ConditionTarget.category(1), forVisibility: true);
    expect(options.map((g) => g.categoryName), ['A']);
  });

  test('Sichtbarkeit: keine Auslöser, die einen Kreis erzeugen', () {
    expect(_ids(_index().triggerOptions(const ConditionTarget.field('a1'), forVisibility: true)), isNot(contains('b1')));
    expect(_ids(_index().triggerOptions(const ConditionTarget.field('a1'), forVisibility: true)), isNot(contains('a2')));
    expect(_ids(_index().triggerOptions(const ConditionTarget.field('a1'), forVisibility: false)), containsAll(['a2', 'b1']));
  });

  test('usagesOf zählt Feld-, Pflicht- und Kategorie-Bedingungen', () {
    expect(_index().usagesOf({'a1'}), 1);
    expect(_index().usagesOf({'a2'}), 1);
    expect(_index().usagesOf({'a1', 'b1', 'a2'}), 3);
    expect(_index().usagesOf({'aText'}), 0);
  });

  test('openConversionWarnings: nur gültige, auf vorhandenen Feldern, jeder einmal', () {
    final warnings = openConversionWarnings([
      {'TargetId': 'a1', 'Code': 'cycleRemoved'},
      {'TargetId': 'a1', 'Code': 'cycleRemoved'},
      {'TargetId': 'a1', 'Code': 'mixedShowHide'},
      {'TargetId': 'b2', 'Code': 'neuerCode'},
      {'TargetId': 'gelöscht', 'Code': 'cycleRemoved'},
      {'Code': 'ohneZiel'},
      'kaputt',
    ], _schema());
    expect(warnings, const [
      ConversionWarning('a1', 'cycleRemoved'),
      ConversionWarning('a1', 'mixedShowHide'),
      ConversionWarning('b2', 'neuerCode'),
    ]);
    expect(openConversionWarnings(null, _schema()), isEmpty);
    expect(
      openConversionWarningsJson([
        {'TargetId': 'a1', 'Code': 'cycleRemoved'},
      ], _schema()),
      [
        {'TargetId': 'a1', 'Code': 'cycleRemoved'},
      ],
    );
  });

  test('removeConditionsOnFields entfernt Bedingungen und leere Regeln', () {
    final schema = _schema();
    expect(removeConditionsOnFields(schema, {'a1', 'a2'}), 2);
    expect(schema[1].containsKey('Visibility'), isFalse);
    expect((schema[1]['Elements'] as List)[1].containsKey('MandatoryOffIf'), isFalse);
    expect((schema[0]['Elements'] as List)[1]['Visibility'], _showIf(['b1']));
  });
}
