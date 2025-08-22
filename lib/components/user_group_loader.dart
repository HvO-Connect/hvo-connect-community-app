import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app/components/http_request.dart';
import 'package:app/src/secure_store.dart';
import 'package:app/src/db/database_service.dart';

class UserGroupLoader{
  final HttpRequest _apiService = HttpRequest();
  final databaseService = DatabaseService();

  Future<List<Map<String, String>>> fetchUsers([String? placeholder]) async {
    final coll = await DatabaseService().collection;
    final box = await coll.openSmartMapBox('user_in_own_groups');

    final keys = await box.getAllKeys();
    final users = <Map<String, String>>[];

    if (placeholder != null){
      users.add({
        'id': 'default',
        'fullName': placeholder,
      });
    }

    for (var key in keys) {
      final user = await box.get(key);
      if (user != null) {
        users.add({
          'id': user['id'],
          'username': '${user['username']}',
        });
      }
    }

    return users;
  }

  Future<void> loadUsersInGroups() async {
    try {
      final groups = await SecureStore.read(key: "groupIds");

      final decodedGroups = groups != null
          ? jsonDecode(groups) as List
          : [];

      final List<String> groupIds = decodedGroups.map((e) => e['id'].toString()).toList();
      final fetchedUsers = await fetchUsersInGroups(groupIds);

      if (fetchedUsers.isNotEmpty) {
        final coll = await DatabaseService().collection;
        final box = await coll.openSmartMapBox('user_in_own_groups');
        await box.clear();
        for (final user in fetchedUsers) {
          await box.put(user['id'], user);
        }
      }

    } catch (e) {
      throw Exception("No Groups from backend fetchable");
    }
  }

  Future<List<String>> fetchUserGroup(BuildContext context) async {
    final groups = await SecureStore.read(key: "groupIds");
    List<String> groupNames = [];
    final decodedGroups = groups != null
        ? jsonDecode(groups) as List
        : [];

    for (var groupEntry in decodedGroups) {
      final name = groupEntry["id"];
      if (name != null) {
        groupNames.add(name);
      }
    }
    return groupNames;
  }

  Future<List<Map<String, dynamic>>> fetchUsersInGroups(List<String> groupIds) async {
    List<Map<String, dynamic>> users = [];
    final Set<String> seenIds = {};

    for (final groupId in groupIds) {
      final response = await _apiService.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/group/$groupId/members',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        for (final member in data) {
          final String id = member["id"] as String;
          if (seenIds.add(id)) {
            users.add({
              "id": id,
              "username": member["name"] as String,
            });
          }
        }
      } else {
        throw Exception("Error fetching group $groupId");
      }
    }

    return users;
  }

  Future<List<Map<String, dynamic>>> loadGroupsLocal() async {
    try {
      final groupString = await SecureStore.read(key: 'groupIds');
      if (groupString != null) {
        final decoded = jsonDecode(groupString);
        if (decoded is List) {
          return List<Map<String, dynamic>>.from(decoded);
        }
      }
    } catch (e) {
      debugPrint('Error loading local groups: $e');
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> loadGroupsForStatistic() async {
    try {
      final response =  await _apiService.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/group/statistics',
      );
      if (response.statusCode == 200) {
        final List<dynamic> groupsJson = jsonDecode(response.body);

        return groupsJson
            .whereType<Map<String, dynamic>>()
            .toList();
      }
    } catch (e) {
      debugPrint('Error loading groups for statistics: $e');
    }
    return [];
  }
}