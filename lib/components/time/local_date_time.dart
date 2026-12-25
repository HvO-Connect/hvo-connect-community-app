import 'package:flutter/material.dart' show TimeOfDay;
import 'package:intl/intl.dart';

// Reads, writes and shows date and time values.
// Local times are stored without a zone and shown as stored.
// Server times are sent as UTC and shown in local time.
class LocalDateTimeCodec {
  LocalDateTimeCodec._();

  static final DateFormat _displayDate = DateFormat('dd.MM.yyyy');
  static final DateFormat _displayTime = DateFormat('HH:mm');
  static final DateFormat _displayDateTime = DateFormat('dd.MM.yyyy HH:mm');
  static final DateFormat _displayDateTimeSeconds = DateFormat('dd.MM.yyyy HH:mm:ss');

  // Zone at the end of a time, e.g. "Z" or "+04:00".
  static final RegExp _zoneSuffix = RegExp(
    r'^(.*[T ]\d{2}(?::?\d{2}(?::?\d{2}(?:[.,]\d+)?)?)?)\s?(Z|[+-]\d{2}(?::?\d{2})?)$',
    caseSensitive: false,
  );
  // Old format "dd.MM.yyyy HH:mm".
  static final RegExp _germanDateTime = RegExp(r'^(\d{1,2})\.(\d{1,2})\.(\d{4})\s+(\d{1,2}):(\d{2})$');
  static final RegExp _isoDateOnly = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static final RegExp _timeOnly = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2})(?:[.,]\d+)?)?$');

  static DateTime _local(DateTime value) => value.isUtc ? value.toLocal() : value;

  static String _pad(int value, [int width = 2]) => value.toString().padLeft(width, '0');

  // Format "yyyy-MM-dd".
  static String encodeDate(DateTime value) => encodeDateTime(value).split('T').first;

  // Format "HH:mm".
  static String encodeTimeShort(int hour, int minute) => '${_pad(hour)}:${_pad(minute)}';

  // Time part, e.g. "14:32:00.000".
  static String encodeTime(DateTime value) => encodeDateTime(value).split('T').last;

  // Local time without a zone, e.g. "2026-02-07T14:32:00.000".
  static String encodeDateTime(DateTime value) => _local(value).toIso8601String();

  // Format "yyyy-MM-ddTHH:mm:ss".
  static String encodeDateTimeSeconds(DateTime value) {
    final local = _local(value);
    return '${_pad(local.year, 4)}-${_pad(local.month)}-${_pad(local.day)}'
        'T${_pad(local.hour)}:${_pad(local.minute)}:${_pad(local.second)}';
  }

  static String _normalize(String raw) {
    return raw
        .replaceAll(RegExp(r'[\u00A0\u202F\u2007]'), ' ')
        .replaceAll(RegExp(r'[\u200B-\u200D\uFEFF]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // Reads a stored local time, or null if it is not valid.
  // "Z" is converted to local time, other offsets are ignored.
  static DateTime? decodeDateTime(String? raw) {
    if (raw == null) return null;
    final value = _normalize(raw);
    if (value.isEmpty) return null;

    final zoned = _zoneSuffix.firstMatch(value);
    if (zoned != null) {
      final zone = zoned.group(2)!;
      if (zone.toUpperCase() == 'Z') return DateTime.tryParse(value)?.toLocal();
      return DateTime.tryParse(zoned.group(1)!.trim());
    }

    final iso = DateTime.tryParse(value);
    if (iso != null) return _local(iso);

    final german = _germanDateTime.firstMatch(value);
    if (german != null) {
      final day = int.parse(german.group(1)!);
      final month = int.parse(german.group(2)!);
      final year = int.parse(german.group(3)!);
      final hour = int.parse(german.group(4)!);
      final minute = int.parse(german.group(5)!);
      final result = DateTime(year, month, day, hour, minute);
      if (result.year != year || result.month != month || result.day != day ||
          result.hour != hour || result.minute != minute) {
        return null;
      }
      return result;
    }

    return null;
  }

  // Date part of a stored value.
  static DateTime? decodeDate(String? raw) {
    final value = decodeDateTime(raw);
    if (value == null) return null;
    return DateTime(value.year, value.month, value.day);
  }

  // Reads a calendar date without converting it.
  static DateTime? decodeCalendarDate(String? raw) {
    if (raw == null) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(_normalize(raw));
    if (match == null) return null;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final result = DateTime(year, month, day);
    if (result.month != month || result.day != day) return null;
    return result;
  }

  // Reads the time of a stored value.
  static TimeOfDay? decodeTime(String? raw) {
    if (raw == null) return null;
    final value = _normalize(raw);
    if (value.isEmpty) return null;

    final match = _timeOnly.firstMatch(value);
    if (match != null) {
      final hour = int.parse(match.group(1)!);
      final minute = int.parse(match.group(2)!);
      final second = match.group(3) == null ? 0 : int.parse(match.group(3)!);
      if (hour > 23 || minute > 59 || second > 59) return null;
      return TimeOfDay(hour: hour, minute: minute);
    }

    final full = decodeDateTime(value);
    return full == null ? null : TimeOfDay.fromDateTime(full);
  }

  // Converts a server time to local time.
  static DateTime? parseServerInstant(String? raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.trim())?.toLocal();
  }

  // Shows the date, or the raw value if it cannot be read.
  static String displayDate(String? raw) {
    final value = decodeDate(raw);
    return value == null ? (raw ?? '') : _displayDate.format(value);
  }

  // Shows the time, or the raw value if it cannot be read.
  static String displayTime(String? raw) {
    final value = decodeTime(raw);
    return value == null ? (raw ?? '') : encodeTimeShort(value.hour, value.minute);
  }

  // Shows date and time, or the raw value if it cannot be read.
  static String displayDateTime(String? raw, {bool seconds = false}) {
    final value = decodeDateTime(raw);
    if (value == null) return raw ?? '';
    if (_isoDateOnly.hasMatch(_normalize(raw!))) return _displayDate.format(value);
    return formatDateTime(value, seconds: seconds);
  }

  // Shows a server time in local time, or the raw value.
  static String displayServerInstant(String? raw) {
    final value = parseServerInstant(raw);
    return value == null ? (raw ?? '') : formatServerInstant(value);
  }

  // Shows a server time that was already read.
  static String formatServerInstant(DateTime value) => _displayDateTime.format(value.toLocal());

  // Format "dd.MM.yyyy".
  static String formatDate(DateTime value) => _displayDate.format(value);

  // Format "HH:mm".
  static String formatTime(DateTime value) => _displayTime.format(value);

  // Format "dd.MM.yyyy HH:mm".
  static String formatDateTime(DateTime value, {bool seconds = false}) =>
      (seconds ? _displayDateTimeSeconds : _displayDateTime).format(value);
}
