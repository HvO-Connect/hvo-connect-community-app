import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/category_handler/ventilation.dart';
import 'package:app/components/field_handler/fields/handler/ventilation_device_presets.dart';
import 'package:app/components/field_handler/fields/ventilation_field.dart';

final List<String> _options = [
  '{"Type":"Mode","Name":"PCV+","Parameters":["af","ie","fio2","peep","deltaPinsp","pmax"]}',
  '{"Type":"Mode","Name":"APRV","Parameters":["pinsp","peep","ti","te","fio2"]}',
  '{"Type":"Mode","Name":"HFO","Parameters":["fhf","amplitude","map","ie","vt","fio2"]}',
];

final List<VentilationMode> _modes = parseVentilationModes(_options);

String _entry(Map<String, dynamic> values, {String? timestamp = '2026-09-26T14:15:00', String? mode = 'PCV+'}) {
  return jsonEncode({
    'timestamp': ?timestamp,
    'mode': ?mode,
    ...values,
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
        type: 'Ventilation',
        options: _options,
      ),
    ],
  );
}

void main() {
  test('catalog covers all 15 backend keys', () {
    expect(kVentilationParameters.map((p) => p.key).toList(), [
      'af', 'vt', 'ti', 'te', 'ie', 'fio2', 'peep', 'pinsp', 'deltaPinsp',
      'deltaPsupp', 'pmax', 'flow', 'fhf', 'amplitude', 'map',
    ]);
    expect(kVentilationParameters.every((p) => p.regexName.startsWith('Vent')), true);
  });

  test('every catalog parameter is in exactly one template group', () {
    final grouped = kVentilationParameterGroups.values.expand((keys) => keys).toList();
    expect(grouped.length, grouped.toSet().length);
    expect(grouped.toSet(), kVentilationParameters.map((p) => p.key).toSet());
  });

  group('Ventilation rules from the regex list', () {
    test('uses stored regex and unit', () {
      final rules = resolveVentilationRules({
        'VentFiO2': {'name': 'VentFiO2', 'regex': r'^(?:2[1-9]|[3-9]\d|100)$', 'unit': '%'},
      });
      expect(rules['fio2']!.unit, '%');
      expect(rules['fio2']!.matches('40'), true);
      expect(rules['fio2']!.matches('20'), false);
    });

    test('keeps empty unit for I:E', () {
      final rules = resolveVentilationRules({
        'VentIE': {'name': 'VentIE', 'regex': r'^\d+:\d+$', 'unit': ''},
      });
      expect(rules['ie']!.unit, '');
    });

    test('ignores unrelated regex entries', () {
      final rules = resolveVentilationRules({
        'AF': {'name': 'AF', 'regex': r'^x$'},
        'SomethingNew': {'name': 'SomethingNew', 'regex': r'^y$', 'unit': 'z'},
      });
      expect(rules, isEmpty);
    });

    test('Vent names do not collide with vital-sign lookups', () {
      const vitalLookups = {
        'heartrate', 'puls', 'spo2', 'temperature', 'temperatur', 'nibp',
        'ibp', 'spco', 'etco2', 'bz', 'af', 'sys', 'dia',
      };
      final ventNames = kVentilationParameters.map((p) => p.regexName.toLowerCase()).toSet();
      expect(ventNames.intersection(vitalLookups), isEmpty);
    });
  });

  group('Ventilation template', () {
    test('spec example is valid', () {
      expect(_modes.map((m) => m.name).toList(), ['PCV+', 'APRV', 'HFO']);
      expect(ventilationTemplateValid(_modes), true);
    });

    test('serializes a mode as backend option string', () {
      const mode = VentilationMode(name: 'SIMV', parameters: ['af', 'vt']);
      expect(jsonDecode(mode.toOption()), {
        'Type': 'Mode',
        'Name': 'SIMV',
        'Parameters': ['af', 'vt'],
      });
      expect(VentilationMode.fromOption(mode.toOption())!.parameters, ['af', 'vt']);
    });

    test('ignores options with another type', () {
      expect(VentilationMode.fromOption('{"Type":"Other","Name":"X","Parameters":["af"]}'), isNull);
    });

    Set<VentilationModeIssue> issuesOf(VentilationMode mode, [List<VentilationMode> others = const []]) {
      return ventilationModeIssues(mode, [mode, ...others]);
    }

    test('rejects what the backend rejects', () {
      expect(ventilationTemplateValid(const []), false);
      expect(issuesOf(const VentilationMode(name: ' ', parameters: ['af'])), {VentilationModeIssue.emptyName});
      expect(issuesOf(const VentilationMode(name: 'BIPAP', parameters: ['af']), const [VentilationMode(name: ' bipap ', parameters: ['af'])]),
          {VentilationModeIssue.duplicateName});
      expect(issuesOf(const VentilationMode(name: 'A', parameters: [])), {VentilationModeIssue.noParameters});
      expect(issuesOf(const VentilationMode(name: 'A', parameters: ['af', 'rate'])), {VentilationModeIssue.unknownParameter});
      expect(issuesOf(const VentilationMode(name: 'A', parameters: ['af', 'af'])), {VentilationModeIssue.duplicateParameter});
      expect(issuesOf(const VentilationMode(name: 'A', parameters: ['pinsp', 'deltaPinsp'])), {VentilationModeIssue.pinspConflict});
    });

    test('device presets are valid templates in catalog order', () {
      for (final preset in kVentilationDevicePresets) {
        expect(ventilationTemplateValid(preset.modes), true, reason: preset.name);
        for (final mode in preset.modes) {
          expect(mode.parameters, sortVentilationParameters(mode.parameters), reason: '${preset.name} ${mode.name}');
        }
      }
    });
  });

  group('Ventilation entry', () {
    test('spec example entries are valid', () {
      expect(ventilationEntryValid(_entry({'af': '14', 'ie': '1:2', 'fio2': '40', 'peep': '8', 'deltaPinsp': '12', 'pmax': '35'}), _modes), true);
      expect(ventilationEntryValid(_entry({'fhf': '10', 'amplitude': '25', 'map': '12', 'ie': '1:1', 'vt': '2,5', 'fio2': '60'}, mode: 'HFO'), _modes), true);
    });

    test('mode only is valid and mode is case-insensitive', () {
      expect(ventilationEntryValid(_entry({}), _modes), true);
      expect(ventilationEntryValid(_entry({'af': '14'}, mode: ' pcv+ '), _modes), true);
    });

    test('empty and null parameters count as not set', () {
      expect(ventilationEntryValid(_entry({'af': '', 'peep': null}), _modes), true);
    });

    test('rejects what the backend rejects', () {
      expect(ventilationEntryValid(_entry({}, timestamp: null), _modes), false);
      expect(ventilationEntryValid(_entry({}, timestamp: 'gestern'), _modes), false);
      expect(ventilationEntryValid(_entry({}, mode: null), _modes), false);
      expect(ventilationEntryValid(_entry({}, mode: 'SIMV'), _modes), false);
      expect(ventilationEntryValid(_entry({'vt': '450'}), _modes), false);
      expect(ventilationEntryValid(_entry({'foo': '1'}), _modes), false);
      expect(ventilationEntryValid(_entry({'af': 14}), _modes), false);
      expect(ventilationEntryValid('not json', _modes), false);
    });

    test('serializes values as strings and omits unset parameters', () {
      final entry = VentilationEntry(
        timestamp: LocalDateTimeCodec.encodeDateTimeSeconds(DateTime(2026, 9, 26, 14, 15)),
        mode: 'PCV+',
        values: {'peep': '8', 'af': '14', 'pmax': ''},
      );
      expect(jsonDecode(entry.toJsonString()), {
        'timestamp': '2026-09-26T14:15:00',
        'mode': 'PCV+',
        'af': '14',
        'peep': '8',
      });
      expect(entry.isValidFor(_modes), true);
    });

    test('reads numbers from stored entries as strings', () {
      final entry = VentilationEntry.fromJsonString(_entry({'af': 14, 'peep': null}));
      expect(entry.values, {'af': '14'});
    });

    test('summary line', () {
      final entry = VentilationEntry.fromJsonString(_entry({'fio2': '40', 'peep': '8', 'af': '14'}));
      expect(ventilationEntrySummary(entry), '26.09.2026 14:15 – PCV+ · AF 14 · FiO2 40 % · PEEP 8');
    });
  });

  group('Ventilation mandatory validation', () {
    test('empty value => not filled', () {
      final category = _category([]);
      expect(category.notFilledButMandatory, 1);
      expect(category.allMandatoryFilled, false);
    });

    test('valid entries => filled', () {
      final category = _category([_entry({'af': '14'}), _entry({'fhf': '10'}, mode: 'HFO', timestamp: '2026-09-26T14:45:00')]);
      expect(category.notFilledButMandatory, 0);
      expect(category.allMandatoryFilled, true);
    });

    test('one invalid entry => not filled', () {
      final category = _category([_entry({'af': '14'}), _entry({}, mode: 'SIMV')]);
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
