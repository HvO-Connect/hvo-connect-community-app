import 'dart:convert';

import 'package:app/components/http_request.dart';
import 'package:app/components/time/local_date_time.dart';

class StatisticHelper {
  Future<Map<String, dynamic>?> fetchStatistics({
    required String templateId,
    DateTime? startDate,
    DateTime? endDate,
    bool? onlyOwnGroup,
  }) async {
    String endpoint = '/statistic/$templateId';
    final params = <String>[];
    if (startDate != null && endDate != null) {
      final String startStr = Uri.encodeComponent(LocalDateTimeCodec.encodeDateTime(startDate));
      final String endStr = Uri.encodeComponent(LocalDateTimeCodec.encodeDateTime(endDate));
      params.add('startTime=$startStr');
      params.add('endTime=$endStr');
    }
    if (onlyOwnGroup == true) params.add('onlyOwnGroup=true');
    if (params.isNotEmpty) endpoint = '/statistic/$templateId?${params.join('&')}';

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

  Future<Map<String, dynamic>?> fetchDashboard({required String range}) async {
    try {
      final response = await HttpRequest().sendRequest(
        method: HttpMethod.GET,
        endpoint: '/statistic/dashboard?range=$range',
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (_) {}

    return null;
  }

  // Loads the statistics of a single field.
  Future<Map<String, dynamic>?> fetchFieldStatistics({
    required String templateId,
    required String fieldId,
    required DateTime startDate,
    required DateTime endDate,
    bool? onlyOwnGroup,
  }) async {
    final String startStr = Uri.encodeComponent(LocalDateTimeCodec.encodeDateTime(startDate));
    final String endStr = Uri.encodeComponent(LocalDateTimeCodec.encodeDateTime(endDate));
    final params = <String>['startTime=$startStr', 'endTime=$endStr'];
    if (onlyOwnGroup == true) params.add('onlyOwnGroup=true');
    final String endpoint = '/statistic/$templateId/field/$fieldId?${params.join('&')}';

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

  // Loads protocols with a specific field value.
  Future<Map<String, dynamic>?> fetchProtocolsByFieldValue({
    required String templateId,
    required String fieldId,
    required String fieldValue,
    DateTime? startDate,
    DateTime? endDate,
    int page = 0,
    int pageSize = 50,
    bool? onlyOwnGroup,
  }) async {
    final String encodedValue = Uri.encodeComponent(fieldValue);
    final params = <String>['page=$page', 'pageSize=$pageSize'];
    if (startDate != null && endDate != null) {
      final String startStr = Uri.encodeComponent(LocalDateTimeCodec.encodeDateTime(startDate));
      final String endStr = Uri.encodeComponent(LocalDateTimeCodec.encodeDateTime(endDate));
      params.add('startTime=$startStr');
      params.add('endTime=$endStr');
    }
    if (onlyOwnGroup == true) params.add('onlyOwnGroup=true');
    String endpoint = '/statistic/$templateId/field/$fieldId/value/$encodedValue?${params.join('&')}';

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

  Future<Map<String, dynamic>?> fetchOdometerStatistics({
    required String templateId,
    required String vehicle,
    required DateTime startDate,
    required DateTime endDate,
    bool? onlyOwnGroup,
  }) async {
    final String startStr = Uri.encodeComponent(LocalDateTimeCodec.encodeDateTime(startDate));
    final String endStr = Uri.encodeComponent(LocalDateTimeCodec.encodeDateTime(endDate));
    final String vehicleStr = Uri.encodeComponent(vehicle);
    final params = <String>[
      'templateId=$templateId',
      'vehicle=$vehicleStr',
      'startTime=$startStr',
      'endTime=$endStr',
    ];
    if (onlyOwnGroup == true) params.add('onlyOwnGroup=true');
    final String endpoint = '/statistic/odometer?${params.join('&')}';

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

  // Compares two time periods.
  Future<Map<String, dynamic>?> compareTimePeriods({
    required String templateId,
    required DateTime period1Start,
    required DateTime period1End,
    required DateTime period2Start,
    required DateTime period2End,
    bool? onlyOwnGroup,
  }) async {
    try {
      final results = await Future.wait([
        fetchStatistics(
          templateId: templateId,
          startDate: period1Start,
          endDate: period1End,
          onlyOwnGroup: onlyOwnGroup,
        ),
        fetchStatistics(
          templateId: templateId,
          startDate: period2Start,
          endDate: period2End,
          onlyOwnGroup: onlyOwnGroup,
        ),
      ]);

      final period1Stats = results[0];
      final period2Stats = results[1];

      if (period1Stats == null || period2Stats == null) {
        return null;
      }

      final count1 = (period1Stats['count'] as num?) ?? 0;
      final count2 = (period2Stats['count'] as num?) ?? 0;
      final avgPerDay1 = (period1Stats['averagePerDay'] as num?) ?? 0;
      final avgPerDay2 = (period2Stats['averagePerDay'] as num?) ?? 0;

      return {
        'period1': {
          'startDate': LocalDateTimeCodec.encodeDateTime(period1Start),
          'endDate': LocalDateTimeCodec.encodeDateTime(period1End),
          'statistics': period1Stats,
        },
        'period2': {
          'startDate': LocalDateTimeCodec.encodeDateTime(period2Start),
          'endDate': LocalDateTimeCodec.encodeDateTime(period2End),
          'statistics': period2Stats,
        },
        'comparison': {
          'countDifference': count2 - count1,
          'countPercentageChange': count1 > 0
              ? ((count2 - count1) / count1 * 100).toStringAsFixed(1)
              : 'N/A',
          'avgPerDayDifference': (avgPerDay2 - avgPerDay1).toStringAsFixed(2),
          'avgPerDayPercentageChange': avgPerDay1 > 0
              ? (((avgPerDay2 as double) - (avgPerDay1 as double)) / (avgPerDay1) * 100).toStringAsFixed(1)
              : 'N/A',
        },
      };
    } catch (_) {}

    return null;
  }
}
