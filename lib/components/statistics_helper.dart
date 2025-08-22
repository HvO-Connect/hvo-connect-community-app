import 'dart:convert';

import 'package:app/components/http_request.dart';

class StatisticHelper {
  Future<Map<String, dynamic>?> fetchStatistics({
    required String templateId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    String endpoint = '/statistic/$templateId';
    if (startDate != null && endDate != null){
      final String startStr = Uri.encodeComponent(startDate.toIso8601String());
      final String endStr = Uri.encodeComponent(endDate.toIso8601String());
      endpoint = '/statistic/$templateId?startTime=$startStr&endTime=$endStr';
    }

    try {
      final response = await HttpRequest().sendRequest(
        method: HttpMethod.GET,
        endpoint: endpoint,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (_) {}

    return null;
  }
}
