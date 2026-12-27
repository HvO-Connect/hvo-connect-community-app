import 'dart:async';
import 'dart:convert';

import 'package:app/components/app_logger.dart';
import 'package:app/components/http_request.dart';
import 'package:app/src/error_reports/error_report_entry.dart';
import 'package:app/src/error_reports/error_report_store.dart';
import 'package:app/src/error_reports/error_report_target.dart';
import 'package:app/src/secure_store.dart';
import 'package:app/src/widgets/startup_progress.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;
import 'package:jose/jose.dart';
import 'package:openid_client/openid_client.dart' show OpenIdException;
import 'package:openidconnect_platform_interface/openidconnect_platform_interface.dart'
    show AuthenticationException;

class AuthErrorReport {
  AuthErrorReport._();

  static const String loginPath = '/oidc/login';
  static const String refreshPath = '/oidc/refresh';

  static const Duration _maxWait = Duration(seconds: 2);

  // Errors within this time are only stored once.
  static const Duration _dedupWindow = Duration(minutes: 1);
  static final Map<String, DateTime> _recent = {};

  @visibleForTesting
  static void resetForTest() => _recent.clear();

  static final RegExp _codePattern = RegExp(r'^[a-z][a-z0-9_]{0,63}$');

  // Stores an error of the login.
  static Future<void> recordLogin(Object error, {String? errorCode}) => _passive(() async {
        final code = errorCode ?? oidcErrorCode(error);
        if (code == null) return;
        await _record(path: loginPath, errorCode: code, message: error.runtimeType.toString());
      });

  // Stores an error of the token refresh. Expired sessions are left out.
  static Future<void> recordRefresh(Object error) => _passive(() async {
        final code = oidcErrorCode(error);
        if (code == null) return;
        if (code == 'invalid_grant' && await _refreshTokenExpired()) return;
        await _record(path: refreshPath, errorCode: code, message: error.runtimeType.toString());
      });

  // Web: stores an error of the token refresh.
  static Future<void> recordRefreshResponse(http.Response response) => _passive(() async {
        final code = _oauthErrorCode(response.body) ?? 'http_error';
        if (code == 'invalid_grant' && await _refreshTokenExpired()) return;
        await _record(path: refreshPath, errorCode: code, statusCode: response.statusCode);
      });

  // Stores a failed app start. Network errors are left out.
  static Future<void> recordStartupFailure(StartupStep step, Object error) => _passive(() async {
        if (_isConnectivityError(error)) return;
        await _record(
          path: '/startup/${step.name}',
          errorCode: ErrorReportTarget.e2eeErrorCode(error) ?? 'startup_failed',
          statusCode: error is BackendStatusException ? error.statusCode : null,
          message: error.runtimeType.toString(),
        );
      });

  // Errors while storing are only logged and never block the caller.
  static Future<void> _passive(Future<void> Function() action) async {
    try {
      await action().timeout(_maxWait);
    } catch (e) {
      AppLogger.w('[ErrorReport] auth error not recorded: ${e.runtimeType}');
    }
  }

  // Null means that the error is not stored.
  static String? oidcErrorCode(Object error) {
    if (error is OpenIdException) {
      if (error.code == 'access_denied') return null;
      final code = error.code;
      return code != null && _codePattern.hasMatch(code) ? code : 'openid_error';
    }
    if (error is AuthenticationException) {
      final message = error.errorMessage;
      if (message == 'user_closed') return null;
      return message != null && _codePattern.hasMatch(message) ? message : 'authentication_failed';
    }
    if (error is TimeoutException) return 'timeout';
    if (error is http.ClientException) return 'provider_unreachable';
    if (error is FormatException) return 'invalid_response';
    return 'unexpected';
  }

  static String? _oauthErrorCode(String body) {
    try {
      final json = jsonDecode(body);
      final code = json is Map ? json['error'] : null;
      return code is String && _codePattern.hasMatch(code) ? code : null;
    } catch (_) {
      return null;
    }
  }

  // Whether the refresh token has expired. False if this is unknown.
  static Future<bool> _refreshTokenExpired() async {
    try {
      final token = await SecureStore.read(key: 'refreshToken');
      if (token == null || token.isEmpty) return false;
      final expiry = JsonWebToken.unverified(token).claims.expiry;
      return expiry != null && expiry.isBefore(DateTime.now());
    } catch (_) {
      return false;
    }
  }

  // Whether the error is a network problem.
  static bool _isConnectivityError(Object error) {
    if (error is TimeoutException || error is http.ClientException) return true;
    final text = error.toString();
    return text.contains('Network error') ||
        text.contains('Request timeout') ||
        text.contains('Backend unreachable');
  }

  static Future<void> _record({
    required String path,
    required String errorCode,
    int? statusCode,
    String? message,
  }) async {
    final key = '$path|$errorCode|$statusCode';
    final now = DateTime.now();
    final last = _recent[key];
    if (last != null && now.difference(last) < _dedupWindow) return;
    _recent[key] = now;

    final backendUrl = (await SecureStore.read(key: 'apiUrl'))?.trim();
    if (backendUrl == null || backendUrl.isEmpty) return;
    await ErrorReportStore.recordLogin(
      kind: ErrorReportKind.auth,
      path: path,
      backendUrl: backendUrl,
      statusCode: statusCode,
      errorCode: errorCode,
      message: message,
    );
  }
}
