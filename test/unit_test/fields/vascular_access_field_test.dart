import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/category_handler/vascular_access.dart';
import 'package:app/components/field_handler/fields/handler/vascular_access_labels.dart';
import 'package:app/components/field_handler/fields/vascular_access_field.dart';
import 'package:app/l10n/gen/app_localizations.dart';

// Part of the catalog with the same rules as in the backend.
const _gauge = r'^(?:[12]\d|30)$';
const _french = r'^(?:(?:[1-9]|[12]\d)(?:[.,]\d)?|30(?:[.,]0)?)$';
const _needleLength = r'^(?:[5-9]|[1-5]\d|60)$';

// Converts a catalog key to PascalCase.
String _pascal(String key) => key[0].toUpperCase() + key.substring(1);

Map<String, dynamic> _type(
  String key,
  List<(String, String)> units,
  List<(String, bool)> locations,
  Set<String> attributes, {
  bool deprecated = false,
}) {
  return {
    'key': key,
    'labelKey': 'vascularAccessType${_pascal(key)}',
    'deprecated': deprecated,
    'sizeUnits': [for (final u in units) {'unit': u.$1, 'regex': u.$2}],
    'attributes': {
      for (final a in ['lumens', 'malfunction', 'catecholamines', 'ibp', 'insertionDepth', 'positionVerified', 'portNeedle'])
        a: attributes.contains(a),
    },
    'locations': [
      for (final l in locations)
        {
          'key': l.$1,
          'labelKey': 'vascularAccessLocation${_pascal(l.$1)}',
          'hasSide': l.$2,
          'deprecated': false,
          'hintKey': l.$1 == 'sternum' ? 'vascularAccessHintAdultsOnly' : null,
        },
    ],
  };
}

final _catalog = VascularAccessCatalog.fromJson(jsonDecode(jsonEncode({
  'version': 'test',
  'types': [
    _type('pvc', [('G', _gauge)], [('forearm', true), ('dorsalHand', true)], {'malfunction', 'catecholamines'}),
    _type('arterial', [('G', _gauge), ('Fr', _french)], [('radialArtery', true), ('femoralArtery', true)],
        {'malfunction', 'ibp'}),
    _type('cvc', [('Fr', _french), ('G', _gauge)], [('internalJugularVein', true), ('femoralVein', true)],
        {'lumens', 'catecholamines', 'insertionDepth', 'positionVerified'}),
    _type('picc', [('Fr', _french), ('G', _gauge)], [('basilicVein', true)],
        {'lumens', 'catecholamines', 'insertionDepth', 'positionVerified'}),
    _type('io', [('mm', _needleLength)], [('proximalTibia', true), ('sternum', false)], {'malfunction', 'catecholamines'}),
    _type('port', [('G', _gauge)], [('chestWall', true)], {'lumens', 'catecholamines', 'portNeedle'}),
    _type('uvc', [('Fr', _french)], [('umbilicus', false)],
        {'lumens', 'catecholamines', 'insertionDepth', 'positionVerified'}),
    _type('legacy', [], [('forearm', true)], {}, deprecated: true),
  ],
  'regexes': {
    'lumens': r'^[1-9]$',
    'functioningLumens': r'^\d$',
    'insertionDepth': r'^(?:0[.,][5-9]|(?:[1-9]|[1-7]\d)(?:[.,]\d)?|80(?:[.,]0)?)$',
  },
})) as Map<String, dynamic>);

String _entry(String? type, String? location, [Map<String, dynamic> more = const {}]) {
  return jsonEncode({
    'type': ?type,
    'location': ?location,
    ...more,
  });
}

bool _valid(String raw, [Set<String>? allowed]) => vascularAccessEntryValid(raw, _catalog, allowed);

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
        type: 'VascularAccess',
        options: options,
      ),
    ],
  );
}

