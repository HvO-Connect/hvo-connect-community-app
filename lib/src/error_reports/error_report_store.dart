import 'dart:async';
import 'dart:convert';

import 'package:app/components/app_logger.dart';
import 'package:app/components/uuid_generator.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/src/error_reports/error_report_entry.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ErrorReportStore {
  ErrorReportStore._();

  static const int maxEntries = 100;
  static const Duration retention = Duration(days: 90);
  static const int _maxMessageLength = 1000;

  static const String _boxName = 'error_reports';
  static const String _loginKey = 'error_reports_login';

  static Future<void> _loginLock = Future.value();

  static Future<void> recordApp({
    required ErrorReportKind kind,
    required String path,
    String? method,
    int? statusCode,
    String? errorCode,
    String? message,
    String? traceId,
  }) async {
    try {
      final db = DatabaseService();
      if (!db.isInitialized) return;
      final entry = _createEntry(
        kind: kind,
        path: path,
        method: method,
        statusCode: statusCode,
        errorCode: errorCode,
        message: message,
        traceId: traceId,
      );
      final box = await (await db.collection).openSmartMapBox(_boxName);
      await box.put(entry.id, entry.toJson());
      await _pruneApp();
    } catch (e) {
      AppLogger.w('[ErrorReport] app error could not be stored: $e');
    }
  }

  static Future<void> recordLogin({
    required ErrorReportKind kind,
    required String path,
    required String backendUrl,
    String? method,
    int? statusCode,
    String? errorCode,
    String? message,
  }) {
    return _withLoginLock(() async {
      try {
        final entries = await _readLogin();
        entries.add(_createEntry(
          kind: kind,
          path: path,
          method: method,
          statusCode: statusCode,
          errorCode: errorCode,
          message: message,
          beforeLogin: true,
          backendUrl: _stripQuery(backendUrl),
        ));
        await _writeLogin(entries);
      } catch (e) {
        AppLogger.w('[ErrorReport] login error could not be stored: $e');
      }
    });
  }

  // Stores server errors that occur before the login. Never throws.
  static void recordLoginResponse(http.Response response, String method, Uri url) {
    try {
      if (response.statusCode < 500) return;
      final (:backendUrl, :path) = _splitUrl(url);
      unawaited(recordLogin(
        kind: ErrorReportKind.serverError,
        method: method,
        path: path,
        backendUrl: backendUrl,
        statusCode: response.statusCode,
      ));
    } catch (e) {
      AppLogger.w('[ErrorReport] login error could not be stored: ${e.runtimeType}');
    }
  }

  // Stores timeouts that occur before the login. Never throws.
  static void recordLoginTimeout(String method, Uri url) {
    try {
      final (:backendUrl, :path) = _splitUrl(url);
      unawaited(recordLogin(kind: ErrorReportKind.timeout, method: method, path: path, backendUrl: backendUrl));
    } catch (e) {
      AppLogger.w('[ErrorReport] login error could not be stored: ${e.runtimeType}');
    }
  }

  // Splits a URL into the address of the backend and the path.
  static ({String backendUrl, String path}) _splitUrl(Uri url) {
    final full = _stripQuery(url.toString());
    final i = full.indexOf('/v1/');
    if (i < 0) return (backendUrl: url.origin, path: url.path);
    return (backendUrl: full.substring(0, i), path: full.substring(i + 3));
  }

  // Empty if the database is not open.
  static Future<List<ErrorReportEntry>> appEntries() async {
    final db = DatabaseService();
    if (!db.isInitialized) return [];
    try {
      await _pruneApp();
      return _sorted((await _openAppBox(db)).values);
    } catch (e) {
      AppLogger.w('[ErrorReport] app errors could not be read: $e');
      return [];
    }
  }

  static Future<List<ErrorReportEntry>> loginEntries() async {
    return _withLoginLock(() async {
      try {
        final entries = await _readLogin();
        await _writeLogin(entries);
        return entries;
      } catch (e) {
        AppLogger.w('[ErrorReport] login errors could not be read: $e');
        return <ErrorReportEntry>[];
      }
    });
  }

  // Removes sent entries. New ones are kept.
  static Future<void> removeApp(Iterable<String> ids) async {
    try {
      final db = DatabaseService();
      if (!db.isInitialized) return;
      final box = await (await db.collection).openSmartMapBox(_boxName);
      await box.deleteAll(ids.toList());
    } catch (e) {
      AppLogger.w('[ErrorReport] sent app errors could not be removed: ${e.runtimeType}');
    }
  }

  static Future<void> removeLogin(Iterable<String> ids) {
    final remove = ids.toSet();
    return _withLoginLock(() async {
      try {
        final entries = await _readLogin();
        entries.removeWhere((e) => remove.contains(e.id));
        await _writeLogin(entries);
      } catch (e) {
        AppLogger.w('[ErrorReport] sent login errors could not be removed: ${e.runtimeType}');
      }
    });
  }

  static ErrorReportEntry _createEntry({
    required ErrorReportKind kind,
    required String path,
    String? method,
    int? statusCode,
    String? errorCode,
    String? message,
    String? traceId,
    bool beforeLogin = false,
    String? backendUrl,
  }) {
    return ErrorReportEntry(
      id: UuidGenerator.v4(),
      occurredAt: DateTime.now().toUtc(),
      kind: kind,
      beforeLogin: beforeLogin,
      method: method,
      path: _stripQuery(path),
      statusCode: statusCode,
      errorCode: errorCode,
      message: message == null || message.length <= _maxMessageLength
          ? message
          : message.substring(0, _maxMessageLength),
      traceId: traceId,
      backendUrl: backendUrl,
    );
  }

  // Removes the query, because it can contain private data.
  static String _stripQuery(String value) {
    final cut = value.indexOf(RegExp(r'[?#]'));
    return cut < 0 ? value : value.substring(0, cut);
  }

  static Future<_AppBox> _openAppBox(DatabaseService db) async {
    final box = await (await db.collection).openSmartMapBox(_boxName);
    final raw = await box.getAllValues();
    final values = <ErrorReportEntry>[];
    final unreadable = <String>[];
    raw.forEach((key, value) {
      final entry = ErrorReportEntry.tryFromJson(value);
      entry == null ? unreadable.add(key) : values.add(entry);
    });
    return _AppBox(box, values, unreadable);
  }

  static Future<void> _pruneApp() async {
    final appBox = await _openAppBox(DatabaseService());
    final keep = _sorted(appBox.values).toSet();
    final remove = [
      ...appBox.unreadable,
      for (final e in appBox.values)
        if (!keep.contains(e)) e.id,
    ];
    if (remove.isNotEmpty) await appBox.box.deleteAll(remove);
  }

  // Newest entries within the retention time, oldest first.
  static List<ErrorReportEntry> _sorted(Iterable<ErrorReportEntry> entries) {
    final cutoff = DateTime.now().toUtc().subtract(retention);
    final list = entries.where((e) => e.occurredAt.isAfter(cutoff)).toList()
      ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    return list.length <= maxEntries ? list : list.sublist(list.length - maxEntries);
  }

  static Future<List<ErrorReportEntry>> _readLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_loginKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return _sorted(decoded.whereType<Map>().map(ErrorReportEntry.tryFromJson).whereType<ErrorReportEntry>());
    } catch (_) {
      return [];
    }
  }

  static Future<void> _writeLogin(List<ErrorReportEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final kept = _sorted(entries);
    if (kept.isEmpty) {
      await prefs.remove(_loginKey);
    } else {
      await prefs.setString(_loginKey, jsonEncode(kept.map((e) => e.toJson()).toList()));
    }
  }

  // Runs changes one after the other.
  static Future<T> _withLoginLock<T>(Future<T> Function() action) {
    final result = _loginLock.then((_) => action());
    _loginLock = result.then((_) {}, onError: (_) {});
    return result;
  }
}

class _AppBox {
  final CollectionBox<Map> box;
  final List<ErrorReportEntry> values;
  final List<String> unreadable;

  _AppBox(this.box, this.values, this.unreadable);
}
