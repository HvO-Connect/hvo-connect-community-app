// Metadata of a system export.
class ExportMetadata {
  final String id;
  final String objectName;
  final DateTime createdAt;
  final String scope;
  final String status; // "pending", "completed" or "failed"
  final int? size;

  const ExportMetadata({
    required this.id,
    required this.objectName,
    required this.createdAt,
    required this.scope,
    required this.status,
    this.size,
  });

  bool get isPending => status == 'pending';
  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';

  factory ExportMetadata.fromJson(Map<String, dynamic> json) {
    return ExportMetadata(
      id: json['objectName'] as String,
      objectName: json['objectName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      scope: json['scope'] as String,
      status: json['status'] as String,
      size: json['objectSize'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'objectName': objectName,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'scope': scope,
      'status': status,
      if (size != null) 'size': size,
    };
  }
}
