import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/components/address_book/address_take_over_button.dart';
import 'package:app/components/address_book/protocol_address.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/category_handler/personal_data.dart';
import 'package:app/components/field_handler/fields/personal_data_field.dart';
import 'package:app/components/insurance_card/insurance_card_scan_result.dart';
import 'package:app/components/insurance_card/insurance_card_scanner_page.dart';
import 'package:app/components/notifier/category_change_notifier.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/l10n/gen/app_localizations_de.dart';
import 'package:provider/provider.dart';

// Same rules as in the backend.
const _regexes = {
  'Gender': r'^[MW]$',
  'InsuranceIk': r'^\d{9}$',
  'InsuranceNumber': r'^[A-Z]\d{9}$',
};

String _opt(String type, [String name = '']) => jsonEncode({'Name': name, 'Type': type});

String _val(String type, String value) => jsonEncode({'Type': type, 'Value': value});

List<String> _types(List<String> options) => options.map(personalDataType).toList();

final _base = [
  _opt('Firstname', 'Vorname'),
  _opt('Lastname', 'Nachname'),
  _opt('Birthday', 'Geboren'),
  _opt('Gender', 'Geschlecht'),
];

final _withInsurance = personalDataSetInsurance(_base, true, names: {
  'InsuranceName': 'Krankenkasse',
  'InsuranceIk': 'IK',
  'InsuranceNumber': 'Versichertennummer',
  'SelfPayer': 'Selbstzahler',
});

final _addressNames = {'Street': 'Straße', 'HouseNumber': 'Nr.', 'ZipCode': 'PLZ', 'City': 'Ort'};

final _withAddress = personalDataSetAddress(_withInsurance, true, names: _addressNames);

Category _category(
  List<String> value,
  List<String> options, {
  bool deactivateMandatory = false,
  bool mandatoryDeactivatedByRuleset = false,
  bool hiddenByRuleset = false,
}) {
  return Category(
    name: 'c',
    comment: '',
    elements: [
      Field(
        id: 'f1',
        value: value,
        deactivateMandatory: deactivateMandatory,
        mandatoryDeactivatedByRuleset: mandatoryDeactivatedByRuleset,
        hiddenByRuleset: hiddenByRuleset,
        isMandatory: true,
        type: 'Personaldata',
        options: options,
      ),
    ],
  );
}

// Checks the mandatory status of the category.
void _expectMissing(Category category, bool missing) {
  expect(category.isMandatoryFieldMissing(category.elements.first), missing);
  expect(category.allMandatoryFieldsFilled(), !missing);
}

// Services with test data instead of storage and camera.
class _FakeServices extends PersonalDataServices {
  bool supported = true;
  InsuranceCardScanResult? scanResult;
  InsuranceCardScannerPage? openedPage;
  bool chipSupported = false;
  InsuranceCardScanResult? chipResult;
  int chipReads = 0;

  @override
  Future<Map<String, String>> loadRegexes() async => _regexes;

  @override
  bool get cardScanSupported => supported;

  @override
  Future<InsuranceCardScanResult?> scanCard(BuildContext context, InsuranceCardScannerPage page) async {
    openedPage = page;
    return scanResult;
  }

  @override
  bool get chipReadSupported => chipSupported;

  @override
  Future<InsuranceCardScanResult?> readChip(BuildContext context) async {
    chipReads++;
    return chipResult;
  }
}

late _FakeServices _services;

// Fill widget with the providers it reads.
Widget _fillable(PersonalDataFieldFillable field) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => MandatoryStatusNotifier()),
      Provider<PersonalDataServices>.value(value: _services),
    ],
    child: Builder(builder: (context) => field.buildFieldWidget(context, (_) {})),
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
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<PersonalDataFieldFillable> _pumpFillable(
  WidgetTester tester,
  List<String> options, {
  List<String> value = const [],
}) async {
  _bigScreen(tester);
  final field = PersonalDataFieldFillable(
    category: _category([], options),
    id: 'f1',
    name: 'Patient',
    mandatory: false,
    ableToDeactivateMandatory: false,
    options: options,
    value: List.of(value),
  );
  await tester.pumpWidget(_app(_fillable(field)));
  await tester.pump();
  return field;
}