void main() {
  group('VascularAccess catalog', () {
    test('parses types, locations, units and attributes', () {
      final cvc = _catalog.findType('CVC')!;
      expect(cvc.key, 'cvc');
      expect(cvc.sizeUnits.map((u) => u.unit), ['Fr', 'G']);
      expect(cvc.hasLumens, true);
      expect(cvc.allowsFlag(kVascFlagCatecholamines), true);
      expect(cvc.allowsFlag(kVascFlagIbp), false);
      expect(cvc.allowsFlag(kVascFlagRemoved), true);

      final sternum = _catalog.findType('io')!.findLocation('sternum')!;
      expect(sternum.hasSide, false);
      expect(sternum.hintKey, 'vascularAccessHintAdultsOnly');
      expect(_catalog.findType('io')!.findLocation('proximalTibia')!.hintKey, isNull);
      expect(_catalog.findType('legacy')!.deprecated, true);
    });

    test('unreadable catalog => null', () {
      expect(VascularAccessCatalog.tryParse('{nope'), isNull);
    });
  });

  group('VascularAccess labels', () {
    test('known keys are translated, unknown keys are null', () {
      for (final locale in ['de', 'en', 'uk']) {
        final l10n = lookupAppLocalizations(Locale(locale));
        expect(vascularAccessLabel(l10n, 'vascularAccessTypePvc'), isNotEmpty);
        expect(vascularAccessLabel(l10n, 'vascularAccessLocationInternalJugularVein'), isNotEmpty);
        expect(vascularAccessLabel(l10n, 'vascularAccessHintAdultsOnly'), isNotEmpty);
        expect(vascularAccessLabel(l10n, 'vascularAccessLocationDorsalisPedisArtery'), isNotEmpty);
        expect(vascularAccessLabel(l10n, 'vascularAccessColumnType'), isNotEmpty);
        expect(vascularAccessLabel(l10n, 'vascularAccessNoteIbp'), isNotEmpty);
        expect(vascularAccessLabel(l10n, 'vascularAccessSideLeft'), isNotEmpty);
        expect(vascularAccessLabel(l10n, 'vascularAccessFunctioning'), isNotEmpty);
        expect(vascularAccessLabel(l10n, 'vascularAccessTypeEcmo'), isNull);
        expect(vascularAccessLabel(l10n, 'VASC_TYPE_PVC'), isNull);
        expect(vascularAccessLabel(l10n, null), isNull);
      }
      final de = lookupAppLocalizations(const Locale('de'));
      expect(vascularAccessLabel(de, 'vascularAccessTypeCvc'), 'Zentralvenöser Katheter (ZVK)');
    });

    test('summary shows unknown keys as placeholder instead of hiding them', () {
      final de = lookupAppLocalizations(const Locale('de'));
      final known = VascularAccessEntry.fromJsonString(
          _entry('cvc', 'internalJugularVein', {'side': 'right', 'size': '8,5', 'sizeUnit': 'Fr', 'lumens': '3'}));
      expect(vascularAccessSummary(de, _catalog, known),
          'Zentralvenöser Katheter (ZVK) · V. jugularis interna rechts · 8,5 Fr · 3 Lumen');

      final unknown = VascularAccessEntry.fromJsonString(_entry('ecmo', 'somewhere'));
      expect(vascularAccessSummary(de, _catalog, unknown),
          'Unbekannte Zugangsart (ecmo) · Unbekannte Lage (somewhere)');
    });
  });

  group('VascularAccess template options', () {
    test('no options => all types', () {
      expect(parseVascularAccessAllowedTypes(const []), isNull);
    });

    test('restriction round trip', () {
      final options = ['pvc', 'io'].map(vascularAccessTypeOption).toList();
      expect(jsonDecode(options.first), {'Type': 'AccessType', 'Name': 'pvc'});
      expect(parseVascularAccessAllowedTypes(options), {'pvc', 'io'});
    });

    test('restriction ignores case', () {
      expect(vascularAccessTypeAllowed(null, 'pvc'), true);
      expect(vascularAccessTypeAllowed({'PVC'}, ' pvc '), true);
      expect(vascularAccessTypeAllowed({'pvc'}, 'io'), false);
    });
  });

  group('VascularAccess arterial / venous', () {
    test('arterial types, case-insensitive', () {
      expect(vascularAccessIsArterial('arterial'), true);
      expect(vascularAccessIsArterial('ArterialSheath'), true);
      expect(VascularAccessEntry(type: 'UAC').isArterial, true);
      expect(vascularAccessIsArterial('pvc'), false);
    });

    test('venous types; io is neither venous nor arterial', () {
      expect(vascularAccessIsVenous('pvc'), true);
      expect(vascularAccessIsVenous('venousSheath'), true);
      expect(vascularAccessIsVenous('arterial'), false);
      expect(vascularAccessIsVenous('io'), false);
      expect(vascularAccessIsArterial('io'), false);
    });

    test('arterial and venous sets do not overlap', () {
      expect(kVascArterialTypes.intersection(kVascVenousTypes), isEmpty);
    });
  });

  group('VascularAccess entry validation (wie UnitTestVascularAccess.cs)', () {
    test('minimal and full entries are valid', () {
      expect(_valid(_entry('pvc', 'forearm')), true);
      expect(
        _valid(_entry('cvc', 'internalJugularVein', {
          'side': 'right',
          'size': '8,5',
          'sizeUnit': 'Fr',
          'lumens': '3',
          'functioningLumens': '2',
          'insertionDepth': '15',
          'placedAt': '2026-09-27T14:30:00',
          'catecholamines': true,
          'positionVerified': true,
        })),
        true,
      );
    });

    test('invalid type or location', () {
      expect(_valid(_entry(null, 'forearm')), false);
      expect(_valid(_entry('pvc', null)), false);
      expect(_valid(_entry('ecmo', 'femoralVein')), false);
      expect(_valid(_entry('pvc', 'internalJugularVein')), false);
      expect(_valid(_entry('arterial', 'femoralVein')), false);
    });

    test('type not offered by template', () {
      expect(_valid(_entry('io', 'proximalTibia'), {'pvc'}), false);
      expect(_valid(_entry('pvc', 'forearm'), {'pvc'}), true);
    });

    test('deprecated types stay valid', () {
      expect(_valid(_entry('legacy', 'forearm')), true);
    });

    test('side', () {
      expect(_valid(_entry('pvc', 'forearm', {'side': 'LEFT'})), true);
      expect(_valid(_entry('pvc', 'forearm', {'side': 'middle'})), false);
      expect(_valid(_entry('uvc', 'umbilicus', {'side': 'left'})), false);
      expect(_valid(_entry('io', 'sternum', {'side': 'right'})), false);
      expect(_valid(_entry('io', 'sternum')), true);
    });

    test('size and unit', () {
      bool size(String type, String location, String value, [String? unit]) =>
          _valid(_entry(type, location, {'size': value, 'sizeUnit': ?unit}));

      expect(size('pvc', 'forearm', '18'), true);
      expect(size('pvc', 'forearm', '18', 'G'), true);
      expect(size('pvc', 'forearm', '18', 'mm'), false);
      expect(size('arterial', 'radialArtery', '20'), false);
      expect(size('arterial', 'radialArtery', '20', 'G'), true);
      expect(size('arterial', 'femoralArtery', '4', 'Fr'), true);
      expect(size('picc', 'basilicVein', '1', 'Fr'), true);
      expect(size('picc', 'basilicVein', '28', 'G'), true);
      expect(size('io', 'proximalTibia', '25'), true);
      expect(size('port', 'chestWall', '20'), true);
      expect(size('uvc', 'umbilicus', '3,5'), true);
      expect(size('pvc', 'forearm', '18,5'), false);
      expect(size('cvc', 'femoralVein', '8,55', 'Fr'), false);
      expect(size('io', 'proximalTibia', '61'), false);
    });

    test('lumens', () {
      bool lumens(String type, String location, String? total, String? functioning) => _valid(_entry(type, location, {
            'lumens': ?total,
            'functioningLumens': ?functioning,
          }));

      expect(lumens('pvc', 'forearm', '1', null), false);
      expect(lumens('cvc', 'femoralVein', '5', null), true);
      expect(lumens('cvc', 'femoralVein', '0', null), false);
      expect(lumens('cvc', 'femoralVein', '10', null), false);
      expect(lumens('cvc', 'femoralVein', '3', '3'), true);
      expect(lumens('cvc', 'femoralVein', '3', '0'), true);
      expect(lumens('cvc', 'femoralVein', '3', '4'), false);
      expect(lumens('cvc', 'femoralVein', null, '2'), false);
    });

    test('insertion depth', () {
      expect(_valid(_entry('cvc', 'femoralVein', {'insertionDepth': '15'})), true);
      expect(_valid(_entry('cvc', 'femoralVein', {'insertionDepth': '81'})), false);
      expect(_valid(_entry('pvc', 'forearm', {'insertionDepth': '5'})), false);
    });

    test('flags', () {
      expect(_valid(_entry('arterial', 'radialArtery', {'ibp': true})), true);
      expect(_valid(_entry('arterial', 'radialArtery', {'catecholamines': true})), false);
      expect(_valid(_entry('arterial', 'radialArtery', {'catecholamines': false})), true);
      expect(_valid(_entry('pvc', 'forearm', {'removed': true, 'limitedAsepsis': true})), true);
      expect(_valid(_entry('pvc', 'forearm', {'removed': 'true'})), false);
    });

    test('strings only, no unknown keys, valid timestamp', () {
      expect(_valid(_entry('cvc', 'femoralVein', {'lumens': 3})), false);
      expect(_valid(_entry('pvc', 'forearm', {'color': 'red'})), false);
      expect(_valid(_entry('pvc', 'forearm', {'placedAt': 'gestern'})), false);
      expect(_valid(_entry('pvc', 'forearm', {'side': '', 'size': null})), true);
    });
  });

  group('VascularAccess entry serialization', () {
    test('strings, real booleans, unset values omitted', () {
      final entry = VascularAccessEntry(
        type: 'cvc',
        location: 'internalJugularVein',
        side: 'right',
        size: '8,5',
        sizeUnit: 'Fr',
        lumens: '3',
        placedAt: '2026-09-27T14:30:00',
        flags: {kVascFlagCatecholamines},
      );
      expect(jsonDecode(entry.toJsonString()), {
        'type': 'cvc',
        'location': 'internalJugularVein',
        'side': 'right',
        'size': '8,5',
        'sizeUnit': 'Fr',
        'lumens': '3',
        'placedAt': '2026-09-27T14:30:00',
        'catecholamines': true,
      });
      expect(_valid(entry.toJsonString()), true);
    });

    test('unit is only written together with a size', () {
      final entry = VascularAccessEntry(type: 'arterial', location: 'radialArtery', sizeUnit: 'G');
      expect(jsonDecode(entry.toJsonString()), {'type': 'arterial', 'location': 'radialArtery'});
    });
  });

  group('VascularAccess mandatory validation', () {
    test('empty value => not filled', () {
      final category = _category([]);
      expect(category.notFilledButMandatory, 1);
      expect(category.allMandatoryFilled, false);
    });

    test('valid entries => filled', () {
      final category = _category([_entry('pvc', 'forearm'), _entry('cvc', 'femoralVein', {'lumens': '3'})]);
      expect(category.notFilledButMandatory, 0);
      expect(category.allMandatoryFilled, true);
    });

    test('entry without location => not filled', () {
      final category = _category([_entry('pvc', 'forearm'), _entry('pvc', null)]);
      expect(category.notFilledButMandatory, 1);
    });

    test('type outside the template restriction => not filled', () {
      final category = _category([_entry('io', 'proximalTibia')], options: [vascularAccessTypeOption('pvc')]);
      expect(category.notFilledButMandatory, 1);
    });

    test('deactivated mandatory => empty allowed', () {
      final category = _category([], deactivateMandatory: true);
      expect(category.notFilledButMandatory, 0);
      expect(category.allMandatoryFilled, true);
    });
  });
}
