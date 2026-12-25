// Field selection for the duration statistic.
// Begin and end each consist of a time and a date.
library;

import 'dart:convert';

enum DurationPoint { begin, end }

// Field types (lower case) the backend accepts as time source.
const Set<String> kDurationTimeFieldTypes = {
  'time',
  'datetime',
  'timestamp',
  'alarmautofill',
  'statustimes',
};

// Field types (lower case) the backend accepts as date source.
const Set<String> kDurationDateFieldTypes = {
  'date',
  'datetime',
  'timestamp',
  'alarmautofill',
  'statustimes',
};

// Optional extras of a status times field.
const String kStatusTimesAlarmType = 'Alarmzeit';
const String kStatusTimesDateType = 'Datum';

// Status values of a status times field.
const List<String> kDurationStatusTypes = [
  kStatusTimesAlarmType,
  'Status3',
  'Status4',
  'Status7',
  'Status8',
  'Einsatzende',
];

// Time field types that always carry their own date.
const Set<String> _typesWithDate = {
  'datetime',
  'timestamp',
  'alarmautofill',
};

// Time field types where the end takes the same date source as the begin.
const Set<String> _endBeginDateTypes = {
  'statustimes',
  'time',
};

String normalizeDurationFieldType(String? type) => (type ?? '').trim().toLowerCase();

String _typeOf(Map<String, dynamic> field) => normalizeDurationFieldType(field['type'] as String?);

// Configured extras of a status times field with their custom name.
Map<String, String> statusTimesExtrasOf(Map<String, dynamic> field) {
  final options = field['options'] as List<dynamic>? ?? const [];
  final extras = <String, String>{};
  for (final option in options) {
    try {
      final decoded = jsonDecode(option.toString());
      if (decoded is Map && decoded['Type'] != null) {
        extras.putIfAbsent(decoded['Type'].toString(), () => decoded['Name']?.toString().trim() ?? '');
      }
    } catch (_) {
      // Ignored on purpose.
    }
  }
  return extras;
}

// True if the field can provide the date of a point in time.
bool fieldProvidesDate(Map<String, dynamic> field) {
  final type = _typeOf(field);
  if (type == 'statustimes') return statusTimesExtrasOf(field).containsKey(kStatusTimesDateType);
  return type == 'date' || _typesWithDate.contains(type);
}

bool isDurationTimeField(Map<String, dynamic> field) => kDurationTimeFieldTypes.contains(_typeOf(field));

// A status times field without a date option has no date to offer.
bool isDurationDateField(Map<String, dynamic> field) =>
    kDurationDateFieldTypes.contains(_typeOf(field)) && fieldProvidesDate(field);

// Status values that can be selected for a status times field.
List<String> durationStatusTypesOf(Map<String, dynamic> field) {
  final hasAlarm = statusTimesExtrasOf(field).containsKey(kStatusTimesAlarmType);
  return kDurationStatusTypes.where((status) => status != kStatusTimesAlarmType || hasAlarm).toList();
}

// Date field preselected for the begin, null if the user has to choose.
String? suggestBeginDateFieldId(DurationPointSelection begin) {
  if (begin.timeFieldId == null) return null;
  return begin.timeFieldProvidesDate ? begin.timeFieldId : null;
}

// Date field preselected for the end, null if the user has to choose.
String? suggestEndDateFieldId(DurationPointSelection end, String? beginDateFieldId) {
  if (end.timeFieldId == null) return null;
  if (_typesWithDate.contains(end.timeFieldType)) return end.timeFieldId;
  if (_endBeginDateTypes.contains(end.timeFieldType)) return beginDateFieldId;
  return null;
}

class DurationPointSelection {
  final String? timeFieldId;

  // Normalized (lower case) type of the time field.
  final String? timeFieldType;

  // True if the time field also offers a date.
  final bool timeFieldProvidesDate;
  final String? timeStatus;
  final String? dateFieldId;

  // Once the user picked a date field, the preselection does not change it.
  final bool dateChangedByUser;

  const DurationPointSelection({
    this.timeFieldId,
    this.timeFieldType,
    this.timeFieldProvidesDate = false,
    this.timeStatus,
    this.dateFieldId,
    this.dateChangedByUser = false,
  });

  bool get needsStatus => timeFieldType == 'statustimes';

  bool get isComplete => timeFieldId != null && dateFieldId != null && (!needsStatus || timeStatus != null);

  DurationPointSelection _copyWith({String? timeStatus, String? dateFieldId, bool? dateChangedByUser}) =>
      DurationPointSelection(
        timeFieldId: timeFieldId,
        timeFieldType: timeFieldType,
        timeFieldProvidesDate: timeFieldProvidesDate,
        timeStatus: timeStatus,
        dateFieldId: dateFieldId,
        dateChangedByUser: dateChangedByUser ?? this.dateChangedByUser,
      );

  Map<String, dynamic> toJson() => {
        'timeFieldId': timeFieldId,
        'timeStatus': needsStatus ? timeStatus : null,
        'dateFieldId': dateFieldId,
      };
}

class DurationStatisticSelection {
  final DurationPointSelection begin;
  final DurationPointSelection end;

  const DurationStatisticSelection({
    this.begin = const DurationPointSelection(),
    this.end = const DurationPointSelection(),
  });

  DurationPointSelection point(DurationPoint point) => point == DurationPoint.begin ? begin : end;

  bool get isComplete => begin.isComplete && end.isComplete;

  // True if begin and end take their date from different fields.
  bool get usesDifferentDateFields =>
      begin.dateFieldId != null && end.dateFieldId != null && begin.dateFieldId != end.dateFieldId;

  // Sets the time field, null clears it.
  DurationStatisticSelection withTimeField(DurationPoint point, Map<String, dynamic>? field) {
    final current = this.point(point);
    final updated = DurationPointSelection(
      timeFieldId: field?['id'] as String?,
      timeFieldType: field == null ? null : _typeOf(field),
      timeFieldProvidesDate: field != null && fieldProvidesDate(field),
      dateFieldId: current.dateFieldId,
      dateChangedByUser: current.dateChangedByUser,
    );
    return _replace(point, updated)._applyPreselection();
  }

  DurationStatisticSelection withTimeStatus(DurationPoint point, String? status) {
    final current = this.point(point);
    return _replace(point, current._copyWith(timeStatus: status, dateFieldId: current.dateFieldId));
  }

  // Sets the date field picked by the user.
  DurationStatisticSelection withDateField(DurationPoint point, String? fieldId) {
    final current = this.point(point);
    final updated = current._copyWith(timeStatus: current.timeStatus, dateFieldId: fieldId, dateChangedByUser: true);
    return _replace(point, updated)._applyPreselection();
  }

  DurationStatisticSelection _replace(DurationPoint point, DurationPointSelection updated) =>
      point == DurationPoint.begin
          ? DurationStatisticSelection(begin: updated, end: end)
          : DurationStatisticSelection(begin: begin, end: updated);

  // The begin comes first, because the end may use the same date source.
  DurationStatisticSelection _applyPreselection() {
    final newBegin = begin.dateChangedByUser
        ? begin
        : begin._copyWith(timeStatus: begin.timeStatus, dateFieldId: suggestBeginDateFieldId(begin));
    final newEnd = end.dateChangedByUser
        ? end
        : end._copyWith(timeStatus: end.timeStatus, dateFieldId: suggestEndDateFieldId(end, newBegin.dateFieldId));
    return DurationStatisticSelection(begin: newBegin, end: newEnd);
  }

  Map<String, dynamic> toJson() => {
        'begin': begin.toJson(),
        'end': end.toJson(),
      };
}
