import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/components/blood_gas_catalog_loader.dart';
import 'package:app/components/category_handler/blood_gas.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/field_catalog_loader.dart';
import 'package:app/components/field_handler/fields/blood_gas_field.dart';
import 'package:app/components/field_handler/fields/handler/blood_gas_labels.dart';
import 'package:app/components/vascular_access_catalog_loader.dart';
import 'package:app/l10n/gen/app_localizations.dart';

// Same rules as in the backend.
const _decimals = r'(?:[.,]\d{1,2})?';
String _upTo(String belowMax, String max) => '(?:$belowMax)$_decimals|$max(?:[.,]0{1,2})?';
String _measured(String range) => '^[<>]?(?:$range)\$';
String _signed(String range) => '^[<>]?[+-]?(?:$range)\$';
String _typed(String range) => '^(?:$range)\$';

final _r30 = _upTo(r'\d|[12]\d', '30');
final _r35 = _upTo(r'\d|[12]\d|3[0-4]', '35');
final _r40 = _upTo(r'\d|[1-3]\d', '40');
final _r50 = _upTo(r'\d|[1-4]\d', '50');
final _r100 = _upTo(r'\d|[1-9]\d', '100');
final _r135 = _upTo(r'\d|[1-9]\d|1[0-2]\d|13[0-4]', '135');
final _r300 = _upTo(r'\d|[1-9]\d|[12]\d{2}', '300');
final _r315 = _upTo(r'\d|[1-9]\d|[12]\d{2}|30\d|31[0-4]', '315');
final _r1000 = _upTo(r'\d|[1-9]\d{1,2}', '1000');

Map<String, dynamic> _param(String key, String group, List<(String, String)> units, {bool deprecated = false}) {
  return {
    'key': key,
    'labelKey': 'bloodGasParameter${key[0].toUpperCase()}${key.substring(1)}',
    'group': group,
    'deprecated': deprecated,
    'units': [for (final u in units) {'unit': u.$1, 'regex': u.$2}],
  };
}

Map<String, dynamic> _option(String prefix, String key, {bool deprecated = false}) {
  return {'key': key, 'labelKey': '$prefix${key[0].toUpperCase()}${key.substring(1)}', 'deprecated': deprecated};
}

final Map<String, dynamic> _catalogJson = {
  'version': 'v1',
  'groups': [
    for (final g in ['context', 'acidBase', 'oximetry', 'metabolites']) _option('bloodGasGroup', g),
  ],
  'parameters': [
    _param('temperature', 'context', [('°C', _typed(_upTo(r'1\d|[23]\d|4[0-4]', '45')))]),
    _param('fio2', 'context', [('%', _typed(_upTo(r'2[1-9]|[3-9]\d', '100')))]),
    _param('o2Flow', 'context', [('l/min', _typed(_upTo(r'\d|[1-7]\d', '80')))]),
    _param('ph', 'acidBase', [('', r'^[<>]?(?:[67](?:[.,]\d{1,3})?|8(?:[.,](?:[0-4]\d{0,2}|50{0,2}))?)$')]),
    _param('pco2', 'acidBase', [('mmHg', _measured(_r300)), ('kPa', _measured(_r40))]),
    _param('po2', 'acidBase', [('mmHg', _measured(_r1000)), ('kPa', _measured(_r135))]),
    _param('beEcf', 'acidBase', [('mmol/l', _signed(_r50))]),
    _param('anionGap', 'acidBase', [('mmol/l', '^[<>]?(?:-(?:$_r30)|\\+?(?:$_r100))\$')]),
    _param('so2', 'oximetry', [('%', _measured(_r100))]),
    _param('hb', 'oximetry', [('g/dl', _measured(_r30)), ('g/l', _measured(_r300))]),
    _param('lactate', 'metabolites', [('mmol/l', _measured(_r35)), ('mg/dl', _measured(_r315))]),
    _param('legacy', 'metabolites', [('mmol/l', _measured(_r100))], deprecated: true),
  ],
  'sampleTypes': [
    for (final s in ['arterial', 'venous', 'capillary']) _option('bloodGasSample', s),
    _option('bloodGasSample', 'oldType', deprecated: true),
  ],
  'oxygenDeliveries': [for (final o in ['roomAir', 'mask', 'invasive']) _option('bloodGasO2', o)],
};

