import 'dart:convert';

import 'package:app/components/insurance_card/egk_chip_data.dart';
import 'package:app/components/insurance_card/egk_chip_read_dialog.dart';
import 'package:app/components/insurance_card/egk_chip_reader.dart';
import 'package:app/components/insurance_card/insurance_card_scan_result.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/l10n/gen/app_localizations_de.dart';
import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Sample data of a test card.
const _pd = '''<?xml version="1.0" encoding="ISO-8859-15" standalone="yes"?>
<vsda:UC_PersoenlicheVersichertendatenXML CDM_VERSION="5.2.0" xmlns:vsda="http://ws.gematik.de/fa/vsdm/vsd/v5.2">
  <vsda:Versicherter>
    <vsda:Versicherten_ID>X110414620</vsda:Versicherten_ID>
    <vsda:Person>
      <vsda:Geburtsdatum>19840113</vsda:Geburtsdatum>
      <vsda:Vorname>Helmut Sébastian</vsda:Vorname>
      <vsda:Nachname>Mühlenstein</vsda:Nachname>
      <vsda:Geschlecht>M</vsda:Geschlecht>
      <vsda:Vorsatzwort>von</vsda:Vorsatzwort>
      <vsda:Namenszusatz>Freiherr</vsda:Namenszusatz>
      <vsda:StrassenAdresse>
        <vsda:Postleitzahl>99974</vsda:Postleitzahl>
        <vsda:Ort>Mühlhausen</vsda:Ort>
        <vsda:Land><vsda:Wohnsitzlaendercode>D</vsda:Wohnsitzlaendercode></vsda:Land>
        <vsda:Strasse>Langensalzaer Str.</vsda:Strasse>
        <vsda:Hausnummer>25</vsda:Hausnummer>
      </vsda:StrassenAdresse>
    </vsda:Person>
  </vsda:Versicherter>
</vsda:UC_PersoenlicheVersichertendatenXML>''';

const _vd = '''<?xml version="1.0" encoding="ISO-8859-15" standalone="yes"?>
<vsdv:UC_AllgemeineVersicherungsdatenXML CDM_VERSION="5.2.0" xmlns:vsdv="http://ws.gematik.de/fa/vsdm/vsd/v5.2">
  <vsdv:Versicherter>
    <vsdv:Versicherungsschutz>
      <vsdv:Beginn>20170309</vsdv:Beginn>
      <vsdv:Kostentraeger>
        <vsdv:Kostentraegerkennung>107202793</vsdv:Kostentraegerkennung>
        <vsdv:Kostentraegerlaendercode>D</vsdv:Kostentraegerlaendercode>
        <vsdv:Name>IKK classic</vsdv:Name>
        <vsdv:AbrechnenderKostentraeger>
          <vsdv:Kostentraegerkennung>109999999</vsdv:Kostentraegerkennung>
          <vsdv:Kostentraegerlaendercode>D</vsdv:Kostentraegerlaendercode>
          <vsdv:Name>Abrechnungsstelle</vsdv:Name>
        </vsdv:AbrechnenderKostentraeger>
      </vsdv:Kostentraeger>
    </vsdv:Versicherungsschutz>
  </vsdv:Versicherter>
</vsdv:UC_AllgemeineVersicherungsdatenXML>''';

// Packs the text as on the card.
Uint8List _gzip(String xml) => Uint8List.fromList(GZipEncoder().encodeBytes(latin1.encode(xml)));

EgkChipFiles _files({String pd = _pd, String vd = _vd}) => EgkChipFiles(_gzip(pd), _gzip(vd));

const _channel = MethodChannel('egk_card_reader');

class _FakeReader extends EgkChipReader {
  final List<Object> answers;
  int calls = 0;

  _FakeReader(this.answers);

