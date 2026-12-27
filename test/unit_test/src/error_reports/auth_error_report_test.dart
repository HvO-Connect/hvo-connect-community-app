import 'dart:async';
import 'dart:convert';

import 'package:app/components/http_request.dart';
import 'package:app/src/error_reports/auth_error_report.dart';
import 'package:app/src/error_reports/error_report_entry.dart';
import 'package:app/src/error_reports/error_report_store.dart';
import 'package:app/src/error_reports/error_report_target.dart';
import 'package:app/src/widgets/startup_progress.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:openid_client/openid_client.dart' show OpenIdException;
import 'package:openidconnect_platform_interface/openidconnect_platform_interface.dart'
    show AuthenticationException;
import 'package:shared_preferences/shared_preferences.dart';

const _backend = 'https://api.test.example.org';

// Error that throws in toString.
class _NastyError {
  @override
  String toString() => throw StateError('toString failed');
}

// Secure storage that never answers.
class _HangingStorage extends TestFlutterSecureStoragePlatform {
  _HangingStorage(super.data);

  @override
  Future<String?> read({required String key, required Map<String, String> options}) =>
      key == 'apiUrl' ? Completer<String?>().future : super.read(key: key, options: options);
}

String _jwt(Map<String, dynamic> payload) {
  String part(Map<String, dynamic> json) => base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${part({'alg': 'none'})}.${part(payload)}.c2ln';
}