final _catalog = BloodGasCatalog.fromJson(jsonDecode(jsonEncode(_catalogJson)) as Map<String, dynamic>);

const _time = '2026-09-28T08:30:00';

String _sample([Map<String, dynamic> more = const {}]) {
  return jsonEncode({'timestamp': _time, 'sampleType': 'arterial', ...more});
}

List<BloodGasParameterOption> _opts(List<String> raw) => parseBloodGasParameterOptions(raw);

bool _valid(String raw, [List<String> options = const []]) => bloodGasEntryValid(raw, _catalog, _opts(options));

Category _category(List<String> value, {List<String> options = const [], bool deactivateMandatory = false}) {
  return Category(
    name: 'c',
    comment: '',
    elements: [
      Field(
        id: 'f1',
        value: value,
        deactivateMandatory: deactivateMandatory,
        isMandatory: true,
        type: 'BloodGas',
        options: options,
      ),
    ],
  );
}

Widget _app(Widget child) {
  return MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void _bigScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 5000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

// Opens the dialog and returns the result once it is closed.
Future<Future<BloodGasSample?>> _openDialog(
  WidgetTester tester, {
  List<String> options = const [],
  BloodGasSample? initial,
}) async {
  _bigScreen(tester);
  late Future<BloodGasSample?> result;
  await tester.pumpWidget(_app(Builder(
    builder: (context) => ElevatedButton(
      onPressed: () => result = showDialog<BloodGasSample>(
        context: context,
        builder: (_) => BloodGasSampleDialog(catalog: _catalog, options: _opts(options), initial: initial),
      ),
      child: const Text('open'),
    ),
  )));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return result;
}

Finder _value(String key) => find.byKey(ValueKey('bloodGasValue_$key'));

Future<void> _enter(WidgetTester tester, String key, String text) async {
  await tester.enterText(_value(key), text);
  await tester.pump();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.text('Übernehmen'));
  await tester.pumpAndSettle();
}

