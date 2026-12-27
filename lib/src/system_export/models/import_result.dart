// Result of a system import.
class ImportResult {
  final bool success;
  final String? message;
  final Map<String, dynamic>? details;

  const ImportResult({
    required this.success,
    this.message,
    this.details,
  });

  factory ImportResult.fromJson(Map<String, dynamic> json) {
    return ImportResult(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      details: json['details'] as Map<String, dynamic>?,
    );
  }
}
