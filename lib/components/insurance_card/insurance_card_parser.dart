import 'dart:math';
import 'dart:ui' show Rect;

import 'package:app/components/category_handler/personal_data.dart';
import 'package:flutter/foundation.dart';

import 'insurance_card_checksums.dart';
import 'insurance_card_ocr.dart';
import 'insurance_card_scan_result.dart';

// One recognized text line with its position.
@immutable
class OcrLine {
  final String text;
  final Rect box;

  const OcrLine(this.text, this.box);
}

class _Segment {
  final String text;
  final Rect box;

  const _Segment(this.text, this.box);
}

class _Anchor {
  final int number;
  final Rect box;

  // Text behind the number and the label.
  final String rest;

  const _Anchor(this.number, this.box, this.rest);
}

class _Candidate {
  final _Segment segment;
  final double distance;

  const _Candidate(this.segment, this.distance);
}

// Printed labels per field number in lower case.
const Map<int, List<List<String>>> _labels = {
  3: [
    ['name'],
    ['nachname'],
    ['familienname'],
    ['surname'],
  ],
  4: [
    ['vornamen'],
    ['vorname'],
    ['given', 'names'],
    ['forenames'],
  ],
  5: [
    ['geburtsdatum'],
    ['date', 'of', 'birth'],
  ],
  6: [
    ['personliche', 'kennnummer'],
    ['personal', 'identification', 'number'],
  ],
  7: [
    ['kennnummer', 'des', 'tragers'],
    ['identification', 'number', 'of', 'the', 'institution'],
  ],
  8: [
    ['kennnummer', 'der', 'karte'],
    ['identification', 'number', 'of', 'the', 'card'],
  ],
  9: [
    ['ablaufdatum'],
    ['expiry', 'date'],
  ],
};

// Words of the card title, never a name.
const List<String> _titleWords = [
  'europaische',
  'krankenversicherungskarte',
  'european',
  'health',
  'insurance',
  'card',
];

// Field number at the start of a line.
final RegExp _leadingNumber = RegExp(r'^\s*([3-9])(?:\s*[.,:])?(?=\s*(?:\p{L}|$))', unicode: true);

// Field number inside a line, needs the dot.
final RegExp _innerNumber = RegExp(r'\s([3-9])\s*[.,:](?=\s*\p{L})', unicode: true);

const String _d = kOcrDigitClass;
final RegExp _datePattern = RegExp('(?<![0-9A-Za-z])($_d{2})\\s?[/.\\-]\\s?($_d{2})\\s?[/.\\-]\\s?($_d{4})(?![0-9])');
final RegExp _insuranceNumberPattern = RegExp('(?<![0-9A-Za-z])([A-Z0158])\\s?($_d{9})(?![0-9A-Za-z])');
final RegExp _ikPattern = RegExp('(?<![0-9A-Za-z])($_d{9})(?![0-9])');
final RegExp _cardNumberPattern = RegExp('(?<![0-9])((?:$_d\\s?){19}$_d)(?![0-9])');
final RegExp _namePattern = RegExp(r"^\p{L}[\p{L}' .\-]*$", unicode: true);
final RegExp _letter = RegExp(r'\p{L}', unicode: true);

// Reads the values of a health card from the recognized text lines.
// The printed field numbers are used as anchors.
// Only valid values are returned.
class InsuranceCardParser {
  // Regex list, missing entries are not checked.
  final Map<String, String> regexes;
  final DateTime Function() _now;

  InsuranceCardParser({this.regexes = const {}, DateTime Function()? now}) : _now = now ?? DateTime.now;

  // A birthday after the expiry date is treated as misread.
  Map<InsuranceCardField, String> parse(List<OcrLine> lines) {
    final anchors = <_Anchor>[];
    final values = <_Segment>[];
    for (final line in lines) {
      for (final segment in _splitAtInnerNumbers(line)) {
        final anchor = _anchorOf(segment);
        if (anchor != null) {
          anchors.add(anchor);
        } else {
          values.add(segment);
        }
      }
    }

    final result = <InsuranceCardField, String>{};
    void put(InsuranceCardField field, String? value) {
      if (value != null && !result.containsKey(field)) result[field] = value;
    }

    for (final anchor in anchors) {
      final candidates = _candidates(anchor, anchors, values);
      switch (anchor.number) {
        case 3:
          put(InsuranceCardField.lastname, _first(candidates, _name));
        case 4:
          put(InsuranceCardField.firstname, _first(candidates, _name));
        case 5:
          put(InsuranceCardField.birthday, _first(candidates, _birthday));
        case 6:
          put(InsuranceCardField.insuranceNumber, _first(candidates, _insuranceNumber));
        case 7:
          _institution(candidates, anchors, values, put);
        case 8:
          put(InsuranceCardField.cardNumber, _first(candidates, _cardNumber));
        case 9:
          put(InsuranceCardField.expiryDate, _first(candidates, _expiryDate));
      }
    }

    final birthday = result[InsuranceCardField.birthday];
    final expiry = result[InsuranceCardField.expiryDate];
    if (birthday != null && expiry != null && birthday.compareTo(expiry) >= 0) {
      result.remove(InsuranceCardField.birthday);
    }
    return result;
  }

