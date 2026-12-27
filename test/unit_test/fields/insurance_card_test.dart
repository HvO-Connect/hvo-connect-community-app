import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:app/components/category_handler/personal_data.dart';
import 'package:app/components/insurance_card/insurance_card_checksums.dart';
import 'package:app/components/insurance_card/insurance_card_frame.dart';
import 'package:app/components/insurance_card/insurance_card_ocr.dart';
import 'package:app/components/insurance_card/insurance_card_parser.dart';
import 'package:app/components/insurance_card/insurance_card_scan_result.dart';
import 'package:app/components/insurance_card/insurance_card_stability.dart';
import 'package:flutter_test/flutter_test.dart';

// Same rules as in the backend.
const _regexes = {
  'InsuranceIk': r'^\d{9}$',
  'InsuranceNumber': r'^[A-Z]\d{9}$',
};

typedef F = InsuranceCardField;

OcrLine _l(
  String text,
  double left,
  double top,
  double width, [
  double height = 20,
]) => OcrLine(text, Rect.fromLTWH(left, top, width, height));

// Card with the values below the labels.
List<OcrLine> _cardBelow({
  String lastname = 'MUSTERMANN',
  String firstname = 'MAX',
  String birthday = '23/05/1990',
  String? number = 'A123456780',
  String institution = '108310400 - AOK BY',
}) => [
  _l('EUROPÄISCHE KRANKENVERSICHERUNGSKARTE', 80, 20, 600, 24),
  _l('D', 800, 20, 20, 24),
  _l('3. Name', 20, 80, 120),
  _l(lastname, 40, 104, 220, 22),
  _l('4. Vornamen', 20, 140, 150),
  _l(firstname, 40, 164, 120, 22),
  _l('5. Geburtsdatum', 20, 200, 200),
  _l('6. Persönliche Kennnummer', 440, 200, 330),
  _l(birthday, 40, 224, 140, 22),
  if (number != null) _l(number, 460, 224, 160, 22),
  _l('7. Kennnummer des Trägers', 20, 260, 330),
  _l(institution, 40, 284, 260, 22),
  _l('8. Kennnummer der Karte', 20, 320, 300),
  _l('9. Ablaufdatum', 600, 320, 180),
  _l('80276001234567890123', 40, 344, 320, 22),
  _l('31/12/2029', 620, 344, 140, 22),
];

final _parser = InsuranceCardParser(
  regexes: _regexes,
  now: () => DateTime(2026, 10, 5),
);

