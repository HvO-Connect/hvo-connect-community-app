import 'package:flutter_test/flutter_test.dart';
import 'package:app/components/csv_downloader.dart';
import 'package:app/components/duration_statistic_selection.dart';

const _begin = DurationPoint.begin;
const _end = DurationPoint.end;

const _alarmOption = '{"Type":"Alarmzeit","Name":"Alarmierung"}';
const _dateOption = '{"Type":"Datum","Name":""}';

// Entry of the field list.
Map<String, dynamic> _field(String id, String type, {List<String>? options}) => {
      'id': id,
      'name': id,
      'type': type,
      'activeInCurrentVersion': true,
      'options': options,
    };

// Status times with date and alarm time.
Map<String, dynamic> _status(String id) => _field(id, 'StatusTimes', options: [_alarmOption, _dateOption]);

void main() {
  group('begin date preselection', () {
    for (final type in ['DateTime', 'Timestamp', 'AlarmAutofill']) {
      test('$type uses the same field', () {
        final selection = const DurationStatisticSelection().withTimeField(_begin, _field('f1', type));
        expect(selection.begin.dateFieldId, 'f1');
      });
    }

    test('StatusTimes with "Datum" uses the same field', () {
      final selection = const DurationStatisticSelection().withTimeField(_begin, _status('st'));
      expect(selection.begin.dateFieldId, 'st');
    });

    test('StatusTimes without "Datum" has no preselection', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_begin, _field('st', 'StatusTimes', options: [_alarmOption]));
      expect(selection.begin.dateFieldId, isNull);
    });

    test('StatusTimes without any options has no preselection', () {
      final selection = const DurationStatisticSelection().withTimeField(_begin, _field('st', 'StatusTimes'));
      expect(selection.begin.dateFieldId, isNull);
    });

    test('Time has no preselection', () {
      final selection = const DurationStatisticSelection().withTimeField(_begin, _field('time', 'Time'));
      expect(selection.begin.dateFieldId, isNull);
    });

    test('switching to Time clears a preselected date', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_begin, _field('dt', 'DateTime'))
          .withTimeField(_begin, _field('time', 'Time'));
      expect(selection.begin.dateFieldId, isNull);
    });

    test('field type is compared case-insensitively', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_begin, _field('st', 'statustimes', options: [_dateOption]));
      expect(selection.begin.dateFieldId, 'st');
    });
  });

  group('end date preselection', () {
    for (final type in ['DateTime', 'Timestamp', 'AlarmAutofill']) {
      test('$type uses the same field', () {
        final selection = const DurationStatisticSelection()
            .withTimeField(_begin, _status('begin'))
            .withTimeField(_end, _field('f2', type));
        expect(selection.end.dateFieldId, 'f2');
      });
    }

    for (final type in ['StatusTimes', 'Time']) {
      test('$type uses the date source of the begin', () {
        final selection = const DurationStatisticSelection()
            .withTimeField(_begin, _field('alarm', 'AlarmAutofill'))
            .withTimeField(_end, _field('f2', type, options: [_dateOption]));
        expect(selection.end.dateFieldId, 'alarm');
      });
    }

    test('alarm time to status 4 gets the same date field for both', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_begin, _field('alarm', 'AlarmAutofill'))
          .withTimeField(_end, _status('status'))
          .withTimeStatus(_end, 'Status4');
      expect(selection.begin.dateFieldId, 'alarm');
      expect(selection.end.dateFieldId, 'alarm');
      expect(selection.usesDifferentDateFields, isFalse);
      expect(selection.isComplete, isTrue);
    });

    test('status field without "Datum" for both points leaves both dates open', () {
      final statusWithoutDate = _field('st', 'StatusTimes', options: [_alarmOption]);
      final selection = const DurationStatisticSelection()
          .withTimeField(_begin, statusWithoutDate)
          .withTimeField(_end, statusWithoutDate);
      expect(selection.begin.dateFieldId, isNull);
      expect(selection.end.dateFieldId, isNull);
    });

    test('follows the begin when the begin is chosen after the end', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_end, _status('status'))
          .withTimeField(_begin, _field('alarm', 'AlarmAutofill'));
      expect(selection.end.dateFieldId, 'alarm');
    });

    test('follows a date the user picked for the begin', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_begin, _field('time', 'Time'))
          .withTimeField(_end, _field('time2', 'Time'))
          .withDateField(_begin, 'date');
      expect(selection.end.dateFieldId, 'date');
    });

    test('no preselection without end time field', () {
      final selection = const DurationStatisticSelection().withTimeField(_begin, _field('alarm', 'AlarmAutofill'));
      expect(selection.end.dateFieldId, isNull);
    });
  });

  group('manual date change', () {
    test('begin date is not overwritten by a later time field change', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_begin, _field('dt', 'DateTime'))
          .withDateField(_begin, 'date')
          .withTimeField(_begin, _status('st'));
      expect(selection.begin.dateFieldId, 'date');
    });

    test('end date is not overwritten by a later time field change', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_end, _field('dt', 'DateTime'))
          .withDateField(_end, 'date')
          .withTimeField(_end, _field('ts', 'Timestamp'));
      expect(selection.end.dateFieldId, 'date');
    });

    test('end date is not overwritten when the begin date source changes', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_begin, _field('alarm', 'AlarmAutofill'))
          .withTimeField(_end, _status('status'))
          .withDateField(_end, 'date')
          .withTimeField(_begin, _field('dt', 'DateTime'));
      expect(selection.begin.dateFieldId, 'dt');
      expect(selection.end.dateFieldId, 'date');
      expect(selection.usesDifferentDateFields, isTrue);
    });
  });

  group('field lists from status options', () {
    test('StatusTimes is a date source only with "Datum"', () {
      expect(isDurationDateField(_status('st')), isTrue);
      expect(isDurationDateField(_field('st', 'StatusTimes', options: [_alarmOption])), isFalse);
      expect(isDurationDateField(_field('st', 'StatusTimes')), isFalse);
    });

    test('StatusTimes is always a time source', () {
      expect(isDurationTimeField(_field('st', 'StatusTimes')), isTrue);
    });

    test('"Alarmzeit" is selectable only if configured', () {
      expect(durationStatusTypesOf(_status('st')), kDurationStatusTypes);
      expect(
        durationStatusTypesOf(_field('st', 'StatusTimes', options: [_dateOption])),
        ['Status3', 'Status4', 'Status7', 'Status8', 'Einsatzende'],
      );
    });

    test('extras keep their custom name and ignore invalid options', () {
      final extras = statusTimesExtrasOf(_field('st', 'StatusTimes', options: [_alarmOption, 'no json']));
      expect(extras, {'Alarmzeit': 'Alarmierung'});
    });

    test('other date types do not depend on options', () {
      for (final type in ['Date', 'DateTime', 'Timestamp', 'AlarmAutofill']) {
        expect(isDurationDateField(_field('f', type)), isTrue, reason: type);
      }
      expect(isDurationDateField(_field('f', 'Time')), isFalse);
    });
  });

  group('status and completeness', () {
    test('StatusTimes needs a status', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_begin, _status('st'))
          .withTimeField(_end, _status('st'))
          .withTimeStatus(_begin, 'Status3');
      expect(selection.isComplete, isFalse);
      expect(selection.withTimeStatus(_end, 'Einsatzende').isComplete, isTrue);
    });

    test('changing the time field resets the status', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_begin, _status('st'))
          .withTimeStatus(_begin, 'Status3')
          .withTimeField(_begin, _status('st2'));
      expect(selection.begin.timeStatus, isNull);
    });

    test('Time without date is incomplete', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_begin, _field('time', 'Time'))
          .withTimeField(_end, _field('time2', 'Time'));
      expect(selection.isComplete, isFalse);
    });
  });

  group('request body', () {
    test('contains period, begin and end', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_begin, _status('st'))
          .withTimeStatus(_begin, 'Status3')
          .withTimeField(_end, _status('st'))
          .withTimeStatus(_end, 'Einsatzende');

      final body = CsvDownloader.durationStatisticRequestBody(
        templateId: 'template-1',
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 31, 23, 59, 59, 999),
        onlyOwnGroups: true,
        selection: selection,
      );

      expect(body, {
        'templateId': 'template-1',
        'startTime': '2026-01-01T00:00:00.000',
        'endTime': '2026-01-31T23:59:59.999',
        'onlyOwnGroup': true,
        'begin': {'timeFieldId': 'st', 'timeStatus': 'Status3', 'dateFieldId': 'st'},
        'end': {'timeFieldId': 'st', 'timeStatus': 'Einsatzende', 'dateFieldId': 'st'},
      });
    });

    test('timeStatus is null for other field types', () {
      final selection = const DurationStatisticSelection()
          .withTimeField(_begin, _field('alarm', 'AlarmAutofill'))
          .withTimeField(_end, _field('time', 'Time'))
          .withDateField(_end, 'date');

      final body = CsvDownloader.durationStatisticRequestBody(
        templateId: 'template-1',
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 31),
        onlyOwnGroups: false,
        selection: selection,
      );

      expect(body['onlyOwnGroup'], false);
      expect(body['begin'], {'timeFieldId': 'alarm', 'timeStatus': null, 'dateFieldId': 'alarm'});
      expect(body['end'], {'timeFieldId': 'time', 'timeStatus': null, 'dateFieldId': 'date'});
    });
  });
}
