import 'package:app/components/category_handler/category.dart';
import 'package:app/components/category_handler/template_conditions.dart';
import 'package:app/components/field_handler/fields/text_field.dart';
import 'package:app/components/field_handler/parser/field_parser.dart';
import 'package:app/components/protocol_template_resolver.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _cond(String fieldId, bool value) =>
    {'FieldId': fieldId, 'Operator': 'equals', 'Value': '$value'};

Map<String, dynamic> _vis(String mode, List<Map<String, dynamic>> conditions, {String match = 'any'}) =>
    {'Mode': mode, 'Match': match, 'Conditions': conditions};

Map<String, dynamic> _el(
  String id,
  String type, {
  Map<String, dynamic>? visibility,
  Map<String, dynamic>? mandatoryOffIf,
  bool mandatory = false,
}) =>
    {
      'ID': id,
      'Name': id,
      'Type': type,
      'Mandatory': mandatory,
      'Visibility': ?visibility,
      'MandatoryOffIf': ?mandatoryOffIf,
    };

Map<String, dynamic> _cat(String name, List<Map<String, dynamic>> elements, {Map<String, dynamic>? visibility}) =>
    {'Name': name, 'Elements': elements, 'Visibility': ?visibility};

// Builds the protocol from the template with the given values and evaluates it.
List<Category> _evaluate(List<Map<String, dynamic>> schema, [Map<String, List<String>> values = const {}]) {
  final protocolSchema = [
    for (final category in schema)
      {
        'Name': category['Name'],
        'Elements': [
          for (final element in category['Elements'] as List)
            {'ID': element['ID'], 'Value': values[element['ID']] ?? <String>[]},
        ],
      },
  ];
  return buildProtocolCategories(protocolSchema, schema);
}

Field _field(List<Category> categories, String id) =>
    categories.expand((c) => c.elements).firstWhere((f) => f.id == id);

bool _hidden(List<Category> categories, String id) => _field(categories, id).hiddenByRuleset;