  // Splits a line that contains two labels.
  List<_Segment> _splitAtInnerNumbers(OcrLine line) {
    final text = line.text;
    final starts = [0, ..._innerNumber.allMatches(text).map((m) => m.start + 1)];
    final segments = <_Segment>[];
    for (var i = 0; i < starts.length; i++) {
      final start = starts[i];
      final end = i + 1 < starts.length ? starts[i + 1] : text.length;
      final part = text.substring(start, end).trim();
      if (part.isEmpty) continue;
      final left = line.box.left + line.box.width * start / text.length;
      final right = line.box.left + line.box.width * end / text.length;
      segments.add(_Segment(part, Rect.fromLTRB(left, line.box.top, right, line.box.bottom)));
    }
    return segments;
  }

  _Anchor? _anchorOf(_Segment segment) {
    final match = _leadingNumber.firstMatch(segment.text);
    if (match != null) {
      final number = int.parse(match.group(1)!);
      final rest = segment.text.substring(match.end).trim();
      return _Anchor(number, segment.box, _stripLabel(rest, number));
    }
    final words = _words(segment.text);
    for (final entry in _labels.entries) {
      for (final label in entry.value) {
        if (_matchedLabelWords(words, label, strict: true) == label.length) {
          final rest = segment.text.trim().split(RegExp(r'\s+')).skip(label.length).join(' ');
          return _Anchor(entry.key, segment.box, rest);
        }
      }
    }
    return null;
  }

  String _stripLabel(String rest, int number) {
    final words = _words(rest);
    var strip = 0;
    for (final label in _labels[number]!) {
      strip = max(strip, _matchedLabelWords(words, label, strict: false));
    }
    if (strip == 0) return rest;
    return rest.split(RegExp(r'\s+')).skip(strip).join(' ');
  }

  // Number of words that match the label in order.
  int _matchedLabelWords(List<String> words, List<String> label, {required bool strict}) {
    var count = 0;
    while (count < label.length && count < words.length) {
      if (!_similar(words[count], label[count], strict: strict)) break;
      count++;
    }
    return count;
  }

  // Text candidates of an anchor: same line first, then right and below.
  List<_Segment> _candidates(_Anchor anchor, List<_Anchor> anchors, List<_Segment> values) {
    final a = anchor.box;
    final h = max(a.height, 1.0);
    final found = <_Candidate>[];
    if (anchor.rest.isNotEmpty) found.add(_Candidate(_Segment(anchor.rest, a), -1));

    for (final s in values) {
      final sameRow = _verticalOverlap(a, s.box) >= 0.5 * min(a.height, s.box.height);
      if (sameRow && s.box.left >= a.right - 0.5 * h) {
        final distance = max(0.0, s.box.left - a.right) / h;
        final blocked = anchors.any(
          (b) =>
              b != anchor &&
              _verticalOverlap(a, b.box) >= 0.5 * min(a.height, b.box.height) &&
              b.box.left >= a.right - 0.5 * h &&
              b.box.left < s.box.left,
        );
        if (distance <= 12 && !blocked) found.add(_Candidate(s, distance));
      } else if (s.box.top >= a.top + 0.6 * h && _horizontalOverlap(a, s.box) > 0) {
        final distance = max(0.0, s.box.top - a.bottom) / h;
        if (distance <= 4 && !_anchorBetween(a, s.box, anchors, anchor)) found.add(_Candidate(s, distance));
      }
    }
    found.sort((x, y) => x.distance.compareTo(y.distance));
    return found.map((c) => c.segment).toList();
  }

  // Whether another label stands between the two areas.
  bool _anchorBetween(Rect top, Rect below, List<_Anchor> anchors, _Anchor self) {
    return anchors.any(
      (b) =>
          b != self &&
          b.box.center.dy > top.center.dy &&
          b.box.center.dy < below.center.dy &&
          _horizontalOverlap(b.box, below) > 0,
    );
  }

  double _verticalOverlap(Rect a, Rect b) => min(a.bottom, b.bottom) - max(a.top, b.top);

  double _horizontalOverlap(Rect a, Rect b) => min(a.right, b.right) - max(a.left, b.left);

  String? _first(List<_Segment> candidates, String? Function(String) extract) {
    for (final c in candidates) {
      final value = extract(c.text);
      if (value != null) return value;
    }
    return null;
  }

  String? _name(String text) {
    var value = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    value = value.replaceAll(RegExp(r'^[^\p{L}\d]+|[^\p{L}\d.]+$', unicode: true), '');
    value = ocrToLetters(value);
    if (!_namePattern.hasMatch(value)) return null;
    if (_letter.allMatches(value).length < 2) return null;
    final words = _words(value);
    if (_isLabel(words) || words.any((v) => _titleWords.any((w) => _similar(v, w, strict: true)))) return null;
    return ocrNameCase(value);
  }