int _secondsFromNow(Duration d) => DateTime.now().add(d).millisecondsSinceEpoch ~/ 1000;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'apiUrl': _backend});
    AuthErrorReport.resetForTest();
  });

  group('oidcErrorCode', () {
    test('OAuth-Code aus OpenIdException, Abbruch wird nicht gespeichert', () {
      expect(AuthErrorReport.oidcErrorCode(OpenIdException('invalid_client', 'x')), 'invalid_client');
      expect(AuthErrorReport.oidcErrorCode(OpenIdException('invalid_grant', 'x')), 'invalid_grant');
      expect(AuthErrorReport.oidcErrorCode(OpenIdException('access_denied', 'x')), isNull);
      expect(AuthErrorReport.oidcErrorCode(OpenIdException('Not A Code!', 'x')), 'openid_error');
    });

    test('Web: eigene Codes ja, Freitext des Providers nie', () {
      expect(AuthErrorReport.oidcErrorCode(AuthenticationException('user_closed')), isNull);
      expect(AuthErrorReport.oidcErrorCode(AuthenticationException('invalid_response')), 'invalid_response');
      expect(
        AuthErrorReport.oidcErrorCode(AuthenticationException('Invalid credentials for max@example.org')),
        'authentication_failed',
      );
    });

    test('Art der Exception', () {
      expect(AuthErrorReport.oidcErrorCode(TimeoutException('x')), 'timeout');
      expect(AuthErrorReport.oidcErrorCode(http.ClientException('x')), 'provider_unreachable');
      expect(AuthErrorReport.oidcErrorCode(const FormatException('x')), 'invalid_response');
      expect(AuthErrorReport.oidcErrorCode(StateError('x')), 'unexpected');
    });
  });

  group('Erfassen', () {
    test('Login-Fehler landet in der Login-Liste, ohne Fehlertext', () async {
      await AuthErrorReport.recordLogin(OpenIdException('invalid_client', 'Client max@example.org unknown'));

      final entries = await ErrorReportStore.loginEntries();
      expect(entries, hasLength(1));
      final e = entries.single;
      expect(e.kind, ErrorReportKind.auth);
      expect(e.path, AuthErrorReport.loginPath);
      expect(e.errorCode, 'invalid_client');
      expect(e.message, 'OpenIdException');
      expect(e.beforeLogin, isTrue);
      expect(e.backendUrl, _backend);
      expect(jsonEncode(e.toRequestJson()), isNot(contains('example.org')));
    });

    test('Abbruch durch den Nutzer wird nicht gespeichert', () async {
      await AuthErrorReport.recordLogin(OpenIdException('access_denied', null));
      await AuthErrorReport.recordLogin(AuthenticationException('user_closed'));

      expect(await ErrorReportStore.loginEntries(), isEmpty);
    });

    test('gleicher Fehler innerhalb einer Minute nur einmal', () async {
      for (var i = 0; i < 5; i++) {
        await AuthErrorReport.recordRefresh(OpenIdException('invalid_grant', null));
      }

      expect(await ErrorReportStore.loginEntries(), hasLength(1));
    });

    test('invalid_grant bei abgelaufenem Refresh-Token: normaler Betrieb, kein Eintrag', () async {
      FlutterSecureStorage.setMockInitialValues({
        'apiUrl': _backend,
        'refreshToken': _jwt({'exp': _secondsFromNow(const Duration(hours: -1))}),
      });

      await AuthErrorReport.recordRefresh(OpenIdException('invalid_grant', null));

      expect(await ErrorReportStore.loginEntries(), isEmpty);
    });

    test('invalid_grant bei noch gültigem Refresh-Token (Sitzung beendet) wird gespeichert', () async {
      FlutterSecureStorage.setMockInitialValues({
        'apiUrl': _backend,
        'refreshToken': _jwt({'exp': _secondsFromNow(const Duration(hours: 1))}),
      });

      await AuthErrorReport.recordRefresh(OpenIdException('invalid_grant', null));

      final e = (await ErrorReportStore.loginEntries()).single;
      expect(e.path, AuthErrorReport.refreshPath);
      expect(e.errorCode, 'invalid_grant');
    });

    test('Web-Refresh: Code und Status aus der Antwort des Token-Endpoints', () async {
      await AuthErrorReport.recordRefreshResponse(http.Response('{"error":"invalid_client"}', 401));

      final e = (await ErrorReportStore.loginEntries()).single;
      expect(e.errorCode, 'invalid_client');
      expect(e.statusCode, 401);
    });

    test('gescheiterter Start: Schritt im Pfad, Statuscode', () async {
      await AuthErrorReport.recordStartupFailure(StartupStep.userData, BackendStatusException(404));

      final e = (await ErrorReportStore.loginEntries()).single;
      expect(e.path, '/startup/userData');
      expect(e.statusCode, 404);
      expect(e.errorCode, 'startup_failed');
    });

    test('Netzwerkfehler zählen nicht als gescheiterter Start', () async {
      await AuthErrorReport.recordStartupFailure(StartupStep.userData, Exception('Network error – possibly offline'));
      await AuthErrorReport.recordStartupFailure(StartupStep.templates, Exception('Request timeout'));
      await AuthErrorReport.recordStartupFailure(StartupStep.vehicles, TimeoutException('x'));

      expect(await ErrorReportStore.loginEntries(), isEmpty);
    });

    test('ohne Backend-Adresse kein Eintrag', () async {
      FlutterSecureStorage.setMockInitialValues({});

      await AuthErrorReport.recordLogin(OpenIdException('invalid_client', null));

      expect(await ErrorReportStore.loginEntries(), isEmpty);
    });
  });

  group('rein passiv', () {
    test('Erfassen wirft nie, auch wenn der Fehler selbst kaputt ist', () async {
      await AuthErrorReport.recordLogin(_NastyError());
      await AuthErrorReport.recordRefresh(_NastyError());
      await AuthErrorReport.recordStartupFailure(StartupStep.userData, _NastyError());
      await AuthErrorReport.recordRefreshResponse(http.Response('kein json', 500));

      expect(ErrorReportTarget.e2eeErrorCode(_NastyError()), isNull);
      final target = ErrorReportTarget.forEndpoint('GET', '/protocol/1')!;
      target.recordE2ee('x', _NastyError());
      target.recordServerError(http.Response('kein json', 500));
      target.recordTimeout();
    });

    test('Login-Hilfen werfen auch bei ungewöhnlichen URLs nicht', () {
      ErrorReportStore.recordLoginResponse(http.Response('', 500), 'GET', Uri.parse('mailto:a'));
      ErrorReportStore.recordLoginTimeout('GET', Uri.parse('mailto:a'));
    });

    test('hängender Speicher hält den Aufrufer höchstens 2 s auf', () async {
      FlutterSecureStoragePlatform.instance = _HangingStorage({});
      final watch = Stopwatch()..start();

      await AuthErrorReport.recordLogin(OpenIdException('invalid_client', null));

      expect(watch.elapsed, lessThan(const Duration(seconds: 3)));
    });
  });
}
