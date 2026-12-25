import 'dart:async';
import 'dart:convert';

import 'package:app/src/error_reports/error_report_entry.dart';
import 'package:app/src/error_reports/error_report_store.dart';
import 'package:http/http.dart' as http;
import 'package:libsignal_protocol_dart/libsignal_protocol_dart.dart';

class ErrorReportTarget {
  // Only used as a label in the report.
  final String method;

  // Path without the version.
  final String path;

  ErrorReportTarget._(this.method, this.path);

  // Null for the error report endpoints, so a failed report is not stored again.
  static ErrorReportTarget? forEndpoint(String method, String normalizedEndpoint) {
    if (normalizedEndpoint.startsWith('/error-report')) return null;
    return ErrorReportTarget._(method, normalizedEndpoint);
  }

  void recordServerError(http.Response response) => _passive(() => ErrorReportStore.recordApp(
        kind: ErrorReportKind.serverError,
        method: method,
        path: path,
        statusCode: response.statusCode,
        traceId: _traceId(response),
      ));

  void recordTimeout() =>
      _passive(() => ErrorReportStore.recordApp(kind: ErrorReportKind.timeout, method: method, path: path));

  void recordE2ee(String errorCode, Object? error, [int? statusCode]) => _passive(() => ErrorReportStore.recordApp(
        kind: ErrorReportKind.e2ee,
        method: method,
        path: path,
        statusCode: statusCode,
        errorCode: errorCode,
        message: error?.toString(),
      ));

  static void _passive(Future<void> Function() record) {
    try {
      unawaited(record().catchError((Object _) {}));
    } catch (_) {}
  }

  // Fixed code for known encryption errors, null for all others.
  static String? e2eeErrorCode(Object error) {
    try {
      return _e2eeErrorCode(error);
    } catch (_) {
      return null;
    }
  }

  static String? _e2eeErrorCode(Object error) {
    if (error is NoSessionException) return 'signal_no_session';
    if (error is UntrustedIdentityException) return 'signal_untrusted_identity';
    final typeName = error.runtimeType.toString();
    if (typeName == 'InvalidMessageException' || typeName == 'InvalidMacException') return 'signal_invalid_message';
    if (error is DuplicateMessageException) return 'signal_duplicate_message';
    if (error is InvalidKeyException || error is InvalidKeyIdException) return 'signal_invalid_key';

    final message = error.toString();
    if (message.contains('E2EE device registration not ready')) return 'device_registration_not_ready';
    if (message.contains('E2EE session could not be established')) return 'session_not_established';
    if (message.contains('e2ee_server_user_id') ||
        message.contains('e2ee_server_device_id') ||
        message.contains('E2EE serverUserId missing')) {
      return 'server_identity_missing';
    }
    if (message.contains('E2EE senderDeviceId invalid') ||
        message.contains('E2EE recipientDeviceId invalid') ||
        message.contains('E2EE recipientUserId missing')) {
      return 'send_context_invalid';
    }
    if (message.contains('E2EE encryption returned empty ciphertext') ||
        message.contains('E2EE ciphertext body is empty') ||
        message.contains('Unsupported Signal ciphertext type')) {
      return 'encryption_failed';
    }
    return null;
  }

  // Trace ID of an error response.
  static String? _traceId(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body['traceId'] is String) return body['traceId'] as String;
    } catch (_) {}
    return null;
  }
}
