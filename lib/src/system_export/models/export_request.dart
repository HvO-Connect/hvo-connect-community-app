import 'package:app/components/time/local_date_time.dart';

// Request for a new system export.
class ExportRequest {
  // "groups" or "all"
  final String scope;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final bool includeTemplates;
  final bool includeProtocols;

  const ExportRequest({
    required this.scope,
    this.dateFrom,
    this.dateTo,
    this.includeTemplates = true,
    this.includeProtocols = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'scope': scope,
      if (dateFrom != null) 'dateFrom': _encodeDay(dateFrom!),
      if (dateTo != null) 'dateTo': _encodeDay(dateTo!),
      'includeTemplates': includeTemplates,
      'includeProtocols': includeProtocols,
    };
  }

  static String _encodeDay(DateTime day) =>
      LocalDateTimeCodec.encodeDateTime(DateTime(day.year, day.month, day.day));
}
