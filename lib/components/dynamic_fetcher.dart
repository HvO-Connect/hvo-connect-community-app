import 'dart:convert';
import 'package:app/components/http_request.dart';

class DynamicFetcher {
  final String endpoint;
  int currentPage = 0;
  bool hasMore = true;
  bool isSearching = false;
  String searchQuery = '';

  DynamicFetcher({required this.endpoint});

  void resetPagination() {
    currentPage = 0;
    hasMore = true;
  }

  void startSearch(String query) {
    searchQuery = query;
    isSearching = true;
    resetPagination();
  }

  void clearSearch() {
    searchQuery = '';
    isSearching = false;
    resetPagination();
  }

  Future<List<Map<String, dynamic>>> fetchNextPage({bool statusFilter = false, int status = 1, bool draftFilter = false}) async {
    if (!hasMore) return [];

    late final response;

    final queryParams = <String>[];
    if (isSearching && searchQuery.isNotEmpty) {
      queryParams.add('searchQuery=$searchQuery');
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
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      currentPage++;

      if (data.length < 10) {
        hasMore = false;
      }

      final List<Map<String, dynamic>> combinedData = [];
      for (final protocol in data) {
        //final templateData = await FillableTemplateSaver().getTemplateById(protocol['protocolModel']['id']);
        combinedData.add({
          'protocol': Map<String, dynamic>.from(protocol),
        });
      }

      return combinedData;


      //return data.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      throw Exception('Error fetching data: ${response.statusCode}');
    }
  }
}
