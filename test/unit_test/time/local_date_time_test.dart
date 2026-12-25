import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:app/components/time/local_date_time.dart';

// Finds a zone at the end of a time.
final _zoneSuffix = RegExp(r'(Z|[+-]\d{2}:?\d{2})$', caseSensitive: false);

void main() {
  final utcInstant = DateTime.utc(2026, 2, 7, 13, 32, 5);
  final utcAsLocal = utcInstant.toLocal();

  group('encode (local time)', () {
    test('encodeDate', () {
      expect(LocalDateTimeCodec.encodeDate(DateTime(2026, 2, 7, 14, 32)), '2026-02-07');
    });

    test('encodeTimeShort', () {
      expect(LocalDateTimeCodec.encodeTimeShort(9, 5), '09:05');
      expect(LocalDateTimeCodec.encodeTimeShort(0, 0), '00:00');
    });

    test('encodeTime is the time part of the local ISO value', () {
      expect(LocalDateTimeCodec.encodeTime(DateTime(2026, 2, 7, 14, 32)), '14:32:00.000');
    });

    test('encodeDateTime equals toIso8601String of a local DateTime', () {
      final local = DateTime(2026, 2, 7, 14, 32);
      expect(LocalDateTimeCodec.encodeDateTime(local), '2026-02-07T14:32:00.000');
      final now = DateTime.now();
      expect(LocalDateTimeCodec.encodeDateTime(now), now.toIso8601String());
    });

    test('encodeDateTimeSeconds', () {
      expect(LocalDateTimeCodec.encodeDateTimeSeconds(DateTime(2026, 2, 7, 14, 32, 9, 123)), '2026-02-07T14:32:09');
    });

    test('encode* never contains "Z" or an offset, also for UTC input', () {
      final values = [
        LocalDateTimeCodec.encodeDate(utcInstant),
        LocalDateTimeCodec.encodeTime(utcInstant),
        LocalDateTimeCodec.encodeDateTime(utcInstant),
        LocalDateTimeCodec.encodeDateTimeSeconds(utcInstant),
      ];
      for (final value in values) {
        expect(value, isNot(matches(_zoneSuffix)), reason: value);
      }
      expect(LocalDateTimeCodec.encodeDateTime(utcInstant), utcAsLocal.toIso8601String());
      expect(LocalDateTimeCodec.encodeDate(utcInstant), utcAsLocal.toIso8601String().split('T').first);
      expect(
        LocalDateTimeCodec.encodeDateTimeSeconds(utcInstant),
        DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(utcAsLocal),
      );
    });
  });

  group('decodeDateTime', () {
    test('without zone: time as stored', () {
      final value = LocalDateTimeCodec.decodeDateTime('2026-02-07T14:32:00.000')!;
      expect(value.isUtc, isFalse);
      expect([value.year, value.month, value.day, value.hour, value.minute], [2026, 2, 7, 14, 32]);
    });

    test('"Z": converted to local time (legacy values)', () {
      final value = LocalDateTimeCodec.decodeDateTime('2026-02-07T13:32:05.000Z')!;
      expect(value.isUtc, isFalse);
      expect(value, utcAsLocal);
    });

    test('offset (+04:00, +00:00): ignored, time as written', () {
      for (final raw in ['2026-02-07T14:32:00+04:00', '2026-02-07T14:32:00.000+00:00', '2026-02-07T14:32-0530']) {
        final value = LocalDateTimeCodec.decodeDateTime(raw)!;
        expect(value.isUtc, isFalse, reason: raw);
        expect([value.year, value.month, value.day, value.hour, value.minute], [2026, 2, 7, 14, 32], reason: raw);
      }
    });

    test('pure date', () {
      expect(LocalDateTimeCodec.decodeDateTime('2026-02-07'), DateTime(2026, 2, 7));
    });

    test('"dd.MM.yyyy HH:mm" (old Divera values): day not swapped with month', () {
      expect(LocalDateTimeCodec.decodeDateTime('07.02.2026 14:32'), DateTime(2026, 2, 7, 14, 32));
      expect(LocalDateTimeCodec.decodeDateTime('15.02.2026 14:32'), DateTime(2026, 2, 15, 14, 32));
      expect(LocalDateTimeCodec.decodeDateTime('31.02.2026 14:32'), isNull);
    });

    test('invisible and non-breaking spaces are tolerated', () {
      expect(LocalDateTimeCodec.decodeDateTime('07.02.2026\u00A014:32\u200B'), DateTime(2026, 2, 7, 14, 32));
    });

    test('unreadable values', () {
      expect(LocalDateTimeCodec.decodeDateTime(null), isNull);
      expect(LocalDateTimeCodec.decodeDateTime(''), isNull);
      expect(LocalDateTimeCodec.decodeDateTime('irgendwann'), isNull);
    });
  });

  group('decodeDate / decodeCalendarDate', () {
    test('decodeDate: date part, same rules as decodeDateTime', () {
      expect(LocalDateTimeCodec.decodeDate('2026-02-07'), DateTime(2026, 2, 7));
      expect(LocalDateTimeCodec.decodeDate('2026-02-07T23:59:00+04:00'), DateTime(2026, 2, 7));
      expect(LocalDateTimeCodec.decodeDate('15.02.2026 14:32'), DateTime(2026, 2, 15));
      final legacy = LocalDateTimeCodec.decodeDate('2026-02-07T13:32:05Z')!;
      expect(legacy, DateTime(utcAsLocal.year, utcAsLocal.month, utcAsLocal.day));
    });

    test('decodeCalendarDate: date part as written, never converted', () {
      expect(LocalDateTimeCodec.decodeCalendarDate('2026-02-28T00:00:00Z'), DateTime(2026, 2, 28));
      expect(LocalDateTimeCodec.decodeCalendarDate('2026-02-28'), DateTime(2026, 2, 28));
      expect(LocalDateTimeCodec.decodeCalendarDate('kein Datum'), isNull);
      expect(LocalDateTimeCodec.decodeCalendarDate(null), isNull);
    });
  });

  group('decodeTime', () {
    test('short, with seconds and milliseconds, midnight', () {
      expect(LocalDateTimeCodec.decodeTime('14:32'), const TimeOfDay(hour: 14, minute: 32));
      expect(LocalDateTimeCodec.decodeTime('14:32:00'), const TimeOfDay(hour: 14, minute: 32));
      expect(LocalDateTimeCodec.decodeTime('14:32:00.000'), const TimeOfDay(hour: 14, minute: 32));
      expect(LocalDateTimeCodec.decodeTime('14:32:00.000123'), const TimeOfDay(hour: 14, minute: 32));
      expect(LocalDateTimeCodec.decodeTime('00:00'), const TimeOfDay(hour: 0, minute: 0));
    });

    test('time part of a full value', () {
      expect(LocalDateTimeCodec.decodeTime('2026-02-07T09:05:00.000'), const TimeOfDay(hour: 9, minute: 5));
    });

    test('invalid', () {
      expect(LocalDateTimeCodec.decodeTime('24:00'), isNull);
      expect(LocalDateTimeCodec.decodeTime('12:60'), isNull);
      expect(LocalDateTimeCodec.decodeTime(''), isNull);
      expect(LocalDateTimeCodec.decodeTime('mittags'), isNull);
    });
  });

  group('server instants', () {
    test('parseServerInstant gives the device local time', () {
      final value = LocalDateTimeCodec.parseServerInstant('2026-02-07T13:32:00Z')!;
      expect(value.isUtc, isFalse);
      expect(value, DateTime.utc(2026, 2, 7, 13, 32).toLocal());
      expect(LocalDateTimeCodec.parseServerInstant('2026-02-07T13:32:00+00:00'), value);
      expect(LocalDateTimeCodec.parseServerInstant('kaputt'), isNull);
    });

    test('displayServerInstant', () {
      final expected = DateFormat('dd.MM.yyyy HH:mm').format(DateTime.utc(2026, 2, 7, 13, 32).toLocal());
      expect(LocalDateTimeCodec.displayServerInstant('2026-02-07T13:32:00Z'), expected);
      expect(LocalDateTimeCodec.formatServerInstant(DateTime.utc(2026, 2, 7, 13, 32)), expected);
    });
  });

  group('display', () {
    test('displayDate / displayTime / displayDateTime', () {
      expect(LocalDateTimeCodec.displayDate('2026-02-07'), '07.02.2026');
      expect(LocalDateTimeCodec.displayTime('14:32:00.000'), '14:32');
      expect(LocalDateTimeCodec.displayTime('09:05'), '09:05');
      expect(LocalDateTimeCodec.displayDateTime('2026-02-07T14:32:00.000'), '07.02.2026 14:32');
      expect(LocalDateTimeCodec.displayDateTime('2026-02-07T14:32:09.000', seconds: true), '07.02.2026 14:32:09');
      expect(LocalDateTimeCodec.displayDateTime('15.02.2026 14:32'), '15.02.2026 14:32');
    });

    test('displayDateTime of a pure date shows only the date', () {
      expect(LocalDateTimeCodec.displayDateTime('2026-02-07'), '07.02.2026');
    });

    test('displayDateTime of a legacy "Z" value shows local time', () {
      expect(
        LocalDateTimeCodec.displayDateTime('2026-02-07T13:32:05.000Z'),
        DateFormat('dd.MM.yyyy HH:mm').format(utcAsLocal),
      );
    });

    test('unreadable values are shown unchanged', () {
      for (final raw in ['irgendwann', '', '31.02.2026 10:00', '0001-01-01T00:00:00Z?']) {
        expect(LocalDateTimeCodec.displayDate(raw), raw);
        expect(LocalDateTimeCodec.displayDateTime(raw), raw);
        expect(LocalDateTimeCodec.displayServerInstant(raw), raw);
      }
      expect(LocalDateTimeCodec.displayTime('mittags'), 'mittags');
      expect(LocalDateTimeCodec.displayDate(null), '');
    });
  });
}