void main() {
  group('Check digits', () {
    test('insurance number: valid examples', () {
      for (final v in [
        'A123456780',
        'A000500015',
        'B123456782',
        'O123456780',
      ]) {
        expect(isValidInsuranceNumberChecksum(v), true, reason: v);
      }
    });

    test('insurance number: invalid examples', () {
      for (final v in [
        'A123456781',
        'B123456780',
        'a123456780',
        'A12345678',
        'A1234567800',
        '1123456780',
        '',
      ]) {
        expect(isValidInsuranceNumberChecksum(v), false, reason: v);
      }
    });

    test('IK: valid examples', () {
      for (final v in [
        '260326822',
        '108310400',
        '101575519',
        '104940005',
        '105830016',
      ]) {
        expect(isValidInstitutionCodeChecksum(v), true, reason: v);
      }
    });

    test('IK: invalid examples', () {
      for (final v in [
        '108310401',
        '101575510',
        '10831040',
        '1083104000',
        '10831040A',
        '',
      ]) {
        expect(isValidInstitutionCodeChecksum(v), false, reason: v);
      }
    });
  });

  group('OCR corrections', () {
    test('digit context: O→0, I/l→1, S→5, B→8', () {
      expect(ocrToDigits('1O831O4OO'), '108310400');
      expect(ocrToDigits('Il2S4B'), '112548');
      expect(ocrToDigits('23/o5/199O'), '23/05/1990');
    });

    test('letter context: 0→O, 1→I, 5→S, 8→B', () {
      expect(ocrToLetters('0158'), 'OISB');
      expect(ocrToLetters('MU5TERMANN'), 'MUSTERMANN');
      expect(ocrToLetters('A'), 'A');
    });

    test('names in capitals get normal spelling, mixed case stays', () {
      expect(ocrNameCase('MUSTERMANN'), 'Mustermann');
      expect(ocrNameCase('MÜLLER-LÜDENSCHEIDT'), 'Müller-Lüdenscheidt');
      expect(ocrNameCase('ANNA  MARIA'), 'Anna Maria');
      expect(ocrNameCase('von der Leyen'), 'von der Leyen');
    });
  });

  group('Parser', () {
    test('values below the labels', () {
      expect(_parser.parse(_cardBelow()), {
        F.lastname: 'Mustermann',
        F.firstname: 'Max',
        F.birthday: '1990-05-23',
        F.insuranceNumber: 'A123456780',
        F.insuranceIk: '108310400',
        F.insuranceName: 'AOK BY',
        F.cardNumber: '80276001234567890123',
        F.expiryDate: '2029-12-31',
      });
    });

    test(
      'values right of the labels, as separate lines and on the same line',
      () {
        final result = _parser.parse([
          _l('3. Name', 20, 80, 120),
          _l('MUSTERMANN', 200, 80, 220),
          _l('4. Vornamen', 20, 110, 150),
          _l('MAX', 200, 110, 80),
          _l('5. Geburtsdatum 23/05/1990', 20, 140, 330),
          _l('6. Persönliche Kennnummer A123456780', 20, 170, 480),
          _l('7. Kennnummer des Trägers 101575519 TK', 20, 200, 500),
        ]);
        expect(result, {
          F.lastname: 'Mustermann',
          F.firstname: 'Max',
          F.birthday: '1990-05-23',
          F.insuranceNumber: 'A123456780',
          F.insuranceIk: '101575519',
          F.insuranceName: 'TK',
        });
      },
    );

    test('labels side by side as one line, values as one line', () {
      final result = _parser.parse([
        _l('5. Geburtsdatum 6. Persönliche Kennnummer', 20, 200, 750),
        _l('23/05/1990 A123456780', 40, 224, 580, 22),
      ]);
      expect(result[F.birthday], '1990-05-23');
      expect(result[F.insuranceNumber], 'A123456780');
    });

    test('noisy characters are corrected per context', () {
      final result = _parser.parse(
        _cardBelow(
          lastname: 'MU5TERMANN',
          birthday: '23/O5/199O',
          number: '8123456782',
          institution: '1O831O4OO - AOK BY',
        ),
      );
      expect(result[F.lastname], 'Mustermann');
      expect(result[F.birthday], '1990-05-23');
      expect(result[F.insuranceNumber], 'B123456782');
      expect(result[F.insuranceIk], '108310400');
    });

    test('wrong check digits are not recognized', () {
      final result = _parser.parse(
        _cardBelow(number: 'A123456781', institution: '108310401 - AOK BY'),
      );
      expect(result.containsKey(F.insuranceNumber), false);
      expect(result.containsKey(F.insuranceIk), false);
      expect(result.containsKey(F.insuranceName), false);
      expect(result[F.lastname], 'Mustermann');
    });

    test(
      'missing fields stay empty and do not take the value of the next field',
      () {
        final lines = _cardBelow(number: null)
          ..removeWhere((l) => l.text == 'MUSTERMANN');
        final result = _parser.parse(lines);
        expect(result.containsKey(F.lastname), false);
        expect(result.containsKey(F.insuranceNumber), false);
        expect(result[F.firstname], 'Max');
        expect(result[F.birthday], '1990-05-23');
      },
    );

    test('nothing recognizable: empty result', () {
      expect(_parser.parse([]), isEmpty);
      expect(_parser.parse([_l('Hallo Welt', 0, 0, 100)]), isEmpty);
    });

    test('short name with and without "-"', () {
      String? name(String line) =>
          _parser.parse(_cardBelow(institution: line))[F.insuranceName];
      expect(name('108310400 - AOK BY'), 'AOK BY');
      expect(name('108310400-AOK BY'), 'AOK BY');
      expect(name('108310400 – AOK BY '), 'AOK BY');
      expect(name('108310400 AOK BY'), 'AOK BY');
      expect(name('104940005 BARMER'), 'BARMER');
      expect(name('108310400'), isNull);
    });

    test('short name on the line below the IK', () {
      final lines = _cardBelow(institution: '104940005')
        ..add(_l('BARMER', 40, 306, 120, 12));
      final result = _parser.parse(lines);
      expect(result[F.insuranceIk], '104940005');
      expect(result[F.insuranceName], 'BARMER');
    });

    test('names in capitals, double names and mixed case', () {
      final result = _parser.parse(
        _cardBelow(lastname: 'MÜLLER-LÜDENSCHEIDT', firstname: 'ANNA MARIA'),
      );
      expect(result[F.lastname], 'Müller-Lüdenscheidt');
      expect(result[F.firstname], 'Anna Maria');
      expect(
        _parser.parse(_cardBelow(lastname: 'von der Leyen'))[F.lastname],
        'von der Leyen',
      );
    });

    test('label without recognized number still anchors the value', () {
      final result = _parser.parse([
        _l('Name', 20, 80, 80),
        _l('MUSTERMANN', 40, 104, 220, 22),
        _l('Vornamen', 20, 140, 120),
        _l('MAX', 40, 164, 120, 22),
      ]);
      expect(result[F.lastname], 'Mustermann');
      expect(result[F.firstname], 'Max');
    });

    test('backend regex is applied to IK and insurance number', () {
      final strict = InsuranceCardParser(
        regexes: {'InsuranceIk': r'^20\d{7}$', 'InsuranceNumber': r'^B\d{9}$'},
        now: () => DateTime(2026, 10, 5),
      );
      final result = strict.parse(_cardBelow());
      expect(result.containsKey(F.insuranceIk), false);
      expect(result.containsKey(F.insuranceNumber), false);
    });

    test('implausible dates are dropped', () {
      expect(
        _parser
            .parse(_cardBelow(birthday: '23/05/2030'))
            .containsKey(F.birthday),
        false,
      );
      expect(
        _parser
            .parse(_cardBelow(birthday: '31/02/1990'))
            .containsKey(F.birthday),
        false,
      );
    });
  });

  group('Stability', () {
    final frame = {F.lastname: 'Mustermann', F.insuranceIk: '108310400'};

    test('field is recognized after 3 identical frames, checked fields after 2', () {
      final tracker = InsuranceCardStabilityTracker();
      tracker.add(frame);
      expect(tracker.stableFields, isEmpty);
      tracker.add(frame);
      expect(tracker.stableFields, {F.insuranceIk});
      tracker.add(frame);
      expect(tracker.stableFields, {F.lastname, F.insuranceIk});
      expect(tracker.result.lastname, 'Mustermann');
      expect(tracker.isComplete, false);
    });

    test('single misreads and empty frames do not start again', () {
      final tracker = InsuranceCardStabilityTracker();
      tracker.add(frame);
      tracker.add({F.lastname: 'Mustermamn'});
      tracker.add({});
      tracker.add(frame);
      expect(tracker.stableFields, {F.insuranceIk});
      tracker.add({F.lastname: 'Mustermann'});
      expect(tracker.stableFields, {F.lastname, F.insuranceIk});
      expect(tracker.result.lastname, 'Mustermann');
    });

    test('reads older than the window do not count', () {
      final tracker = InsuranceCardStabilityTracker();
      tracker.add(frame);
      tracker.add(frame);
      for (var i = 0; i < 5; i++) {
        tracker.add({});
      }
      tracker.add(frame);
      expect(tracker.stableFields, {F.insuranceIk});
    });

    test('a photo counts with its weight', () {
      final tracker = InsuranceCardStabilityTracker();
      tracker.add(frame, weight: 2);
      expect(tracker.stableFields, {F.insuranceIk});
      tracker.add({F.lastname: 'Mustermamn'});
      tracker.add(frame);
      expect(tracker.stableFields, {F.lastname, F.insuranceIk});
    });

    test('the first value to reach the count wins', () {
      final tracker = InsuranceCardStabilityTracker();
      for (final name in ['Mustermann', 'Mustermamn', 'Mustermamn', 'Mustermann', 'Mustermamn', 'Mustermann']) {
        tracker.add({F.lastname: name});
      }
      expect(tracker.result.lastname, 'Mustermamn');
    });

    test('recognized fields stay; complete with fields 3 to 7', () {
      final all = {
        F.lastname: 'Mustermann',
        F.firstname: 'Max',
        F.birthday: '1990-05-23',
        F.insuranceNumber: 'A123456780',
        F.insuranceIk: '108310400',
        F.insuranceName: 'AOK BY',
      };
      final tracker = InsuranceCardStabilityTracker();
      for (var i = 0; i < 3; i++) {
        tracker.add(all);
      }
      tracker.add({});
      expect(tracker.isComplete, true);
      expect(tracker.result, InsuranceCardScanResult.fromFields(all));
    });

    test('card number and expiry date are not part of the result', () {
      final result = InsuranceCardScanResult.fromFields({
        F.lastname: 'Mustermann',
        F.cardNumber: '80276001234567890123',
        F.expiryDate: '2029-12-31',
      });
      expect(result.personalDataValues, {kPersonalLastname: 'Mustermann'});
    });
  });

  group('Apply to Personaldata', () {
    String opt(String type) => jsonEncode({'Name': type, 'Type': type});
    const scan = InsuranceCardScanResult(
      lastname: 'Mustermann',
      firstname: 'Max',
      birthday: '1990-05-23',
      insuranceNumber: 'A123456780',
      insuranceIk: '108310400',
      insuranceName: 'AOK BY',
    );

    test('only types the template offers', () {
      final options = [
        kPersonalFirstname,
        kPersonalLastname,
        kPersonalInsuranceName,
      ].map(opt).toList();
      final plan = insuranceCardApplyPlan(scan, options, {});
      expect(plan.changes, {
        kPersonalFirstname: 'Max',
        kPersonalLastname: 'Mustermann',
        kPersonalInsuranceName: 'AOK BY',
      });
      expect(plan.overwrites, isEmpty);
    });

    test(
      'filled values with another content are overwrites, equal values no change',
      () {
        final options = [
          ...kPersonalBaseTypes,
          ...kPersonalInsuranceTypes,
        ].map(opt).toList();
        final plan = insuranceCardApplyPlan(scan, options, {
          kPersonalLastname: 'Musterfrau',
          kPersonalFirstname: 'Max',
          kPersonalInsuranceIk: '',
          kPersonalGender: 'M',
        });
        expect(plan.overwrites, {kPersonalLastname});
        expect(plan.changes.containsKey(kPersonalFirstname), false);
        expect(plan.changes.containsKey(kPersonalGender), false);
        expect(plan.onlyEmpty.containsKey(kPersonalLastname), false);
        expect(plan.onlyEmpty[kPersonalInsuranceIk], '108310400');
      },
    );
  });

  group('Frame and crop', () {
    test('frame has card format and is centered', () {
      final rect = insuranceCardFrameRect(const Size(400, 800));
      expect(rect.width / rect.height, closeTo(85.6 / 54, 0.001));
      expect(rect.center, const Offset(200, 400));
      expect(rect.width, closeTo(360, 0.001));
      final wide = insuranceCardFrameRect(const Size(1000, 400));
      expect(wide.height, closeTo(240, 0.001));
    });

    test('rotation 0: preview and buffer have the same size', () {
      final region = insuranceCardCropRegion(
        area: const Size(400, 800),
        frame: const Rect.fromLTWH(100, 200, 200, 100),
        imageWidth: 400,
        imageHeight: 800,
        rotation: 0,
        margin: 0,
      );
      expect(region, const CropRegion(100, 200, 200, 100));
    });

    test('rotation 90: upright portrait preview from a landscape buffer', () {
      final region = insuranceCardCropRegion(
        area: const Size(400, 800),
        frame: const Rect.fromLTWH(100, 200, 200, 100),
        imageWidth: 800,
        imageHeight: 400,
        rotation: 90,
        margin: 0,
      );
      expect(region, const CropRegion(200, 100, 100, 200));
    });

    test('rotation 270 and cover scaling with clamp', () {
      final region = insuranceCardCropRegion(
        area: const Size(200, 400),
        frame: const Rect.fromLTWH(0, 0, 200, 100),
        imageWidth: 800,
        imageHeight: 400,
        rotation: 270,
        margin: 0,
      );
      expect(region, const CropRegion(600, 0, 200, 400));
    });

    test('NV21 crop keeps Y and VU rows of the region', () {
      final bytes = Uint8List.fromList([
        for (var i = 0; i < 16; i++) i,
        for (var i = 0; i < 8; i++) 100 + i,
      ]);
      final out = cropNv21(bytes, 4, 4, const CropRegion(2, 2, 2, 2));
      expect(out, [10, 11, 14, 15, 106, 107]);
    });

    Uint8List nv21(int size, int Function(int x, int y) luma) => Uint8List.fromList([
      for (var y = 0; y < size; y++)
        for (var x = 0; x < size; x++) luma(x, y),
      ...List<int>.filled(size * size ~/ 2, 128),
    ]);

    test('NV21 luma stats distinguish flat and detailed frames', () {
      final flat = nv21LumaStats(nv21(24, (x, y) => 128), 24, 24);
      expect(flat.sharpness, 0);
      expect(flat.contrast, 0);
      expect(flat.isSharp, false);
      final stripes = nv21LumaStats(nv21(24, (x, y) => (x ~/ 4).isEven ? 40 : 220), 24, 24);
      expect(stripes.sharpness, greaterThan(50));
      expect(stripes.contrast, greaterThan(50));
      expect(stripes.isSharp, true);
      expect(stripes.isDark, false);
    });

    test('NV21 luma stats ignore pixel noise', () {
      final noise = nv21LumaStats(nv21(24, (x, y) => (x + y).isEven ? 90 : 166), 24, 24);
      expect(noise.sharpness, 0);
      expect(noise.isSharp, false);
    });

    test('dark frames and contrast-dependent sharpness threshold', () {
      final dark = nv21LumaStats(nv21(24, (x, y) => (x ~/ 4).isEven ? 20 : 50), 24, 24);
      expect(dark.isDark, true);
      expect(dark.isSharp, true);
      expect(nv21LumaStats(Uint8List(10), 10, 10), LumaStats.empty);
      expect(const LumaStats(40, 10, 2).isSharp, true);
      expect(const LumaStats(120, 60, 2).isSharp, false);
    });

    test('BGRA crop with row padding', () {
      final bytes = Uint8List.fromList([
        1,
        1,
        1,
        1,
        2,
        2,
        2,
        2,
        0,
        0,
        0,
        0,
        3,
        3,
        3,
        3,
        4,
        4,
        4,
        4,
        0,
        0,
        0,
        0,
      ]);
      expect(cropBgra8888(bytes, 12, const CropRegion(1, 0, 1, 2)), [
        2,
        2,
        2,
        2,
        4,
        4,
        4,
        4,
      ]);
    });
  });
}
