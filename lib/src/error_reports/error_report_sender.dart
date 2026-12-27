import 'dart:convert';

import 'package:app/components/app_logger.dart';
import 'package:app/components/http_request.dart';
import 'package:app/src/error_reports/error_report_entry.dart';
import 'package:app/src/error_reports/error_report_store.dart';
import 'package:app/src/secure_store.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

class ErrorReportSender {
  ErrorReportSender._();

  static const Duration _loginTimeout = Duration(seconds: 10);

  // Number of errors that would be sent.
  static Future<int> countApp() async => (await _appBatch()).length;

  static Future<int> countLogin() async => (await ErrorReportStore.loginEntries()).length;

  static Future<bool> sendApp({String? phoneNumber, String? comment, String? locale}) async {
    final List<ErrorReportEntry> batch;
    try {
      batch = await _appBatch();
      if (batch.isEmpty) return true;

      await HttpRequest(timeout: const Duration(seconds: 15)).sendRequest(
        method: HttpMethod.POST,
        endpoint: '/error-report/app',
        data: {
          ...await _clientInfo(locale: locale, backendUrl: await _currentBackendUrl()),
          'phoneNumber': _blankToNull(phoneNumber),
          'comment': _blankToNull(comment),
          'entries': batch.map((e) => e.toRequestJson()).toList(),
        },
      );
    } catch (e) {
      AppLogger.w('[ErrorReport] sending app report failed: $e');
      return false;
    }

    final sent = batch.map((e) => e.id).toSet();
    await ErrorReportStore.removeApp(sent);
    await ErrorReportStore.removeLogin(sent);
    return true;
  }

  // Every error is sent to the backend where it occurred.
  static Future<bool> sendLogin({String? locale}) async {
    final entries = await ErrorReportStore.loginEntries();
    if (entries.isEmpty) return true;

    final byBackend = <String, List<ErrorReportEntry>>{};
    for (final entry in entries) {
      final backend = _normalizeUrl(entry.backendUrl);
      if (backend == null) continue;
      byBackend.putIfAbsent(backend, () => []).add(entry);
    }

    var allSent = true;
    for (final MapEntry(key: backend, value: group) in byBackend.entries) {
      try {
        final response = await http
            .post(
              Uri.parse('$backend/v1/error-report/login'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                ...await _clientInfo(locale: locale, backendUrl: backend),
                'entries': group.map((e) => e.toRequestJson()).toList(),
              }),
            )
            .timeout(_loginTimeout);
        if (response.statusCode < 200 || response.statusCode >= 300) {
          AppLogger.w('[ErrorReport] sending login report failed: ${response.statusCode}');
          allSent = false;
          continue;
        }
        await ErrorReportStore.removeLogin(group.map((e) => e.id));
      } catch (e) {
        AppLogger.w('[ErrorReport] sending login report failed: $e');
        allSent = false;
      }
    }
    return allSent;
  }

  // Newest errors up to the maximum. The rest is sent next time.
  static Future<List<ErrorReportEntry>> _appBatch() async {
    final backend = await _currentBackendUrl();
    final entries = [
      ...await ErrorReportStore.appEntries(),
      ...(await ErrorReportStore.loginEntries()).where((e) => _normalizeUrl(e.backendUrl) == backend),
    ]..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    const max = ErrorReportStore.maxEntries;
    return entries.length <= max ? entries : entries.sublist(entries.length - max);
  }

  static Future<String?> _currentBackendUrl() async => _normalizeUrl(await SecureStore.read(key: 'apiUrl'));

  static String? _normalizeUrl(String? url) {
    final trimmed = url?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed.endsWith('/') ? trimmed.substring(0, trimmed.length - 1) : trimmed;
  }

  static String? _blankToNull(String? value) => value == null || value.trim().isEmpty ? null : value.trim();

  static Future<Map<String, dynamic>> _clientInfo({String? locale, String? backendUrl}) async {
    String? appVersion;
    String? buildNumber;
    try {
      final info = await PackageInfo.fromPlatform();
      appVersion = info.version;
      buildNumber = info.buildNumber;
    } catch (_) {}

    final device = await _deviceInfo();
    return {
      'appVersion': appVersion,
      'buildNumber': buildNumber,
      'platform': device.platform,
      'osVersion': device.osVersion,
      'deviceModel': device.model,
      'locale': locale ?? PlatformDispatcher.instance.locale.toLanguageTag(),
      'backendUrl': backendUrl,
    };
  }

  static Future<({String platform, String? osVersion, String? model})> _deviceInfo() async {
    final plugin = DeviceInfoPlugin();
    try {
      if (kIsWeb) {
        final info = await plugin.webBrowserInfo;
        return (platform: 'web', osVersion: info.platform, model: info.browserName.name);
      }
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final info = await plugin.androidInfo;
          return (
            platform: 'android',
            osVersion: 'Android ${info.version.release} (SDK ${info.version.sdkInt})',
            model: '${info.manufacturer} ${info.model}',
          );
        case TargetPlatform.iOS:
          final info = await plugin.iosInfo;
          return (platform: 'ios', osVersion: '${info.systemName} ${info.systemVersion}', model: info.utsname.machine);
        default:
          return (platform: defaultTargetPlatform.name, osVersion: null, model: null);
      }
    } catch (_) {
      return (platform: kIsWeb ? 'web' : defaultTargetPlatform.name, osVersion: null, model: null);
    }
  }
}