void main() {
  setUp(() => _services = _FakeServices());

  group('Template editor: options', () {
    test('switch on appends the insurance options and SelfPayer behind the existing ones', () {
      expect(_types(_withInsurance), [
        'Firstname', 'Lastname', 'Birthday', 'Gender', 'InsuranceName', 'InsuranceIk', 'InsuranceNumber', 'SelfPayer',
      ]);
      expect(jsonDecode(_withInsurance[4])['Name'], 'Krankenkasse');
    });

    test('switch off removes all four, the other options stay unchanged', () {
      final renamed = personalDataRenameOption(_withInsurance, 0, 'Rufname');
      final off = personalDataSetInsurance(renamed, false);
      expect(_types(off), ['Firstname', 'Lastname', 'Birthday', 'Gender']);
      expect(off.first, renamed.first);
    });

    test('switching on twice does not duplicate the insurance options', () {
      final twice = personalDataSetInsurance(_withInsurance, true);
      expect(_types(twice).where((t) => t.startsWith('Insurance')).length, 3);
    });

    test('switch state comes from the options', () {
      expect(personalDataHasInsurance(_base), false);
      expect(personalDataHasInsurance(_withInsurance), true);
      expect(personalDataHasInsurance([_opt('Firstname'), _opt('InsuranceName')]), true);
    });

    test('renaming only changes Name, Type stays', () {
      final renamed = personalDataRenameOption(_withInsurance, 6, 'VersNr.');
      expect(jsonDecode(renamed[6]), {'Name': 'VersNr.', 'Type': 'InsuranceNumber'});
      expect(renamed.sublist(0, 6), _withInsurance.sublist(0, 6));
    });

    test('Gender is added to older templates before the insurance options, only once', () {
      final old = [_opt('Firstname'), _opt('Lastname'), _opt('Birthday'), _opt('InsuranceName'), _opt('InsuranceIk'), _opt('InsuranceNumber')];
      expect(_types(personalDataWithGender(old)), [
        'Firstname', 'Lastname', 'Birthday', 'Gender', 'InsuranceName', 'InsuranceIk', 'InsuranceNumber',
      ]);
      expect(_types(personalDataWithGender(_base)), _types(_base));
    });

    test('address switch inserts the four address options before the insurance options', () {
      expect(_types(_withAddress), [
        'Firstname', 'Lastname', 'Birthday', 'Gender', 'Street', 'HouseNumber', 'ZipCode', 'City',
        'InsuranceName', 'InsuranceIk', 'InsuranceNumber', 'SelfPayer',
      ]);
      expect(jsonDecode(_withAddress[4]), {'Name': 'Straße', 'Type': 'Street'});
      expect(_types(personalDataSetAddress(_base, true)).sublist(4), ['Street', 'HouseNumber', 'ZipCode', 'City']);
    });

    test('address switch off removes all four, twice on does not duplicate, state from the options', () {
      expect(personalDataSetAddress(_withAddress, false), _withInsurance);
      expect(personalDataSetAddress(_withAddress, true).length, _withAddress.length);
      expect(personalDataHasAddress(_withInsurance), false);
      expect(personalDataHasAddress(_withAddress), true);
      expect(personalDataHasAddress(personalDataSetInsurance(_withAddress, false)), true);
    });

    test('new field contains Gender by default', () {
      final field = PersonalDataFieldTemplate(name: 'P', id: 'p1');
      expect(_types(field.options), ['Firstname', 'Lastname', 'Birthday', 'Gender']);
    });
  });

  group('Template editor: widget', () {
    testWidgets('switch adds/removes the insurance options, state recognized on load', (tester) async {
      _bigScreen(tester);
      final field = PersonalDataFieldTemplate(name: 'P', id: 'p1', options: [_opt('Firstname'), _opt('Lastname'), _opt('Birthday')]);
      await tester.pumpWidget(_app(Builder(builder: field.buildExtraFields)));

      expect(_types(field.options), ['Firstname', 'Lastname', 'Birthday', 'Gender']);
      expect(jsonDecode(field.options[3])['Name'], 'Geschlecht');

      final switchFinder = find.byKey(const ValueKey('personalDataInsuranceSwitch'));
      expect(tester.widget<SwitchListTile>(switchFinder).value, false);

      await tester.tap(switchFinder);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(switchFinder).value, true);
      expect(_types(field.options).sublist(4), ['InsuranceName', 'InsuranceIk', 'InsuranceNumber', 'SelfPayer']);
      expect(jsonDecode(field.options[7])['Name'], 'Selbstzahler');
      expect(jsonDecode(field.options[4])['Name'], 'Krankenkasse');
      expect(jsonDecode(field.options[6])['Name'], 'Versichertennummer');
      expect(find.text('Versichertennummer'), findsWidgets);

      await tester.enterText(
        find.descendant(of: find.byKey(const ValueKey('personalDataOption_InsuranceIk')), matching: find.byType(TextFormField)),
        'IK-Nr.',
      );
      expect(jsonDecode(field.options[5]), {'Name': 'IK-Nr.', 'Type': 'InsuranceIk'});

      await tester.tap(switchFinder);
      await tester.pumpAndSettle();
      expect(_types(field.options), ['Firstname', 'Lastname', 'Birthday', 'Gender']);
      expect(find.text('Versichertennummer'), findsNothing);
    });

    testWidgets('switch is on when the loaded template contains InsuranceName', (tester) async {
      _bigScreen(tester);
      final field = PersonalDataFieldTemplate(name: 'P', id: 'p1', options: _withInsurance);
      await tester.pumpWidget(_app(Builder(builder: field.buildExtraFields)));
      expect(tester.widget<SwitchListTile>(find.byKey(const ValueKey('personalDataInsuranceSwitch'))).value, true);
      expect(field.options, _withInsurance);
    });

    testWidgets('address switch adds/removes the address options with default names', (tester) async {
      _bigScreen(tester);
      final field = PersonalDataFieldTemplate(name: 'P', id: 'p1', options: _withInsurance);
      await tester.pumpWidget(_app(Builder(builder: field.buildExtraFields)));

      final switchFinder = find.byKey(const ValueKey('personalDataAddressSwitch'));
      expect(tester.widget<SwitchListTile>(switchFinder).value, false);

      await tester.tap(switchFinder);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(switchFinder).value, true);
      expect(_types(field.options).sublist(4, 8), ['Street', 'HouseNumber', 'ZipCode', 'City']);
      expect(jsonDecode(field.options[5])['Name'], AppLocalizationsDe().protocolTemplateFieldsNumber);
      expect(jsonDecode(field.options[4])['Name'], AppLocalizationsDe().protocolTemplateFieldsStreet);
      expect(find.byKey(const ValueKey('personalDataOption_City')), findsOneWidget);

      await tester.tap(switchFinder);
      await tester.pumpAndSettle();
      expect(field.options, _withInsurance);
    });
  });

  group('Protocol values', () {
    test('one value per option in template order, name from the option', () {
      final values = personalDataValuesFromOptions(_withInsurance, [
        _val('InsuranceNumber', 'A123456780'),
        jsonEncode({'Name': 'alter Name', 'Type': 'Firstname', 'Value': 'Max'}),
        '',
      ]);
      expect(values.map((v) => jsonDecode(v)['Type']).toList(), _types(_withInsurance));
      expect(jsonDecode(values[0]), {'Name': 'Vorname', 'Type': 'Firstname', 'Value': 'Max'});
      expect(jsonDecode(values[1])['Value'], '');
      expect(jsonDecode(values[6])['Value'], 'A123456780');
    });

    test('without insurance switch no insurance values', () {
      final values = personalDataValuesFromOptions(_base, []);
      expect(values.length, 4);
      expect(values.every((v) => jsonDecode(v)['Value'] == ''), true);
    });

    testWidgets('fill mode: insurance fields only with the switch, gender stored as M/W', (tester) async {
      final field = await _pumpFillable(tester, _base);

      expect(find.text('Krankenkasse'), findsNothing);
      expect(field.value.map((v) => jsonDecode(v)['Type']).toList(), ['Firstname', 'Lastname', 'Birthday', 'Gender']);

      await tester.tap(find.text('W'));
      await tester.pump();
      expect(jsonDecode(field.value[3]), {'Name': 'Geschlecht', 'Type': 'Gender', 'Value': 'W'});

      await tester.tap(find.text('M'));
      await tester.pump();
      expect(jsonDecode(field.value[3])['Value'], 'M');

      await tester.tap(find.text('M'));
      await tester.pump();
      expect(jsonDecode(field.value[3])['Value'], '');
    });

    testWidgets('fill mode: birthday and gender in one row, without gender label and placeholder text', (tester) async {
      final field = await _pumpFillable(tester, _base);
      final birthday = find.byKey(const ValueKey('personalDataBirthday'));
      final gender = find.byType(SegmentedButton<String>);

      expect(tester.getCenter(birthday).dy, moreOrLessEquals(tester.getCenter(gender).dy, epsilon: 1));
      expect(tester.getTopLeft(birthday).dx, lessThan(tester.getTopLeft(gender).dx));
      expect(find.text('Geschlecht'), findsNothing);
      expect(find.textContaining(AppLocalizationsDe().protocolFillableFieldBirthdatePlaceholder), findsNothing);
      expect(find.text('Geboren'), findsOneWidget);

      await tester.tap(birthday);
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.enterText(find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextField)), '23.05.1990');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(jsonDecode(field.value[2])['Value'], '1990-05-23');
      expect(find.text('23.05.1990'), findsOneWidget);
    });

    testWidgets('fill mode: address entered manually, street/house number and zip code/city in one row each', (tester) async {
      final field = await _pumpFillable(tester, _withAddress);
      final street = find.widgetWithText(TextFormField, 'Straße');
      final houseNumber = find.widgetWithText(TextFormField, 'Nr.');
      final zipCode = find.widgetWithText(TextFormField, 'PLZ');
      final city = find.widgetWithText(TextFormField, 'Ort');
      expect(street, findsOneWidget);

      expect(tester.getCenter(zipCode).dy, moreOrLessEquals(tester.getCenter(city).dy, epsilon: 1));
      expect(tester.getTopLeft(zipCode).dx, lessThan(tester.getTopLeft(city).dx));
      expect(tester.getCenter(street).dy, moreOrLessEquals(tester.getCenter(houseNumber).dy, epsilon: 1));
      expect(tester.getSize(street).width, greaterThan(tester.getSize(houseNumber).width));
      expect(tester.getCenter(street).dy, lessThan(tester.getCenter(zipCode).dy));

      await tester.enterText(street, 'Hauptstr. ');
      await tester.enterText(houseNumber, '1a');
      await tester.enterText(zipCode, '73430');
      await tester.enterText(city, 'Aalen');
      await tester.pump();
      final values = personalDataValuesByType(field.value);
      expect([values['Street'], values['HouseNumber'], values['ZipCode'], values['City']], ['Hauptstr.', '1a', '73430', 'Aalen']);
      expect(jsonDecode(field.value[4]), {'Name': 'Straße', 'Type': 'Street', 'Value': 'Hauptstr.'});
    });

    testWidgets('fill mode: no address fields without the address switch', (tester) async {
      await _pumpFillable(tester, _withInsurance);
      expect(find.widgetWithText(TextFormField, 'Straße'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'PLZ'), findsNothing);
    });

    testWidgets('fill mode: IK and insurance number appear once the insurance name is filled in', (tester) async {
      final field = await _pumpFillable(tester, _withInsurance);
      expect(find.widgetWithText(TextFormField, 'Krankenkasse'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'IK'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'Versichertennummer'), findsNothing);

      await tester.enterText(find.widgetWithText(TextFormField, 'Krankenkasse'), 'AOK');
      await tester.pump();
      expect(find.widgetWithText(TextFormField, 'IK'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Versichertennummer'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextFormField, 'AOK'), ' ');
      await tester.pump();
      expect(find.widgetWithText(TextFormField, 'IK'), findsNothing);
      expect(jsonDecode(field.value[4])['Value'], '');
    });

    testWidgets('fill mode: stored IK or insurance number stays visible without insurance name', (tester) async {
      await _pumpFillable(tester, _withInsurance, value: [_val('InsuranceIk', '108777600')]);
      expect(find.widgetWithText(TextFormField, '108777600'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Versichertennummer'), findsOneWidget);
    });

    testWidgets('fill mode: IK keeps digits only, insurance number upper case', (tester) async {
      final field = await _pumpFillable(tester, _withInsurance);

      expect(find.text('Krankenkasse'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextFormField, 'Krankenkasse'), 'AOK');
      await tester.pump();
      await tester.enterText(find.widgetWithText(TextFormField, 'IK'), '108 77a7 600');
      await tester.enterText(find.widgetWithText(TextFormField, 'Versichertennummer'), 'a 123456780');
      await tester.pump();

      expect(jsonDecode(field.value[5])['Value'], '108777600');
      expect(jsonDecode(field.value[6])['Value'], 'A123456780');
      expect(find.text(AppLocalizationsDe().protocolRegexNotMatchedError), findsNothing);
    });

    testWidgets('fill mode: invalid format shown at the field, empty field not checked', (tester) async {
      await _pumpFillable(tester, _withInsurance);
      final error = AppLocalizationsDe().protocolRegexNotMatchedError;
      expect(find.text(error), findsNothing);

      await tester.enterText(find.widgetWithText(TextFormField, 'Krankenkasse'), 'AOK');
      await tester.pump();
      await tester.enterText(find.widgetWithText(TextFormField, 'IK'), '12345');
      await tester.pump();
      expect(find.text(error), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextFormField, 'IK'), '');
      await tester.pump();
      expect(find.text(error), findsNothing);
    });

    testWidgets('fill mode: stored gender other than M/W is flagged', (tester) async {
      _bigScreen(tester);
      final field = PersonalDataFieldFillable(
        category: _category([], _base),
        id: 'f1',
        name: 'Patient',
        mandatory: false,
        ableToDeactivateMandatory: false,
        options: _base,
        value: [_val('Gender', 'D')],
      );
      await tester.pumpWidget(_app(_fillable(field)));
      await tester.pump();
      expect(find.textContaining(AppLocalizationsDe().protocolRegexNotMatchedError), findsOneWidget);
    });
  });

  group('Card scan', () {
    const scan = InsuranceCardScanResult(
      lastname: 'Mustermann',
      firstname: 'Max',
      birthday: '1990-05-23',
      insuranceNumber: 'A123456780',
      insuranceIk: '108310400',
      insuranceName: 'AOK BY',
    );
    final scanButton = find.byKey(const ValueKey('personalDataScanCard'));

    setUp(() => _services.scanResult = scan);

    Map<String, String> values(PersonalDataFieldFillable field) => personalDataValuesByType(field.value);

    testWidgets('button only with the insurance switch and on supported devices', (tester) async {
      await _pumpFillable(tester, _base);
      expect(scanButton, findsNothing);

      await _pumpFillable(tester, _withInsurance);
      expect(scanButton, findsOneWidget);

      _services.supported = false;
      await _pumpFillable(tester, _withInsurance);
      expect(scanButton, findsNothing);
    });

    testWidgets('template without gender: button still shown', (tester) async {
      final withoutGender = _withInsurance.where((o) => personalDataType(o) != 'Gender').toList();
      await _pumpFillable(tester, withoutGender);
      expect(scanButton, findsOneWidget);
    });

    testWidgets('empty field: values applied without asking, labels and fields passed to the scanner', (tester) async {
      final field = await _pumpFillable(tester, _withInsurance);
      await tester.tap(scanButton);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(values(field), {
        'Firstname': 'Max',
        'Lastname': 'Mustermann',
        'Birthday': '1990-05-23',
        'Gender': '',
        'InsuranceName': 'AOK BY',
        'InsuranceIk': '108310400',
        'InsuranceNumber': 'A123456780',
        'SelfPayer': 'false',
      });
      expect(find.widgetWithText(TextFormField, 'Mustermann'), findsOneWidget);
      expect(find.text('23.05.1990'), findsOneWidget);
      expect(_services.openedPage!.labels['Lastname'], 'Nachname');
      expect(_services.openedPage!.requiredFields, kInsuranceCardRequiredFields);
    });

    testWidgets('printed card scan keeps the manually entered address', (tester) async {
      final field = await _pumpFillable(tester, _withAddress, value: [_val('Street', 'Hauptstr. 1'), _val('City', 'Aalen')]);
      await tester.tap(scanButton);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(values(field)['Street'], 'Hauptstr. 1');
      expect(values(field)['City'], 'Aalen');
      expect(values(field)['InsuranceName'], 'AOK BY');
    });

    testWidgets('chip result fills the address when the template offers it', (tester) async {
      _services.scanResult = const InsuranceCardScanResult(
        lastname: 'Mustermann', street: 'Langensalzaer Str.', houseNumber: '25', zipCode: '99974', city: 'Mühlhausen');
      final withAddress = await _pumpFillable(tester, _withAddress);
      await tester.tap(scanButton);
      await tester.pumpAndSettle();
      expect(values(withAddress)['Street'], 'Langensalzaer Str.');
      expect(values(withAddress)['HouseNumber'], '25');
      expect(values(withAddress)['ZipCode'], '99974');
      expect(values(withAddress)['City'], 'Mühlhausen');

      final withoutAddress = await _pumpFillable(tester, _withInsurance);
      await tester.tap(scanButton);
      await tester.pumpAndSettle();
      expect(values(withoutAddress).containsKey('Street'), false);
    });

    group('camera or card reader', () {
      const chip = InsuranceCardScanResult(
        lastname: 'Mühlenstein',
        firstname: 'Helmut',
        gender: 'M',
        street: 'Langensalzaer Str.',
        houseNumber: '25',
        zipCode: '99974',
        city: 'Mühlhausen',
        insuranceName: 'IKK classic',
      );
      final cameraOption = find.byKey(const ValueKey('insuranceCardSourceCamera'));
      final readerOption = find.byKey(const ValueKey('insuranceCardSourceReader'));

      setUp(() {
        _services.chipSupported = true;
        _services.chipResult = chip;
      });

      testWidgets('both available: choice, card reader fills the chip values incl. address', (tester) async {
        final field = await _pumpFillable(tester, _withAddress);
        await tester.tap(scanButton);
        await tester.pumpAndSettle();
        expect(cameraOption, findsOneWidget);
        expect(readerOption, findsOneWidget);

        await tester.tap(readerOption);
        await tester.pumpAndSettle();
        expect(_services.chipReads, 1);
        expect(_services.openedPage, isNull);
        expect(values(field), containsPair('Street', 'Langensalzaer Str.'));
        expect(values(field), containsPair('HouseNumber', '25'));
        expect(values(field), containsPair('City', 'Mühlhausen'));
        expect(values(field), containsPair('Gender', 'M'));
        expect(values(field), containsPair('InsuranceName', 'IKK classic'));
      });

      testWidgets('both available: camera opens the scanner', (tester) async {
        final field = await _pumpFillable(tester, _withInsurance);
        await tester.tap(scanButton);
        await tester.pumpAndSettle();
        await tester.tap(cameraOption);
        await tester.pumpAndSettle();
        expect(_services.openedPage, isNotNull);
        expect(_services.chipReads, 0);
        expect(values(field)['InsuranceName'], 'AOK BY');
      });

      testWidgets('choice dismissed: nothing happens', (tester) async {
        final field = await _pumpFillable(tester, _withInsurance);
        await tester.tap(scanButton);
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(_services.openedPage, isNull);
        expect(_services.chipReads, 0);
        expect(values(field)['Lastname'], '');
      });

      testWidgets('only the card reader available: no choice, reader directly', (tester) async {
        _services.supported = false;
        final field = await _pumpFillable(tester, _withInsurance);
        expect(scanButton, findsOneWidget);
        await tester.tap(scanButton);
        await tester.pumpAndSettle();
        expect(readerOption, findsNothing);
        expect(_services.chipReads, 1);
        expect(values(field)['Lastname'], 'Mühlenstein');
      });

      testWidgets('reader cancelled: nothing changes', (tester) async {
        _services.chipResult = null;
        final field = await _pumpFillable(tester, _withInsurance);
        await tester.tap(scanButton);
        await tester.pumpAndSettle();
        await tester.tap(readerOption);
        await tester.pumpAndSettle();
        expect(values(field)['Lastname'], '');
      });
    });

    testWidgets('only fields the template offers are filled and awaited', (tester) async {
      final withoutBirthday = _withInsurance.where((o) => personalDataType(o) != 'Birthday').toList();
      final field = await _pumpFillable(tester, withoutBirthday);
      await tester.tap(scanButton);
      await tester.pumpAndSettle();

      expect(values(field).containsKey('Birthday'), false);
      expect(values(field)['Lastname'], 'Mustermann');
      expect(_services.openedPage!.requiredFields.contains(InsuranceCardField.birthday), false);
    });

    testWidgets('filled values: asks before overwriting, cancel keeps everything', (tester) async {
      final field = await _pumpFillable(tester, _withInsurance, value: [_val('Lastname', 'Musterfrau')]);
      await tester.tap(scanButton);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text(AppLocalizationsDe().insuranceCardOverwriteBody('Nachname')), findsOneWidget);

      await tester.tap(find.text(AppLocalizationsDe().cancel));
      await tester.pumpAndSettle();
      expect(values(field)['Lastname'], 'Musterfrau');
      expect(values(field)['Firstname'], '');
    });

    testWidgets('filled values: "only empty fields" keeps them, fills the rest', (tester) async {
      final field = await _pumpFillable(tester, _withInsurance, value: [_val('Lastname', 'Musterfrau')]);
      await tester.tap(scanButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppLocalizationsDe().insuranceCardOverwriteOnlyEmpty));
      await tester.pumpAndSettle();

      expect(values(field)['Lastname'], 'Musterfrau');
      expect(values(field)['Firstname'], 'Max');
      expect(values(field)['InsuranceIk'], '108310400');
    });

    testWidgets('filled values: overwrite replaces them', (tester) async {
      final field = await _pumpFillable(tester, _withInsurance, value: [_val('Lastname', 'Musterfrau')]);
      await tester.tap(scanButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppLocalizationsDe().insuranceCardOverwriteAll));
      await tester.pumpAndSettle();

      expect(values(field)['Lastname'], 'Mustermann');
      expect(find.widgetWithText(TextFormField, 'Musterfrau'), findsNothing);
    });

    testWidgets('same value already filled: no question', (tester) async {
      await _pumpFillable(tester, _withInsurance, value: [_val('Lastname', 'Mustermann')]);
      await tester.tap(scanButton);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('scan cancelled: nothing changes', (tester) async {
      _services.scanResult = null;
      final field = await _pumpFillable(tester, _withInsurance);
      await tester.tap(scanButton);
      await tester.pumpAndSettle();
      expect((values(field)..remove('SelfPayer')).values, everyElement(isEmpty));
      expect(values(field)['SelfPayer'], 'false');
    });
  });

  group('Format check', () {
    test('Gender only M or W', () {
      expect(personalDataValueValid('Gender', 'M', _regexes), true);
      expect(personalDataValueValid('Gender', 'W', _regexes), true);
      for (final invalid in ['D', 'U', 'm', 'Männlich', 'MW']) {
        expect(personalDataValueValid('Gender', invalid, _regexes), false, reason: invalid);
      }
    });

    test('IK exactly 9 digits', () {
      expect(personalDataValueValid('InsuranceIk', '108777600', _regexes), true);
      for (final invalid in ['10877760', '1087776001', '10877760a', '108 77760']) {
        expect(personalDataValueValid('InsuranceIk', invalid, _regexes), false, reason: invalid);
      }
    });

    test('insurance number: one capital letter and 9 digits', () {
      expect(personalDataValueValid('InsuranceNumber', 'A123456780', _regexes), true);
      for (final invalid in ['a123456780', 'A12345678', 'A1234567801', '1234567890', 'AB23456780']) {
        expect(personalDataValueValid('InsuranceNumber', invalid, _regexes), false, reason: invalid);
      }
    });

    test('empty values, free text and missing regex entries are not checked', () {
      expect(personalDataValueValid('InsuranceIk', '', _regexes), true);
      expect(personalDataValueValid('InsuranceName', 'irgendein Kürzel', _regexes), true);
      expect(personalDataValueValid('Firstname', '123', _regexes), true);
      expect(personalDataValueValid('InsuranceIk', 'abc', const {}), true);
    });

    test('input normalization', () {
      expect(normalizeInsuranceIk(' 108 777-600 '), '108777600');
      expect(normalizeInsuranceNumber(' a 123 456 780'), 'A123456780');
    });
  });

  group('Mandatory rule', () {
    test('first and last name required, birthday and gender optional', () {
      _expectMissing(_category([_val('Firstname', 'Max'), _val('Lastname', 'Mustermann')], _base), false);
      _expectMissing(_category([_val('Firstname', 'Max'), _val('Birthday', '1990-05-23'), _val('Gender', 'M')], _base), true);
      _expectMissing(_category([_val('Lastname', 'Mustermann'), _val('Birthday', '1990-05-23'), _val('Gender', 'M')], _base), true);
    });

    test('whitespace only does not count as filled', () {
      _expectMissing(_category([_val('Firstname', ' '), _val('Lastname', 'Mustermann')], _base), true);
    });

    test('with insurance switch InsuranceName is required as well, IK and number optional', () {
      final names = [_val('Firstname', 'Max'), _val('Lastname', 'Mustermann')];
      _expectMissing(_category(names, _withInsurance), true);
      _expectMissing(_category([...names, _val('InsuranceIk', '108777600'), _val('InsuranceNumber', 'A123456780')], _withInsurance), true);
      _expectMissing(_category([...names, _val('InsuranceName', 'AOK BY')], _withInsurance), false);
    });

    test('only the name types the template contains are required', () {
      final options = [_opt('Lastname'), _opt('Birthday'), _opt('Gender')];
      _expectMissing(_category([_val('Lastname', 'Mustermann')], options), false);
      _expectMissing(_category([_val('Gender', 'W')], options), true);
    });

    test('without first name, last name and insurance any filled value is enough', () {
      final options = [_opt('Birthday'), _opt('Gender')];
      _expectMissing(_category([_val('Gender', 'W')], options), false);
      _expectMissing(_category([_val('Birthday', ''), _val('Gender', '')], options), true);
      _expectMissing(_category([], options), true);
    });

    test('empty mandatory field is not missing when mandatory is off', () {
      _expectMissing(_category([], _withInsurance, deactivateMandatory: true), false);
      _expectMissing(_category([], _withInsurance, mandatoryDeactivatedByRuleset: true), false);
      _expectMissing(_category([], _withInsurance, hiddenByRuleset: true), false);
    });

    test('field without Mandatory is never missing', () {
      final category = Category(name: 'c', comment: '', elements: [
        Field(id: 'f1', value: [], deactivateMandatory: false, isMandatory: false, type: 'Personaldata', options: _base),
      ]);
      _expectMissing(category, false);
    });

    test('self-payer: insurance name not required, first and last name still are', () {
      final names = [_val('Firstname', 'Max'), _val('Lastname', 'Mustermann')];
      _expectMissing(_category([...names, _val('SelfPayer', 'true')], _withInsurance), false);
      _expectMissing(_category([...names, _val('SelfPayer', 'false')], _withInsurance), true);
      _expectMissing(_category([_val('Firstname', 'Max'), _val('SelfPayer', 'true')], _withInsurance), true);
    });
  });

  group('SelfPayer', () {
    final selfPayerSwitch = find.byKey(const ValueKey('personalDataSelfPayer'));
    final insuranceName = find.widgetWithText(TextFormField, 'Krankenkasse');

    Map<String, String> values(PersonalDataFieldFillable field) => personalDataValuesByType(field.value);

    test('one value per option, sent as string "false" without interaction', () {
      String selfPayerOf(List<String> stored) =>
          personalDataValuesByType(personalDataValuesFromOptions(_withInsurance, stored))['SelfPayer']!;
      expect(personalDataValuesFromOptions(_withInsurance, []).length, _withInsurance.length);
      expect(selfPayerOf([]), 'false');
      expect(selfPayerOf([_val('SelfPayer', 'true')]), 'true');
      expect(selfPayerOf([_val('SelfPayer', 'yes')]), 'false');
    });

    testWidgets('switch in the insurance name row; checked hides and clears only the insurance fields', (tester) async {
      final field = await _pumpFillable(tester, _withInsurance, value: [
        _val('Firstname', 'Max'),
        _val('InsuranceName', 'AOK BY'),
        _val('InsuranceIk', '108310400'),
        _val('InsuranceNumber', 'A123456780'),
      ]);
      final block = find.ancestor(of: selfPayerSwitch, matching: find.byType(MergeSemantics)).first;
      expect(tester.getCenter(block).dy, moreOrLessEquals(tester.getCenter(insuranceName).dy, epsilon: 1));
      expect(tester.widget<Switch>(selfPayerSwitch).value, false);
      expect(values(field)['SelfPayer'], 'false');

      await tester.tap(selfPayerSwitch);
      await tester.pump();
      expect(tester.widget<Switch>(selfPayerSwitch).value, true);
      expect(insuranceName, findsNothing);
      expect(find.widgetWithText(TextFormField, 'IK'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'Versichertennummer'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'Max'), findsOneWidget);
      expect(values(field), containsPair('SelfPayer', 'true'));
      expect(values(field), containsPair('Firstname', 'Max'));
      for (final type in kPersonalInsuranceTypes) {
        expect(values(field)[type], '');
      }

      await tester.tap(selfPayerSwitch);
      await tester.pump();
      expect(values(field)['SelfPayer'], 'false');
      expect(tester.widget<TextFormField>(insuranceName).controller!.text, '');
      expect(find.widgetWithText(TextFormField, 'IK'), findsNothing);
    });

    testWidgets('fixed short label instead of the template name, stacked next to the text field', (tester) async {
      final renamed = personalDataRenameOption(_withInsurance, 7, 'Patient zahlt selbst');
      await _pumpFillable(tester, renamed);
      tester.view.physicalSize = const Size(360, 2000);
      await tester.pump();

      expect(find.text('Selbstzahler'), findsOneWidget);
      expect(find.text('Patient zahlt selbst'), findsNothing);
      final block = find.ancestor(of: selfPayerSwitch, matching: find.byType(MergeSemantics)).first;
      expect(tester.getCenter(block).dy, moreOrLessEquals(tester.getCenter(insuranceName).dy, epsilon: 1));
      expect(tester.getSize(block).height, lessThanOrEqualTo(tester.getSize(insuranceName).height));
    });

    testWidgets('stored "true": insurance fields hidden right away', (tester) async {
      await _pumpFillable(tester, _withInsurance, value: [_val('SelfPayer', 'true')]);
      expect(tester.widget<Switch>(selfPayerSwitch).value, true);
      expect(insuranceName, findsNothing);
    });

    testWidgets('template without SelfPayer: no switch, insurance as before', (tester) async {
      final withoutSelfPayer = _withInsurance.where((o) => personalDataType(o) != 'SelfPayer').toList();
      final field = await _pumpFillable(tester, withoutSelfPayer);
      expect(selfPayerSwitch, findsNothing);
      expect(insuranceName, findsOneWidget);
      expect(values(field).containsKey('SelfPayer'), false);
    });

    testWidgets('card scan with insurance data unchecks self-payer', (tester) async {
      _services.scanResult = const InsuranceCardScanResult(lastname: 'Mustermann', insuranceName: 'AOK BY');
      final field = await _pumpFillable(tester, _withInsurance, value: [_val('SelfPayer', 'true')]);
      await tester.tap(find.byKey(const ValueKey('personalDataScanCard')));
      await tester.pumpAndSettle();
      expect(values(field)['SelfPayer'], 'false');
      expect(values(field)['InsuranceName'], 'AOK BY');
      expect(find.widgetWithText(TextFormField, 'AOK BY'), findsOneWidget);
    });

    testWidgets('read view: Ja/Nein, insurance rows only without self-payer', (tester) async {
      Future<void> pumpReadable(String selfPayer) async {
        final field = PersonalDataFieldReadable(
          category: _category([], _withInsurance),
          id: 'f1',
          name: 'Patient',
          mandatory: false,
          deactivateMandatory: false,
          mandatoryDeactivatedByRuleset: false,
          options: _withInsurance,
          value: personalDataValuesFromOptions(_withInsurance, [
            _val('Lastname', 'Mustermann'),
            _val('InsuranceName', 'AOK BY'),
            _val('SelfPayer', selfPayer),
          ]),
        );
        await tester.pumpWidget(_app(ChangeNotifierProvider(
          create: (_) => MandatoryStatusNotifier(),
          child: Builder(builder: field.buildFieldWidget),
        )));
      }

      await pumpReadable('true');
      expect(find.text('Selbstzahler'), findsOneWidget);
      expect(find.text('Ja'), findsOneWidget);
      expect(find.text('Krankenkasse'), findsNothing);
      expect(find.text('Versichertennummer'), findsNothing);
      expect(find.text('Mustermann'), findsOneWidget);

      await pumpReadable('false');
      expect(find.text('Nein'), findsOneWidget);
      expect(find.text('AOK BY'), findsOneWidget);
      expect(find.text('Versichertennummer'), findsOneWidget);
    });
  });

  group('Adresse übernehmen', () {
    const einsatzort = ProtocolAddressSource(
      fieldId: 'e1',
      label: 'Einsatzort',
      address: PickedAddress(street: 'Bahnhofstr.', houseNumber: '3', addition: 'Hinterhaus', zipCode: '79098', city: 'Freiburg', country: 'DE'),
    );

    setUp(() => AddressTakeOverButton.loadAddressBook = () async => const []);

    Future<PersonalDataFieldFillable> pump(WidgetTester tester, List<String> options, {List<String> value = const []}) async {
      _bigScreen(tester);
      final field = PersonalDataFieldFillable(
        category: _category([], options),
        id: 'f1',
        name: 'Patient',
        mandatory: false,
        ableToDeactivateMandatory: false,
        options: options,
        value: List.of(value),
      );
      await tester.pumpWidget(_app(ProtocolAddressScope(sources: (_) => const [einsatzort], child: _fillable(field))));
      await tester.pump();
      return field;
    }

    Map<String, String> byType(List<String> values) => {
          for (final v in values.map((v) => json.decode(v) as Map<String, dynamic>))
            v['Type'] as String: (v['Value'] ?? '') as String,
        };

    testWidgets('mit Adresse im Template steht der Button ganz oben in der Karte', (tester) async {
      await pump(tester, _withAddress);

      final button = find.text('Adresse übernehmen');
      expect(button, findsOneWidget);
      expect(tester.getTopLeft(button).dy, lessThan(tester.getTopLeft(find.byType(TextFormField).first).dy));
    });

    testWidgets('ohne Pflicht-Schalter steht der Button links in einer Zeile mit „Karte einscannen“', (tester) async {
      await pump(tester, _withAddress);

      final takeOver = find.text('Adresse übernehmen');
      final scan = find.byKey(const ValueKey('personalDataScanCard'));
      expect(tester.getCenter(takeOver).dy, moreOrLessEquals(tester.getCenter(scan).dy, epsilon: 1));
      expect(tester.getTopLeft(takeOver).dx, lessThan(tester.getTopLeft(scan).dx));
    });

    testWidgets('ohne Adresse im Template gibt es keinen Button', (tester) async {
      await pump(tester, _withInsurance);
      expect(find.text('Adresse übernehmen'), findsNothing);
    });

    testWidgets('übernimmt Straße, Nr., PLZ und Ort; Name bleibt unverändert', (tester) async {
      final field = await pump(tester, _withAddress);
      await tester.enterText(find.widgetWithText(TextFormField, 'Vorname'), 'Max');
      await tester.pump();

      await tester.tap(find.text('Adresse übernehmen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Einsatzort'));
      await tester.pumpAndSettle();

      final values = byType(field.value);
      expect(values[kPersonalStreet], 'Bahnhofstr.');
      expect(values[kPersonalHouseNumber], '3');
      expect(values[kPersonalZipCode], '79098');
      expect(values[kPersonalCity], 'Freiburg');
      expect(values[kPersonalFirstname], 'Max');
      expect(find.widgetWithText(TextFormField, 'Bahnhofstr.'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Freiburg'), findsOneWidget);
    });
  });
}
