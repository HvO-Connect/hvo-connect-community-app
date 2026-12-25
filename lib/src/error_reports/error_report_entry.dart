enum ErrorReportKind { serverError, timeout, e2ee, auth }

// A collected error. Contains no request or response content and no user ID.
class ErrorReportEntry {
  final String id;
  final DateTime occurredAt;
  final ErrorReportKind kind;
  final bool beforeLogin;
  final String? method;

  // Path or URL without query.
  final String path;
  final int? statusCode;
  final String? errorCode;
  final String? message;
  final String? traceId;

  // Only for login errors: backend that receives the report.
  final String? backendUrl;

  ErrorReportEntry({
    required this.id,
    required this.occurredAt,
    required this.kind,
    required this.path,
    this.beforeLogin = false,
    this.method,
    this.statusCode,
    this.errorCode,
    this.message,
    this.traceId,
    this.backendUrl,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'occurredAt': occurredAt.toUtc().toIso8601String(),
        'kind': kind.name,
        'beforeLogin': beforeLogin,
        'method': method,
        'path': path,
        'statusCode': statusCode,
        'errorCode': errorCode,
        'message': message,
        'traceId': traceId,
        'backendUrl': backendUrl,
      };

  // Format sent to the backend.
  Map<String, dynamic> toRequestJson() => {
        'occurredAt': occurredAt.toUtc().toIso8601String(),
        'kind': kind.name,
        'beforeLogin': beforeLogin,
        'method': method,
        'path': path,
        'statusCode': statusCode,
        'errorCode': errorCode,
        'message': message,
        'traceId': traceId,
      };

  // Null if the entry cannot be read.
  static ErrorReportEntry? tryFromJson(Map json) {
    try {
      final kind = ErrorReportKind.values.asNameMap()[json['kind']];
      final occurredAt = DateTime.tryParse(json['occurredAt']?.toString() ?? '');
      final id = json['id']?.toString();
      final path = json['path']?.toString();
      if (kind == null || occurredAt == null || id == null || path == null) return null;
      return ErrorReportEntry(
        id: id,
        occurredAt: occurredAt,
        kind: kind,
        beforeLogin: json['beforeLogin'] == true,
        method: json['method']?.toString(),
        path: path,
        statusCode: json['statusCode'] is int ? json['statusCode'] as int : null,
        errorCode: json['errorCode']?.toString(),
        message: json['message']?.toString(),
        traceId: json['traceId']?.toString(),
        backendUrl: json['backendUrl']?.toString(),
      );
    } catch (_) {
      return null;
    }
  }
}
