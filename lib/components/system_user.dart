import 'dart:convert';
import 'package:app/components/http_request.dart';
import 'package:app/src/role-checker/user_data.dart';

class SystemUserHandler {
  final HttpRequest _apiService = HttpRequest();
  Future<List<SystemUser>> getUserAcrossSystem(String name, {String? groupId}) async {
    try {
      final queryParameters = [
        'nameStartsWith=$name',
        if (groupId != null) 'groupId=$groupId',
      ].join('&');

      final response = await _apiService.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/system/entities/users?$queryParameters',
      );
      if (response.statusCode == 200) {
        final List<dynamic> decoded = jsonDecode(response.body);
        return decoded.map((json) => SystemUser.fromJson(json)).toList();
      } else {
        throw Exception("Error fetching members");
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<SystemUser>> getUsersForApplicationRole(String roleId) async {
    try {
      final response = await _apiService.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/system/roles/$roleId/users',
      );
      if (response.statusCode == 200) {
        final List<dynamic> decoded = jsonDecode(response.body);
        return decoded.map((json) => SystemUser.fromJson(json)).toList();
      } else {
        throw Exception("Error fetching members");
      }
    } catch (e) {
      rethrow;
    }
  }
}