  // Whether the words are a label and not a name.
  bool _isLabel(List<String> words) {
    for (final label in _labels.values.expand((l) => l)) {
      if (words.length == label.length && _matchedLabelWords(words, label, strict: true) == label.length) return true;
      if (label.any((w) => w.length >= 7 && words.any((v) => _similar(v, w, strict: true)))) return true;
    }
    return false;
  }

  DateTime? _date(String text, bool Function(DateTime) plausible) {
    for (final m in _datePattern.allMatches(text)) {
      final day = int.parse(ocrToDigits(m.group(1)!));
      final month = int.parse(ocrToDigits(m.group(2)!));
      final year = int.parse(ocrToDigits(m.group(3)!));
      final date = DateTime(year, month, day);
      if (date.year != year || date.month != month || date.day != day) continue;
      if (plausible(date)) return date;
    }
    return null;
  }

  String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String? _birthday(String text) {
    final today = _now();
    final date = _date(text, (d) => d.year >= 1900 && !d.isAfter(today));
    return date == null ? null : _isoDate(date);
  }

  String? _expiryDate(String text) {
    final year = _now().year;
    final date = _date(text, (d) => d.year >= 2000 && d.year <= year + 30);
    return date == null ? null : _isoDate(date);
  }

  String? _insuranceNumber(String text) {
    for (final m in _insuranceNumberPattern.allMatches(text)) {
      final value = ocrToLetters(m.group(1)!) + ocrToDigits(m.group(2)!);
      if (isValidInsuranceNumberChecksum(value) && personalDataValueValid(kPersonalInsuranceNumber, value, regexes)) {
        return value;
      }
    }
    return null;
  }

  String? _cardNumber(String text) {
    for (final m in _cardNumberPattern.allMatches(text)) {
      final value = ocrToDigits(m.group(1)!.replaceAll(' ', ''));
      if (RegExp(r'^80276\d{15}$').hasMatch(value)) return value;
    }
    return null;
  }

  // Reads the institution code and the insurance name behind or below it.
  void _institution(
    List<_Segment> candidates,
    List<_Anchor> anchors,
    List<_Segment> values,
    void Function(InsuranceCardField, String?) put,
  ) {
    for (final c in candidates) {
      for (final m in _ikPattern.allMatches(c.text)) {
        final ik = ocrToDigits(m.group(1)!);
        if (!isValidInstitutionCodeChecksum(ik) || !personalDataValueValid(kPersonalInsuranceIk, ik, regexes)) {
          continue;
        }
        put(InsuranceCardField.insuranceIk, ik);
        put(
          InsuranceCardField.insuranceName,
          _shortName(c.text.substring(m.end)) ?? _shortNameBelow(c, anchors, values),
        );
        return;
      }
    }
  }

  String? _shortName(String text) {
    final value = text.replaceFirst(RegExp(r'^[\s\-–—:.,/|]+'), '').trim().replaceAll(RegExp(r'\s+'), ' ');
    if (value.isEmpty || value.length > 60 || !_letter.hasMatch(value)) return null;
    return value;
  }

  String? _shortNameBelow(_Segment ikLine, List<_Anchor> anchors, List<_Segment> values) {
    final a = ikLine.box;
    final h = max(a.height, 1.0);
    _Segment? best;
    for (final s in values) {
      if (s.box.top < a.top + 0.6 * h || _horizontalOverlap(a, s.box) <= 0) continue;
      if ((s.box.top - a.bottom) / h > 2 || RegExp(r'\d').hasMatch(s.text)) continue;
      if (anchors.any((b) => b.box.center.dy > a.center.dy && b.box.center.dy < s.box.center.dy)) continue;
      if (best == null || s.box.top < best.box.top) best = s;
    }
    return best == null ? null : _shortName(best.text);
  }
}

List<String> _words(String text) => text
    .toLowerCase()
    .replaceAll('ä', 'a')
    .replaceAll('ö', 'o')
    .replaceAll('ü', 'u')
    .replaceAll('ß', 'ss')
    .split(RegExp(r'\s+'))
    .map((w) => w.replaceAll(RegExp(r'[^a-z]'), ''))
    .where((w) => w.isNotEmpty)
    .toList();

// Compares words and tolerates small recognition errors.
bool _similar(String word, String label, {required bool strict}) {
  final allowed = label.length <= 4
      ? (strict ? 0 : 1)
      : label.length <= 8
      ? 1
      : (strict ? 1 : 2);
  if ((word.length - label.length).abs() > allowed) return false;
  return _levenshtein(word, label) <= allowed;
}

int _levenshtein(String a, String b) {
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final current = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      current[j] = min(min(current[j - 1] + 1, previous[j] + 1), previous[j - 1] + cost);
    }
    previous = current;
  }
  return previous[b.length];
}