  @override
  Future<EgkChipFiles> read() async {
    final answer = answers[calls < answers.length ? calls : answers.length - 1];
    calls++;
    if (answer is EgkChipError) throw EgkChipException(answer);
    return answer as EgkChipFiles;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Chip data', () {
    test('personal and insurance data, address and gender', () {
      final result = egkChipResult(_files());
      expect(result.firstname, 'Helmut Sébastian');
      expect(result.lastname, 'Freiherr von Mühlenstein');
      expect(result.birthday, '1984-01-13');
      expect(result.gender, 'M');
      expect(result.street, 'Langensalzaer Str.');
      expect(result.houseNumber, '25');
      expect(result.zipCode, '99974');
      expect(result.city, 'Mühlhausen');
      expect(result.insuranceNumber, 'X110414620');
      expect(result.insuranceIk, '107202793');
      expect(result.insuranceName, 'IKK classic');
    });

    test('result maps to the Personaldata types', () {
      expect(egkChipResult(_files()).personalDataValues, {
        'Firstname': 'Helmut Sébastian',
        'Lastname': 'Freiherr von Mühlenstein',
        'Birthday': '1984-01-13',
        'Gender': 'M',
        'Street': 'Langensalzaer Str.',
        'HouseNumber': '25',
        'ZipCode': '99974',
        'City': 'Mühlhausen',
        'InsuranceNumber': 'X110414620',
        'InsuranceIk': '107202793',
        'InsuranceName': 'IKK classic',
      });
    });

    test('ISO-8859-15 characters', () {
      final bytes = latin1.encode(_pd.replaceFirst('Mühlenstein', '#imon'));
      bytes[bytes.indexOf('#'.codeUnitAt(0))] = 0xA6;
      final files = EgkChipFiles(Uint8List.fromList(GZipEncoder().encodeBytes(bytes)), _gzip(_vd));
      expect(egkChipResult(files).lastname, 'Freiherr von Šimon');
    });

    test('gender X/D and impossible dates stay empty', () {
      final pd = _pd.replaceFirst('<vsda:Geschlecht>M', '<vsda:Geschlecht>X').replaceFirst('19840113', '19840000');
      final result = egkChipResult(_files(pd: pd));
      expect(result.gender, isNull);
      expect(result.birthday, isNull);
      expect(result.personalDataValues.containsKey('Gender'), false);
    });

    test('post box address when there is no street address', () {
      final pd = _pd.replaceFirst(RegExp(r'<vsda:StrassenAdresse>.*</vsda:StrassenAdresse>', dotAll: true), '''
<vsda:PostfachAdresse>
  <vsda:Postleitzahl>10117</vsda:Postleitzahl>
  <vsda:Ort>Berlin</vsda:Ort>
  <vsda:Postfach>123456</vsda:Postfach>
</vsda:PostfachAdresse>''');
      final result = egkChipResult(_files(pd: pd));
      expect(result.street, 'Postfach 123456');
      expect(result.houseNumber, isNull);
      expect(result.zipCode, '10117');
      expect(result.city, 'Berlin');
    });

    test('one byte too many behind the gzip data is tolerated', () {
      final vd = Uint8List.fromList([..._gzip(_vd), 0x00]);
      expect(egkChipResult(EgkChipFiles(_gzip(_pd), vd)).insuranceIk, '107202793');
    });

    test('no gzip data: FormatException', () {
      expect(() => egkChipResult(EgkChipFiles(Uint8List.fromList([1, 2, 3]), _gzip(_vd))), throwsFormatException);
    });
  });

  test('card reader supported on Android and from iOS 16 on', () {
    expect(egkChipReadSupported(platform: TargetPlatform.android), true);
    expect(egkChipReadSupported(platform: TargetPlatform.iOS, iosVersion: 'Version 16.0 (Build 20A362)'), true);
    expect(egkChipReadSupported(platform: TargetPlatform.iOS, iosVersion: 'Version 17.4 (Build 21E213)'), true);
    expect(egkChipReadSupported(platform: TargetPlatform.iOS, iosVersion: 'Version 15.6.1 (Build 19G82)'), false);
    expect(egkChipReadSupported(platform: TargetPlatform.iOS, iosVersion: ''), false);
    expect(egkChipReadSupported(platform: TargetPlatform.windows), false);
  });

  group('Channel', () {
    Object? Function(MethodCall call)? handler;

    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (call) async {
        return handler!(call);
      });
    });
    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_channel, null);
    });

    test('read returns both files', () async {
      handler = (call) => {'pd': Uint8List.fromList([1]), 'vd': Uint8List.fromList([2])};
      final files = await EgkChipReader().read();
      expect(files.personalData, [1]);
      expect(files.insuranceData, [2]);
    });

    test('native error codes become EgkChipError', () async {
      for (final (code, error) in [
        ('NO_READER', EgkChipError.noReader),
        ('PERMISSION_DENIED', EgkChipError.permissionDenied),
        ('NO_CARD', EgkChipError.noCard),
        ('NOT_EGK', EgkChipError.notEgk),
        ('UNSUPPORTED_READER', EgkChipError.unsupportedReader),
        ('AUTH_REQUIRED', EgkChipError.authRequired),
        ('READ_FAILED', EgkChipError.failed),
      ]) {
        handler = (call) => throw PlatformException(code: code);
        await expectLater(
          EgkChipReader().read(),
          throwsA(isA<EgkChipException>().having((e) => e.error, 'error', error)),
        );
      }
    });

    test('readerAttached', () async {
      handler = (call) => call.method == 'readerAttached';
      expect(await EgkChipReader().readerAttached(), true);
    });
  });

  group('Read dialog', () {
    Future<List<InsuranceCardScanResult?>> open(WidgetTester tester, _FakeReader reader) async {
      final results = <InsuranceCardScanResult?>[];
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              results.add(await showDialog<InsuranceCardScanResult>(
                context: context,
                builder: (_) => EgkChipReadDialog(reader: reader, pollInterval: const Duration(milliseconds: 10)),
              ));
            },
            child: const Text('open'),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pump();
      return results;
    }

    testWidgets('waits for reader and card, then returns the values', (tester) async {
      final reader = _FakeReader([EgkChipError.noReader, EgkChipError.noCard, _files()]);
      final results = await open(tester, reader);
      await tester.pump();
      expect(find.text(AppLocalizationsDe().egkChipNoReader), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pump();
      expect(find.text(AppLocalizationsDe().egkChipInsertCard), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('egk-chip-read-dialog')), findsNothing);
      expect(results.single?.city, 'Mühlhausen');
      expect(reader.calls, 3);
    });

    testWidgets('other errors stop until "try again"', (tester) async {
      final reader = _FakeReader([EgkChipError.notEgk, _files()]);
      await open(tester, reader);
      await tester.pump();
      expect(find.text(AppLocalizationsDe().egkChipNotEgk), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      expect(reader.calls, 1);

      await tester.tap(find.text(AppLocalizationsDe().egkChipRetry));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('egk-chip-read-dialog')), findsNothing);
      expect(reader.calls, 2);
    });

    testWidgets('cancel closes without result and stops asking', (tester) async {
      final reader = _FakeReader([EgkChipError.noCard]);
      final results = await open(tester, reader);
      await tester.pump();
      await tester.tap(find.text(AppLocalizationsDe().cancel));
      await tester.pumpAndSettle();
      final calls = reader.calls;
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('egk-chip-read-dialog')), findsNothing);
      expect(reader.calls, calls);
      expect(results, [null]);
    });
  });
}