void main() {
  group('BloodGas catalog', () {
    test('parses groups, parameters, units, options', () {
      expect(_catalog.version, 'v1');
      final po2 = _catalog.findParameter('pO2')!;
      expect(po2.key, 'po2');
      expect(po2.units.map((u) => u.unit), ['mmHg', 'kPa']);
      expect(po2.defaultUnit.unit, 'mmHg');
      expect(po2.hasUnitChoice, true);
      expect(_catalog.findParameter('ph')!.defaultUnit.unit, '');
      expect(_catalog.findParameter('temperature')!.isContext, true);
      expect(_catalog.findParameter('legacy')!.deprecated, true);
      expect(_catalog.findSampleType('ARTERIAL')!.key, 'arterial');
      expect(_catalog.findOxygenDelivery('invasive'), isNotNull);
      expect(BloodGasCatalog.tryParse('{nope'), isNull);
    });

    test('labels: all catalog keys translated, unknown => null', () {
      for (final locale in ['de', 'en', 'uk']) {
        final l10n = lookupAppLocalizations(Locale(locale));
        for (final key in [
          ..._catalog.parameters.where((p) => !p.deprecated).map((p) => p.labelKey),
          ..._catalog.groups.map((g) => g.labelKey),
          ..._catalog.sampleTypes.where((s) => !s.deprecated).map((s) => s.labelKey),
          ..._catalog.oxygenDeliveries.map((o) => o.labelKey),
          'bloodGasParameterHco3Std',
          'bloodGasSampleEcmoPostOxygenator',
          'bloodGasGroupRenal',
          'bloodGasLegendCorrected',
        ]) {
          expect(bloodGasLabel(l10n, key), isNotEmpty, reason: '$locale $key');
        }
        expect(bloodGasLabel(l10n, 'bloodGasParameterHorovitz'), isNull);
        expect(bloodGasLabel(l10n, null), isNull);
      }
      final de = lookupAppLocalizations(const Locale('de'));
      expect(bloodGasLabel(de, 'bloodGasParameterHct'), 'Hkt');
      expect(bloodGasLabel(de, 'bloodGasSampleCapillary'), 'Kapillär');
    });
  });

  group('Catalog loading (BGA and vascular access)', () {
    final vascularV1 = jsonEncode({
      'version': 'a1',
      'types': [
        {'key': 'pvc', 'labelKey': 'vascularAccessTypePvc', 'sizeUnits': [], 'locations': []},
      ],
      'regexes': {},
    });
    final vascularV2 = vascularV1.replaceAll('"a1"', '"a2"');
    final bloodGasV1 = jsonEncode(_catalogJson);
    final bloodGasV2 = jsonEncode({..._catalogJson, 'version': 'v2'});

    for (final (name, parse, v1, v2) in [
      ('BGA', bloodGasCatalogVersion, bloodGasV1, bloodGasV2),
      ('vascular access', vascularAccessCatalogVersion, vascularV1, vascularV2),
    ]) {
      test('$name: same version keeps the stored catalog', () {
        final stored = StoredCatalog(version: parse(v1)!, json: v1);
        expect(catalogUpdate(stored: stored, body: v1, parseVersion: parse), isNull);
      });

      test('$name: new version replaces catalog and version', () {
        final stored = StoredCatalog(version: parse(v1)!, json: v1);
        final update = catalogUpdate(stored: stored, body: v2, parseVersion: parse)!;
        expect(update.version, parse(v2));
        expect(update.json, v2);
      });

      test('$name: first fetch stores, unreadable response keeps the cache', () {
        expect(catalogUpdate(stored: null, body: v1, parseVersion: parse)!.version, parse(v1));
        final stored = StoredCatalog(version: parse(v1)!, json: v1);
        expect(() => catalogUpdate(stored: stored, body: '{nope', parseVersion: parse), throwsException);
      });
    }

    test('StoredCatalog round trip', () {
      const stored = StoredCatalog(version: 'x', json: '{}');
      expect(StoredCatalog.fromMap(stored.toMap())!.version, 'x');
      expect(StoredCatalog.fromMap(null), isNull);
      expect(StoredCatalog.fromMap({'version': 'x'}), isNull);
    });
  });

  group('BloodGas template options', () {
    test('option format, unit only when preselected', () {
      expect(jsonDecode(const BloodGasParameterOption(name: 'po2', unit: 'kPa').toOption()),
          {'Type': 'Parameter', 'Name': 'po2', 'Unit': 'kPa'});
      expect(jsonDecode(const BloodGasParameterOption(name: 'lactate').toOption()),
          {'Type': 'Parameter', 'Name': 'lactate'});
      final parsed = _opts(['{"Type":"Parameter","Name":"po2","Unit":"kPa"}', '{"Type":"Mode","Name":"x"}', 'nope']);
      expect(parsed.map((o) => (o.name, o.unit)), [('po2', 'kPa')]);
    });

    test('no options => all non-deprecated parameters in catalog order', () {
      final offered = bloodGasOfferedParameters(_catalog, const []);
      expect(offered.first.key, 'temperature');
      expect(offered.map((p) => p.key), isNot(contains('legacy')));
      expect(offered.length, _catalog.parameters.length - 1);
    });

    test('selection restricts, catalog order wins', () {
      final offered = bloodGasOfferedParameters(_catalog, _opts([
        const BloodGasParameterOption(name: 'lactate').toOption(),
        const BloodGasParameterOption(name: 'PH').toOption(),
      ]));
      expect(offered.map((p) => p.key), ['ph', 'lactate']);
    });

    test('unit preselection: template, otherwise first unit; unknown unit falls back', () {
      final po2 = _catalog.findParameter('po2')!;
      expect(bloodGasPreselectedUnit(po2, _opts([const BloodGasParameterOption(name: 'po2', unit: 'kPa').toOption()])).unit,
          'kPa');
      expect(bloodGasPreselectedUnit(po2, const []).unit, 'mmHg');
      expect(bloodGasPreselectedUnit(po2, _opts([const BloodGasParameterOption(name: 'po2', unit: 'bar').toOption()])).unit,
          'mmHg');
    });
  });

  group('BloodGas values', () {
    test('comparator split / compose', () {
      expect(splitBloodGasComparator('>20.00'), ('>', '20.00'));
      expect(splitBloodGasComparator('7,31'), ('', '7,31'));
      expect(composeBloodGasValue('>', '20.00'), '>20.00');
      expect(composeBloodGasValue('', '5'), '5');
      expect(composeBloodGasValue('<', ''), '');
      expect(composeBloodGasValue('>', '<0,30'), '<0,30');
    });

    test('typographic minus is replaced by ASCII minus', () {
      expect(normalizeBloodGasValue(' −8,4 '), '-8,4');
      expect(composeBloodGasValue('', '−8,4'), '-8,4');
    });

    test('signed parameters: only BE and anion gap', () {
      final signed = _catalog.parameters.where((p) => p.allowsSign).map((p) => p.key);
      expect(signed, ['beEcf', 'anionGap']);
      expect(_catalog.parameters.where((p) => !p.allowsComparator).map((p) => p.key),
          ['temperature', 'fio2', 'o2Flow']);
    });
  });

  group('BloodGas entry validation (wie UnitTestBloodGas.cs)', () {
    test('valid sample from the spec', () {
      expect(
        _valid(jsonEncode({
          'timestamp': _time,
          'sampleType': 'capillary',
          'oxygenDelivery': 'invasive',
          'temperature': '33,5',
          'temperatureCorrected': true,
          'fio2': '40',
          'ph': '7,31',
          'pco2': '5,9',
          'pco2Unit': 'kPa',
          'lactate': '>20.00',
          'lactateUnit': 'mmol/l',
          'beEcf': '-8,4',
        })),
        true,
      );
    });

    test('timestamp and sample type are mandatory', () {
      expect(_valid(jsonEncode({'sampleType': 'arterial', 'ph': '7,4'})), false);
      expect(_valid(jsonEncode({'timestamp': 'gestern', 'sampleType': 'arterial', 'ph': '7,4'})), false);
      expect(_valid(jsonEncode({'timestamp': _time, 'ph': '7,4'})), false);
      expect(_valid(_sample({'sampleType': 'blood', 'ph': '7,4'})), false);
    });

    test('at least one measured value outside context', () {
      expect(_valid(_sample()), false);
      expect(_valid(_sample({'temperature': '37', 'fio2': '40'})), false);
      expect(_valid(_sample({'temperature': '37', 'ph': '7,4'})), true);
    });

    test('unit: required for multi-unit parameters, must belong to the parameter', () {
      expect(_valid(_sample({'po2': '80'})), false);
      expect(_valid(_sample({'po2': '80', 'po2Unit': 'mmHg'})), true);
      expect(_valid(_sample({'po2': '80', 'po2Unit': 'bar'})), false);
      expect(_valid(_sample({'beEcf': '-2'})), true);
      expect(_valid(_sample({'beEcf': '-2', 'beEcfUnit': 'mmol/l'})), true);
    });

    test('value checked against the regex of the chosen unit', () {
      expect(_valid(_sample({'po2': '500', 'po2Unit': 'mmHg'})), true);
      expect(_valid(_sample({'po2': '500', 'po2Unit': 'kPa'})), false);
      expect(_valid(_sample({'lactate': '>20.00', 'lactateUnit': 'mmol/l'})), true);
      expect(_valid(_sample({'lactate': '36', 'lactateUnit': 'mmol/l'})), false);
    });

    test('< / > not allowed for context values, minus only for BE / anion gap', () {
      expect(_valid(_sample({'temperature': '>40', 'ph': '7,4'})), false);
      expect(_valid(_sample({'fio2': '<30', 'ph': '7,4'})), false);
      expect(_valid(_sample({'ph': '<6,8'})), true);
      expect(_valid(_sample({'beEcf': '-8,4'})), true);
      expect(_valid(_sample({'anionGap': '-4'})), true);
      expect(_valid(_sample({'so2': '-4'})), false);
      expect(_valid(_sample({'beEcf': '−8,4'})), false);
    });

    test('temperatureCorrected: JSON boolean, only with temperature', () {
      expect(_valid(_sample({'ph': '7,4', 'temperatureCorrected': true})), false);
      expect(_valid(_sample({'ph': '7,4', 'temperature': '37', 'temperatureCorrected': true})), true);
      expect(_valid(_sample({'ph': '7,4', 'temperature': '37', 'temperatureCorrected': 'true'})), false);
      expect(_valid(_sample({'ph': '7,4', 'temperatureCorrected': false})), true);
    });

    test('oxygen delivery optional, from the catalog', () {
      expect(_valid(_sample({'ph': '7,4', 'oxygenDelivery': 'mask'})), true);
      expect(_valid(_sample({'ph': '7,4', 'oxygenDelivery': 'tent'})), false);
    });

    test('no unknown and no duplicate keys (po2 == pO2), strings only', () {
      expect(_valid(_sample({'ph': '7,4', 'horovitz': '300'})), false);
      expect(_valid(_sample({'po2': '80', 'pO2': '81', 'po2Unit': 'mmHg'})), false);
      expect(_valid(_sample({'ph': 7.4})), false);
      expect(_valid(_sample({'ph': '7,4', 'so2': '', 'hb': null})), true);
    });

    test('parameters outside the template selection are rejected', () {
      final options = [const BloodGasParameterOption(name: 'ph').toOption()];
      expect(_valid(_sample({'ph': '7,4'}), options), true);
      expect(_valid(_sample({'ph': '7,4', 'so2': '98'}), options), false);
    });

    test('deprecated keys stay valid', () {
      expect(_valid(_sample({'sampleType': 'oldType', 'legacy': '5'})), true);
    });
  });

  group('BloodGas serialization', () {
    test('strings as entered, units next to values, real boolean', () {
      final sample = BloodGasSample(
        timestamp: _time,
        sampleType: 'capillary',
        temperatureCorrected: true,
        values: {'temperature': '33,5', 'ph': '7,31', 'pco2': '5,9'},
        units: {'temperature': '°C', 'pco2': 'kPa'},
      );
      expect(jsonDecode(sample.toJsonString()), {
        'timestamp': _time,
        'sampleType': 'capillary',
        'temperature': '33,5',
        'temperatureUnit': '°C',
        'temperatureCorrected': true,
        'ph': '7,31',
        'pco2': '5,9',
        'pco2Unit': 'kPa',
      });
      expect(_valid(sample.toJsonString()), true);
    });

    test('round trip keeps unknown keys', () {
      final raw = _sample({'ph': '7,4', 'horovitz': '300', 'horovitzUnit': 'mmHg'});
      final sample = BloodGasSample.fromJsonString(raw);
      expect(sample.values, {'ph': '7,4', 'horovitz': '300'});
      expect(sample.units, {'horovitz': 'mmHg'});
      expect(jsonDecode(sample.toJsonString()), jsonDecode(raw));
    });

    test('samples sorted by timestamp, stable, without timestamp last', () {
      final values = [
        _sample({'timestamp': '2026-09-28T10:00:00', 'ph': '1'}),
        jsonEncode({'sampleType': 'arterial', 'ph': '2'}),
        _sample({'timestamp': '2026-09-28T08:00:00', 'ph': '3'}),
        _sample({'timestamp': '2026-09-28T10:00:00', 'ph': '4'}),
      ];
      sortBloodGasSamples(values);
      expect(values.map((v) => BloodGasSample.fromJsonString(v).values['ph']), ['3', '1', '4', '2']);
    });
  });

  group('BloodGas display', () {
    final de = lookupAppLocalizations(const Locale('de'));

    test('summary grouped, units and (korr.)', () {
      final sample = BloodGasSample.fromJsonString(jsonEncode({
        'timestamp': _time,
        'sampleType': 'capillary',
        'oxygenDelivery': 'invasive',
        'lactate': '>20.00',
        'lactateUnit': 'mmol/l',
        'temperature': '33,5',
        'temperatureCorrected': true,
        'ph': '7,31',
      }));
      expect(bloodGasSampleTitle(de, _catalog, sample), '28.09.2026 08:30 · Kapillär · O2-Gabe: Invasive Beatmung');
      expect(bloodGasSampleLines(de, _catalog, sample), [
        'Abnahmebedingungen: Patiententemperatur 33,5 °C (korr.)',
        'Säure-Basen: pH 7,31',
        'Stoffwechsel: Laktat >20.00 mmol/l',
      ]);
    });

    test('unknown and deprecated keys are shown, never hidden', () {
      final sample = BloodGasSample.fromJsonString(jsonEncode({
        'timestamp': _time,
        'sampleType': 'ecmoLeft',
        'oxygenDelivery': 'tent',
        'legacy': '5',
        'horovitz': '300',
      }));
      expect(bloodGasSampleTitle(de, _catalog, sample), '28.09.2026 08:30 · ecmoLeft · O2-Gabe: tent');
      expect(bloodGasSampleLines(de, _catalog, sample), ['Stoffwechsel: legacy 5 mmol/l', 'horovitz 300']);
      expect(_valid(jsonEncode({'timestamp': _time, 'sampleType': 'ecmoLeft', 'ph': '7,4'})), false);
    });

    test('without catalog everything is shown raw', () {
      final sample = BloodGasSample.fromJsonString(_sample({'po2': '80', 'po2Unit': 'kPa'}));
      expect(bloodGasSampleTitle(de, null, sample), '28.09.2026 08:30 · arterial');
      expect(bloodGasSampleLines(de, null, sample), ['po2 80 kPa']);
    });
  });

  group('BloodGas mandatory validation', () {
    test('empty => not filled', () {
      expect(_category([]).notFilledButMandatory, 1);
    });

    test('valid samples => filled', () {
      final category = _category([_sample({'ph': '7,4'}), _sample({'po2': '80', 'po2Unit': 'kPa'})]);
      expect(category.notFilledButMandatory, 0);
      expect(category.allMandatoryFilled, true);
    });

    test('sample without sample type or without values => not filled', () {
      expect(_category([jsonEncode({'timestamp': _time, 'ph': '7,4'})]).notFilledButMandatory, 1);
      expect(_category([_sample()]).notFilledButMandatory, 1);
    });

    test('parameter outside the template => not filled', () {
      final options = [const BloodGasParameterOption(name: 'ph').toOption()];
      expect(_category([_sample({'so2': '98'})], options: options).notFilledButMandatory, 1);
    });

    test('deactivated mandatory => empty allowed', () {
      expect(_category([], deactivateMandatory: true).notFilledButMandatory, 0);
    });
  });

  group('BloodGas sample dialog', () {
    testWidgets('"<"/">" toggle only outside context, prepended on save', (tester) async {
      final result = await _openDialog(tester);

      expect(find.byKey(const ValueKey('bloodGasComparator_lactate')), findsOneWidget);
      expect(find.byKey(const ValueKey('bloodGasComparator_ph')), findsOneWidget);
      for (final key in ['temperature', 'fio2', 'o2Flow']) {
        expect(find.byKey(ValueKey('bloodGasComparator_$key')), findsNothing, reason: key);
      }

      await tester.tap(find.text('Arteriell'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('bloodGasComparator_lactate')));
      await tester.tap(find.byKey(const ValueKey('bloodGasComparator_lactate')));
      await _enter(tester, 'lactate', '20.00');
      await _save(tester);

      final sample = (await result)!;
      expect(sample.values['lactate'], '>20.00');
      expect(sample.units['lactate'], 'mmol/l');
    });

    testWidgets('after selecting, only the chosen sample type / O2 delivery plus "Ändern" is shown', (tester) async {
      await _openDialog(tester);
      expect(find.text('Venös'), findsOneWidget);
      expect(find.text('Ändern'), findsNothing);

      await tester.tap(find.text('Arteriell'));
      await tester.pump();
      expect(find.text('Venös'), findsNothing);
      expect(find.text('Ändern'), findsOneWidget);

      await tester.tap(find.text('Ändern'));
      await tester.pump();
      await tester.tap(find.text('Venös'));
      await tester.pump();
      expect(find.text('Arteriell'), findsNothing);
      expect(find.text('Venös'), findsOneWidget);

      await tester.tap(find.text('Maske'));
      await tester.pump();
      expect(find.text('Raumluft'), findsNothing);
      await tester.tap(find.text('Ändern').last);
      await tester.pump();
      await tester.tap(find.text('Maske'));
      await tester.pump();
      expect(find.text('Raumluft'), findsOneWidget);
      expect(find.text('Ändern'), findsOneWidget);
    });

    testWidgets('minus keyboard only for BE and anion gap', (tester) async {
      await _openDialog(tester);
      TextInputType keyboard(String key) => tester.widget<TextField>(_value(key)).keyboardType;

      expect(keyboard('beEcf'), const TextInputType.numberWithOptions(decimal: true, signed: true));
      expect(keyboard('anionGap'), const TextInputType.numberWithOptions(decimal: true, signed: true));
      expect(keyboard('ph'), const TextInputType.numberWithOptions(decimal: true));
      expect(keyboard('temperature'), const TextInputType.numberWithOptions(decimal: true));
    });

    testWidgets('typographic minus is sent as ASCII minus', (tester) async {
      final result = await _openDialog(tester);
      await tester.tap(find.text('Venös'));
      await _enter(tester, 'beEcf', '−8,4');
      await _save(tester);
      expect((await result)!.values['beEcf'], '-8,4');
    });

    testWidgets('temperatureCorrected disabled without temperature', (tester) async {
      final result = await _openDialog(tester);
      CheckboxListTile tile() => tester.widget(find.byKey(const ValueKey('bloodGasTemperatureCorrected')));

      expect(tile().onChanged, isNull);
      await _enter(tester, 'temperature', '33,5');
      expect(tile().onChanged, isNotNull);
      await tester.tap(find.byKey(const ValueKey('bloodGasTemperatureCorrected')));
      await tester.pump();
      expect(tile().value, true);

      await _enter(tester, 'temperature', '');
      expect(tile().onChanged, isNull);
      expect(tile().value, false);

      await tester.tap(find.text('Arteriell'));
      await _enter(tester, 'ph', '7,4');
      await _save(tester);
      expect((await result)!.temperatureCorrected, false);
    });

    testWidgets('save blocked without sample type or measured value', (tester) async {
      final result = await _openDialog(tester);
      final de = lookupAppLocalizations(const Locale('de'));

      await _enter(tester, 'ph', '7,4');
      await _save(tester);
      expect(find.text(de.bloodGasSampleTypeRequired), findsOneWidget);
      expect(find.byType(BloodGasSampleDialog), findsOneWidget);

      await tester.tap(find.text('Arteriell'));
      await _enter(tester, 'ph', '');
      await _enter(tester, 'temperature', '37');
      await _enter(tester, 'fio2', '40');
      await _save(tester);
      expect(find.text(de.bloodGasMeasuredValueRequired), findsOneWidget);
      expect(find.byType(BloodGasSampleDialog), findsOneWidget);

      await _enter(tester, 'po2', '80');
      await _save(tester);
      expect(find.byType(BloodGasSampleDialog), findsNothing);
      expect((await result)!.values, {'temperature': '37', 'fio2': '40', 'po2': '80'});
    });

    testWidgets('unit preselected from template, change keeps the value and swaps the regex', (tester) async {
      final result = await _openDialog(tester, options: [
        const BloodGasParameterOption(name: 'po2', unit: 'kPa').toOption(),
        const BloodGasParameterOption(name: 'pco2').toOption(),
      ]);

      expect(_value('ph'), findsNothing);
      expect(find.descendant(of: find.byKey(const ValueKey('bloodGasUnit_po2')), matching: find.text('kPa')),
          findsOneWidget);
      expect(find.descendant(of: find.byKey(const ValueKey('bloodGasUnit_pco2')), matching: find.text('mmHg')),
          findsOneWidget);

      await tester.tap(find.text('Arteriell'));
      await _enter(tester, 'po2', '500');
      final de = lookupAppLocalizations(const Locale('de'));
      expect(find.text(de.protocolRegexNotMatchedError), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('bloodGasUnit_po2')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('mmHg').last);
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(_value('po2')).controller!.text, '500');
      expect(find.text(de.protocolRegexNotMatchedError), findsNothing);

      await _save(tester);
      final sample = (await result)!;
      expect(sample.values['po2'], '500');
      expect(sample.units['po2'], 'mmHg');
    });

    testWidgets('editing keeps stored comparator, unit and unknown keys', (tester) async {
      final initial = BloodGasSample.fromJsonString(_sample({
        'sampleType': 'oldType',
        'lactate': '<0,30',
        'lactateUnit': 'mg/dl',
        'horovitz': '300',
      }));
      final result = await _openDialog(tester, initial: initial);

      expect(find.text('oldType'), findsOneWidget);
      expect(tester.widget<TextField>(_value('lactate')).controller!.text, '0,30');
      expect(find.text('horovitz: 300'), findsOneWidget);

      await _save(tester);
      final sample = (await result)!;
      expect(sample.sampleType, 'oldType');
      expect(sample.values, {'lactate': '<0,30', 'horovitz': '300'});
      expect(sample.units, {'lactate': 'mg/dl'});
    });
  });

  group('BloodGas template editor', () {
    Future<BloodGasFieldTemplate> pumpEditor(WidgetTester tester, [List<String> options = const []]) async {
      _bigScreen(tester);
      final template = BloodGasFieldTemplate(name: 'BGA', id: 'f1', options: options);
      await tester.pumpWidget(_app(BloodGasParametersEditor(template: template, catalog: _catalog)));
      await tester.pumpAndSettle();
      return template;
    }

    Finder checkbox(String label) =>
        find.descendant(of: find.widgetWithText(CheckboxListTile, label), matching: find.byType(Checkbox));

    Future<void> setAllParameters(WidgetTester tester, bool value) async {
      final tile = tester.widget<SwitchListTile>(find.byKey(const ValueKey('bloodGasAllParameters')));
      if (tile.value != value) {
        await tester.tap(find.byKey(const ValueKey('bloodGasAllParameters')));
        await tester.pump();
      }
    }

    testWidgets('switch "all parameters": on by default, only switches the UI', (tester) async {
      final template = await pumpEditor(tester);
      expect(tester.widget<SwitchListTile>(find.byKey(const ValueKey('bloodGasAllParameters'))).value, true);
      expect(find.byType(CheckboxListTile), findsNothing);
      expect(template.toJson()['Options'], isEmpty);

      await setAllParameters(tester, false);
      expect(find.byType(CheckboxListTile), findsWidgets);
      await tester.tap(checkbox('pH'));
      await tester.pump();
      expect(template.options.map(jsonDecode), [
        {'Type': 'Parameter', 'Name': 'ph'},
      ]);

      await setAllParameters(tester, true);
      expect(find.byType(CheckboxListTile), findsNothing);
      expect(template.toJson()['Options'], isEmpty);
      await setAllParameters(tester, false);
      expect(tester.widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, 'pH')).value, true);
      expect(template.options.length, 1);
    });

    testWidgets('switch is off when the template restricts parameters', (tester) async {
      await pumpEditor(tester, [const BloodGasParameterOption(name: 'ph').toOption()]);
      expect(tester.widget<SwitchListTile>(find.byKey(const ValueKey('bloodGasAllParameters'))).value, false);
      expect(find.byType(CheckboxListTile), findsWidgets);
    });

    testWidgets('empty selection sends Options: []', (tester) async {
      final template = await pumpEditor(tester);
      await setAllParameters(tester, false);
      expect(template.toJson()['Options'], isEmpty);

      await tester.tap(checkbox('pH'));
      await tester.pump();
      expect(template.options.length, 1);

      await tester.tap(checkbox('pH'));
      await tester.pump();
      expect(template.toJson()['Options'], isEmpty);
    });

    testWidgets('unit preselection only for parameters with several units', (tester) async {
      final template = await pumpEditor(tester);
      await setAllParameters(tester, false);
      await tester.tap(checkbox('pH'));
      await tester.tap(checkbox('BE (ecf)'));
      await tester.pump();
      expect(find.byType(DropdownButton<String?>), findsNothing);

      await tester.tap(checkbox('pO2'));
      await tester.pump();
      expect(find.byType(DropdownButton<String?>), findsOneWidget);

      await tester.tap(find.byType(DropdownButton<String?>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('kPa').last);
      await tester.pumpAndSettle();
      expect(template.options.map(jsonDecode), [
        {'Type': 'Parameter', 'Name': 'ph'},
        {'Type': 'Parameter', 'Name': 'po2', 'Unit': 'kPa'},
        {'Type': 'Parameter', 'Name': 'beEcf'},
      ]);
    });

    testWidgets('deprecated parameters hidden', (tester) async {
      await pumpEditor(tester);
      await setAllParameters(tester, false);
      expect(find.text('legacy'), findsNothing);
      expect(find.text('pH'), findsOneWidget);
    });

    testWidgets('stored unknown and deprecated selections are shown until removed', (tester) async {
      final template = await pumpEditor(tester, [
        const BloodGasParameterOption(name: 'legacy').toOption(),
        const BloodGasParameterOption(name: 'horovitz').toOption(),
      ]);
      expect(find.text('legacy'), findsOneWidget);
      expect(find.text('horovitz'), findsOneWidget);

      await tester.tap(checkbox('horovitz'));
      await tester.pump();
      expect(find.text('horovitz'), findsNothing);
      expect(template.options.map((o) => jsonDecode(o)['Name']), ['legacy']);
    });
  });
}
