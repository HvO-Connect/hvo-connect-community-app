// Models for sharing a protocol with a link and an access code.
// The server never stores the access code.
library;

DateTime _parseUtc(dynamic value) => DateTime.parse(value.toString()).toUtc();

class ShareConfig {
  final bool enabled;
  final int validityMinutes;
  final int maxDownloads;

  const ShareConfig({
    required this.enabled,
    required this.validityMinutes,
    required this.maxDownloads,
  });

  static const ShareConfig disabled =
      ShareConfig(enabled: false, validityMinutes: 0, maxDownloads: 0);

  factory ShareConfig.fromJson(Map<String, dynamic> json) => ShareConfig(
        enabled: json['enabled'] == true,
        validityMinutes: (json['validityMinutes'] as num?)?.toInt() ?? 0,
        maxDownloads: (json['maxDownloads'] as num?)?.toInt() ?? 0,
      );
}

// A new share. The access code is only available here.
class CreatedProtocolShare {
  final String id;
  final String kennung;
  final String code;
  final String link;
  final DateTime expiresAt;
  final int maxDownloads;

  const CreatedProtocolShare({
    required this.id,
    required this.kennung,
    required this.code,
    required this.link,
    required this.expiresAt,
    required this.maxDownloads,
  });

  factory CreatedProtocolShare.fromJson(Map<String, dynamic> json) => CreatedProtocolShare(
        id: json['id'].toString(),
        kennung: json['kennung'].toString(),
        code: json['code'].toString(),
        link: json['link'].toString(),
        expiresAt: _parseUtc(json['expiresAt']),
        maxDownloads: (json['maxDownloads'] as num).toInt(),
      );
}

// An active share without its access code.
class ProtocolShareSummary {
  final String id;
  final String kennung;
  final DateTime createdAt;
  final DateTime expiresAt;
  final int maxDownloads;
  final int downloadCount;

  const ProtocolShareSummary({
    required this.id,
    required this.kennung,
    required this.createdAt,
    required this.expiresAt,
    required this.maxDownloads,
    required this.downloadCount,
  });

  int get remainingDownloads => (maxDownloads - downloadCount).clamp(0, maxDownloads);

  bool isActive(DateTime now) => expiresAt.isAfter(now) && remainingDownloads > 0;

  factory ProtocolShareSummary.fromJson(Map<String, dynamic> json) => ProtocolShareSummary(
        id: json['id'].toString(),
        kennung: json['kennung'].toString(),
        createdAt: _parseUtc(json['createdAt']),
        expiresAt: _parseUtc(json['expiresAt']),
        maxDownloads: (json['maxDownloads'] as num).toInt(),
        downloadCount: (json['downloadCount'] as num).toInt(),
      );
}

// Access code stored on this device until the share expires.
class StoredShareCode {
  final String shareId;
  final String kennung;
  final String code;
  final String link;
  final DateTime expiresAt;

  const StoredShareCode({
    required this.shareId,
    required this.kennung,
    required this.code,
    required this.link,
    required this.expiresAt,
  });

  factory StoredShareCode.fromCreated(CreatedProtocolShare share) => StoredShareCode(
        shareId: share.id,
        kennung: share.kennung,
        code: share.code,
        link: share.link,
        expiresAt: share.expiresAt,
      );

  factory StoredShareCode.fromJson(Map<String, dynamic> json) => StoredShareCode(
        shareId: json['shareId'].toString(),
        kennung: json['kennung'].toString(),
        code: json['code'].toString(),
        link: json['link'].toString(),
        expiresAt: _parseUtc(json['expiresAt']),
      );

  Map<String, dynamic> toJson() => {
        'shareId': shareId,
        'kennung': kennung,
        'code': code,
        'link': link,
        'expiresAt': expiresAt.toIso8601String(),
      };
}

// Splits the code into groups of five.
String formatShareCode(String code) {
  final clean = code.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
  final groups = <String>[];
  for (var i = 0; i < clean.length; i += 5) {
    groups.add(clean.substring(i, i + 5 > clean.length ? clean.length : i + 5));
  }
  return groups.join('-');
}

// Remaining time as "1:42:10" or "42:10". Never negative.
String formatRemainingTime(Duration remaining) {
  final total = remaining.isNegative ? 0 : remaining.inSeconds;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}
