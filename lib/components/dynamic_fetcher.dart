import 'dart:convert';
import 'package:app/components/http_request.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:http/src/response.dart';

class DynamicFetcher {
  final String endpoint;
  final bool Function()? isStillNeeded;
  int currentPage = 0;
  bool hasMore = true;
  bool isSearching = false;
  String searchQuery = '';

  DynamicFetcher({required this.endpoint, this.isStillNeeded});

  void resetPagination() {
    currentPage = 0;
    hasMore = true;
  }

  // The search term is sent in lower case and URL encoded.
  void startSearch(String query) {
    searchQuery = query.toLowerCase();
    isSearching = true;
    resetPagination();
  }

  void clearSearch() {
    searchQuery = '';
    isSearching = false;
    resetPagination();
  }

  Future<List<Map<String, dynamic>>> fetchNextPage({
    DateTime? dateFrom,
    DateTime? dateTo,
    int? state,
    String? groupId,
    String? templateId,
    bool statusFilter = false,
    int status = 1,
    bool draftFilter = false,
  }) async {
    if (!hasMore) return [];

    late final Response response;

    final queryParams = <String>[];
    if (isSearching && searchQuery.isNotEmpty) {
      queryParams.add('searchQuery=${Uri.encodeQueryComponent(searchQuery)}');
    }
    if (dateFrom != null) {
      queryParams.add('dateFrom=${LocalDateTimeCodec.encodeDateTime(dateFrom)}');
    }
    if (dateTo != null) {
      queryParams.add('dateTo=${LocalDateTimeCodec.encodeDateTime(dateTo)}');
    }
    if (state != null) {
      queryParams.add('state=$state');
    }
    if (groupId != null && groupId.isNotEmpty) {
      queryParams.add('groupId=${Uri.encodeQueryComponent(groupId)}');
    }
    if (templateId != null && templateId.isNotEmpty) {
      queryParams.add('templateId=${Uri.encodeQueryComponent(templateId)}');
    }

    if (statusFilter) {
      queryParams.add('state=$status');
    }

    if (draftFilter) {
      queryParams.add('markAsDraft=false');
    }

    queryParams.add('page=$currentPage');

    final baseEndpoint = isSearching ? '$endpoint/search' : endpoint;
    final fullEndpoint = '$baseEndpoint?${queryParams.join('&')}';

    response = await HttpRequest().sendRequest(
      method: HttpMethod.GET,
      endpoint: fullEndpoint,
      isStillNeeded: isStillNeeded,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      currentPage++;

      if (data.length < 10) {
        hasMore = false;
      }

      final List<Map<String, dynamic>> combinedData = [];
      for (final protocol in data) {
        combinedData.add({
          'protocol': Map<String, dynamic>.from(protocol),
        });
      }

      return combinedData;
    } else {
      throw Exception('Error fetching data: ${response.statusCode}');
    }


  }
}