void main() {
  group('Sichtbarkeit', () {
    test('ohne Bedingung: sichtbar, Pflicht bleibt', () {
      final categories = _evaluate([
        _cat('A', [_el('a', 'Text', mandatory: true)]),
      ]);
      expect(_hidden(categories, 'a'), isFalse);
      expect(_field(categories, 'a').mandatoryDeactivatedByRuleset, isFalse);
    });

    test('showIf: ausgeblendet, bis die Checkbox angehakt ist', () {
      final schema = [
        _cat('A', [
          _el('cb', 'Checkbox'),
          _el('a', 'Text', visibility: _vis('showIf', [_cond('cb', true)])),
        ]),
      ];
      expect(_hidden(_evaluate(schema), 'a'), isTrue);
      expect(_hidden(_evaluate(schema, {'cb': ['true']}), 'a'), isFalse);
    });

    test('hideIf: sichtbar, bis die Bedingung erfüllt ist', () {
      final schema = [
        _cat('A', [
          _el('cb', 'Checkbox'),
          _el('a', 'Text', visibility: _vis('hideIf', [_cond('cb', true)])),
        ]),
      ];
      expect(_hidden(_evaluate(schema), 'a'), isFalse);
      expect(_hidden(_evaluate(schema, {'cb': ['true']}), 'a'), isTrue);
    });

    test('Checkbox: leer zählt als "false"', () {
      final schema = [
        _cat('A', [
          _el('cb', 'Checkbox'),
          _el('a', 'Text', visibility: _vis('hideIf', [_cond('cb', false)])),
        ]),
      ];
      expect(_hidden(_evaluate(schema), 'a'), isTrue);
      expect(_hidden(_evaluate(schema, {'cb': ['']}), 'a'), isTrue);
      expect(_hidden(_evaluate(schema, {'cb': ['true']}), 'a'), isFalse);
    });

    test('Ja/Nein: unbeantwortet erfüllt nie, nur ausdrückliches Ja/Nein', () {
      final schema = [
        _cat('A', [
          _el('yn', 'YesNo'),
          _el('showYes', 'Text', visibility: _vis('showIf', [_cond('yn', true)])),
          _el('hideNo', 'Text', visibility: _vis('hideIf', [_cond('yn', false)])),
        ]),
      ];
      final unanswered = _evaluate(schema);
      expect(_hidden(unanswered, 'showYes'), isTrue);
      expect(_hidden(unanswered, 'hideNo'), isFalse, reason: '"= Nein" greift nicht bei unbeantwortet');

      final no = _evaluate(schema, {'yn': ['false']});
      expect(_hidden(no, 'showYes'), isTrue);
      expect(_hidden(no, 'hideNo'), isTrue);

      final yes = _evaluate(schema, {'yn': ['true']});
      expect(_hidden(yes, 'showYes'), isFalse);
      expect(_hidden(yes, 'hideNo'), isFalse);
    });

    test('Match "all" und "any"', () {
      final schema = [
        _cat('A', [
          _el('x', 'Checkbox'),
          _el('y', 'Checkbox'),
          _el('all', 'Text', visibility: _vis('showIf', [_cond('x', true), _cond('y', true)], match: 'all')),
          _el('any', 'Text', visibility: _vis('showIf', [_cond('x', true), _cond('y', true)], match: 'any')),
        ]),
      ];
      final one = _evaluate(schema, {'x': ['true']});
      expect(_hidden(one, 'all'), isTrue);
      expect(_hidden(one, 'any'), isFalse);

      final both = _evaluate(schema, {'x': ['true'], 'y': ['true']});
      expect(_hidden(both, 'all'), isFalse);
      expect(_hidden(both, 'any'), isFalse);
    });

    test('ausgeblendeter Auslöser erfüllt nie, auch in einer Kette', () {
      final schema = [
        _cat('A', [
          _el('a', 'Checkbox'),
          _el('b', 'YesNo', visibility: _vis('showIf', [_cond('a', true)])),
          _el('c', 'Text', visibility: _vis('showIf', [_cond('b', true)])),
          _el('d', 'Text', mandatory: true, mandatoryOffIf: {'Match': 'any', 'Conditions': [_cond('b', true)]}),
        ]),
      ];
      final bHidden = _evaluate(schema, {'b': ['true']});
      expect(_hidden(bHidden, 'b'), isTrue);
      expect(_hidden(bHidden, 'c'), isTrue);
      expect(_field(bHidden, 'd').mandatoryDeactivatedByRuleset, isFalse);

      final bVisible = _evaluate(schema, {'a': ['true'], 'b': ['true']});
      expect(_hidden(bVisible, 'c'), isFalse);
      expect(_field(bVisible, 'd').mandatoryDeactivatedByRuleset, isTrue);
    });

    test('Auslöser aus einer anderen Kategorie, auch wenn er im Template später kommt', () {
      final schema = [
        _cat('A', [
          _el('a', 'Text', visibility: _vis('showIf', [_cond('later', true)])),
        ]),
        _cat('B', [_el('later', 'Checkbox')]),
      ];
      expect(_hidden(_evaluate(schema), 'a'), isTrue);
      expect(_hidden(_evaluate(schema, {'later': ['true']}), 'a'), isFalse);
    });

    test('nur Ja/Nein und Checkbox sind Auslöser', () {
      final schema = [
        _cat('A', [
          _el('text', 'Text'),
          _el('a', 'Text', visibility: _vis('showIf', [_cond('text', true)])),
        ]),
      ];
      expect(_hidden(_evaluate(schema, {'text': ['true']}), 'a'), isTrue);
    });

    test('unbekannter Auslöser erfüllt nie', () {
      final schema = [
        _cat('A', [
          _el('a', 'Text', visibility: _vis('showIf', [_cond('gibt-es-nicht', true)])),
          _el('b', 'Text', visibility: _vis('hideIf', [_cond('gibt-es-nicht', true)])),
        ]),
      ];
      final categories = _evaluate(schema);
      expect(_hidden(categories, 'a'), isTrue);
      expect(_hidden(categories, 'b'), isFalse);
    });

    test('ungültige oder leere Bedingungen zählen als keine Bedingung', () {
      final schema = [
        _cat('A', [
          _el('cb', 'Checkbox'),
          _el('empty', 'Text', visibility: _vis('showIf', [])),
          _el('operator', 'Text', visibility: {
            'Mode': 'showIf',
            'Match': 'any',
            'Conditions': [
              {'FieldId': 'cb', 'Operator': 'isEmpty', 'Value': ''},
            ],
          }),
          _el('mode', 'Text', visibility: {'Mode': 'unbekannt', 'Match': 'any', 'Conditions': [_cond('cb', true)]}),
        ]),
      ];
      final categories = _evaluate(schema);
      expect(_hidden(categories, 'empty'), isFalse);
      expect(_hidden(categories, 'operator'), isFalse);
      expect(_hidden(categories, 'mode'), isFalse);
    });

    test('Zyklus (nur in fehlerhaften Templates): kein Absturz, Standardzustand', () {
      final schema = [
        _cat('A', [
          _el('x', 'Checkbox', visibility: _vis('showIf', [_cond('y', true)])),
          _el('y', 'Checkbox', visibility: _vis('hideIf', [_cond('x', true)])),
          _el('z', 'Text', visibility: _vis('showIf', [_cond('y', false)])),
        ]),
      ];
      final categories = _evaluate(schema, {'x': ['true'], 'y': ['true']});
      expect(_hidden(categories, 'x'), isTrue, reason: 'showIf im Kreis: ausgeblendet');
      expect(_hidden(categories, 'y'), isFalse, reason: 'hideIf im Kreis: sichtbar');
      expect(_hidden(categories, 'z'), isTrue, reason: 'hängt am Kreis, y ist angehakt');
    });

    test('neu berechnen nach Änderung eines Auslösers', () {
      final schema = [
        _cat('A', [
          _el('cb', 'Checkbox'),
          _el('a', 'Text', visibility: _vis('showIf', [_cond('cb', true)])),
        ]),
      ];
      final conditions = TemplateConditions.fromSchema(schema);
      final categories = _evaluate(schema);
      expect(_hidden(categories, 'a'), isTrue);

      _field(categories, 'cb').value = ['true'];
      conditions.apply(categories);
      expect(_hidden(categories, 'a'), isFalse);

      _field(categories, 'cb').value = [];
      conditions.apply(categories);
      expect(_hidden(categories, 'a'), isTrue);
    });
  });

  group('Kategorien', () {
    final schema = [
      _cat('A', [_el('cb', 'Checkbox'), _el('yn', 'YesNo')]),
      _cat('B', [
        _el('b1', 'Text', mandatory: true),
        _el('b2', 'Text', visibility: _vis('showIf', [_cond('yn', true)])),
      ], visibility: _vis('hideIf', [_cond('cb', true)])),
    ];

    test('ausgeblendete Kategorie: alle Felder ausgeblendet, Pflicht zählt nicht', () {
      final categories = _evaluate(schema, {'cb': ['true'], 'yn': ['true']});
      expect(_hidden(categories, 'b1'), isTrue);
      expect(_hidden(categories, 'b2'), isTrue, reason: 'eigene Bedingung erfüllt, Kategorie aber aus');
      expect(categories[1].isVisible, isFalse);
      expect(categories[1].allMandatoryFilled, isTrue);
      expect(categories[1].notFilledButMandatory, 0);
    });

    test('Feld sichtbar nur, wenn eigene Bedingung UND Kategorie es erlauben', () {
      final categories = _evaluate(schema);
      expect(categories[1].isVisible, isTrue);
      expect(_hidden(categories, 'b1'), isFalse);
      expect(_hidden(categories, 'b2'), isTrue);
      expect(categories[1].notFilledButMandatory, 1);
    });

    test('Kategorie ohne sichtbares Feld gilt als ausgeblendet, leere Kategorie nicht', () {
      final categories = _evaluate([
        _cat('A', [_el('cb', 'Checkbox')]),
        _cat('B', [_el('b', 'Text', visibility: _vis('showIf', [_cond('cb', true)]))]),
        _cat('C', []),
      ]);
      expect(categories[1].isVisible, isFalse);
      expect(categories[2].isVisible, isTrue);
    });
  });

  group('Pflicht aufheben', () {
    test('MandatoryOffIf erfüllt: Pflicht aufgehoben, fehlt nicht mehr', () {
      final schema = [
        _cat('A', [
          _el('cb', 'Checkbox'),
          _el('a', 'Text', mandatory: true, mandatoryOffIf: {'Match': 'any', 'Conditions': [_cond('cb', true)]}),
        ]),
      ];
      final notMet = _evaluate(schema);
      expect(_field(notMet, 'a').mandatoryDeactivatedByRuleset, isFalse);
      expect(notMet.first.notFilledButMandatory, 1);

      final met = _evaluate(schema, {'cb': ['true']});
      expect(_field(met, 'a').mandatoryDeactivatedByRuleset, isTrue);
      expect(met.first.notFilledButMandatory, 0);
    });

    test('Ja/Nein unbeantwortet hebt die Pflicht nicht auf', () {
      final schema = [
        _cat('A', [
          _el('yn', 'YesNo'),
          _el('a', 'Text', mandatory: true, mandatoryOffIf: {'Match': 'any', 'Conditions': [_cond('yn', false)]}),
        ]),
      ];
      expect(_field(_evaluate(schema), 'a').mandatoryDeactivatedByRuleset, isFalse);
      expect(_field(_evaluate(schema, {'yn': ['false']}), 'a').mandatoryDeactivatedByRuleset, isTrue);
    });
  });

  group('Format', () {
    test('hasCurrentConditionFormat', () {
      expect(hasCurrentConditionFormat({'templateModel': {'ConditionFormat': 2}}), isTrue);
      expect(hasCurrentConditionFormat({'templateModel': {'ConditionFormat': 3}}), isTrue);
      expect(hasCurrentConditionFormat({'templateModel': {'ConditionFormat': 1}}), isFalse);
      expect(hasCurrentConditionFormat({'templateModel': {}}), isFalse);
      expect(hasCurrentConditionFormat({}), isFalse);
    });

    test('Bedingungen bleiben beim Speichern im Editor erhalten (toTemplateJson)', () {
      final visibility = _vis('hideIf', [_cond('cb', true), _cond('yn', false)], match: 'all');
      final mandatoryOffIf = {'Match': 'any', 'Conditions': [_cond('cb', true)]};

      final field = TextFieldTemplate(name: 'Text', id: 'a')
        ..visibility = VisibilityRule.tryFromJson(visibility)
        ..mandatoryOffIf = ConditionGroup.tryFromJson(mandatoryOffIf);
      final json = field.toTemplateJson();

      expect(json['Visibility'], visibility);
      expect(json['MandatoryOffIf'], mandatoryOffIf);
      expect(json['ID'], 'a');

      final withoutConditions = TextFieldTemplate(name: 'Text', id: 'b').toTemplateJson();
      expect(withoutConditions.containsKey('Visibility'), isFalse);
      expect(withoutConditions.containsKey('MandatoryOffIf'), isFalse);
    });

    testWidgets('FieldParser liest die Bedingungen jedes Feldtyps ein', (tester) async {
      final visibility = _vis('showIf', [_cond('cb', true)]);
      late List<Map<String, dynamic>> saved;
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (context) {
          saved = FieldParser.parseFields([
            _el('t', 'Text', visibility: visibility),
            _el('y', 'YesNo', visibility: visibility, mandatoryOffIf: {'Match': 'all', 'Conditions': [_cond('cb', true)]}),
          ], context).map((field) => field.toTemplateJson()).toList();
          return const SizedBox();
        }),
      ));

      expect(saved[0]['Visibility'], visibility);
      expect(saved[1]['Visibility'], visibility);
      expect(saved[1]['MandatoryOffIf'], {'Match': 'all', 'Conditions': [_cond('cb', true)]});
    });
  });
}
