import 'dart:convert';
import 'package:app/components/app_logger.dart';
import 'package:flutter/material.dart';
import 'package:app/components/http_request.dart';
import 'package:app/components/notifier/user_manager_notifier.dart';
import 'package:app/src/role-checker/permission_table.dart';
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

  Future<bool> hasCachedUsersInGroups() async {
    final coll = await DatabaseService().collection;
    final box = await coll.openSmartMapBox('user_in_own_groups');
    final keys = await box.getAllKeys();
    return keys.isNotEmpty;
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
      AppLogger.e('Error loading local groups: $e');
    }
    return [];
  }

  Future<void> loadGroupsFromAllowedList(List<String> fetchedTemplateIds) async {
    try {
      String? groupString = await SecureStore.read(key: 'groupIds');
      String? groupId;
      if (groupString != null) {
        try {
          final decoded = jsonDecode(groupString);
          if (decoded is List && decoded.isNotEmpty) {
            final first = decoded.first;
            if (first is Map && first['id'] != null) {
              groupId = first['id'].toString();
            }
          }
        } catch (e) {
          // ignore parse errors and leave groupId null
        }
      }

      final payload = <String, dynamic>{
        'templateIds': fetchedTemplateIds,
      };
      if (groupId != null && groupId.isNotEmpty) payload['groupId'] = groupId;

      final response = await _apiService.sendRequest(
        method: HttpMethod.POST,
        endpoint: '/group/allowed/template',
        data: payload,
      );

      if (response.statusCode == 200) {
        final groupsJson = jsonDecode(response.body);
        await SecureStore.write(key: "allowedGroupIdsForProtocols", value: jsonEncode(groupsJson));
      }
    } catch (e) {
      AppLogger.e('Error loading local groups: $e');
    }
  }

  Future<List<Map<String, dynamic>>> loadGroupsFromAllowedListLocal(String templateId) async {
    try {
      final groupsJson = await SecureStore.read(key: 'allowedGroupIdsForProtocols');
      if (groupsJson != null) {
        final decoded = jsonDecode(groupsJson);
        if (decoded is List) {
          return List<Map<String, dynamic>>.from(decoded);
        } else if (decoded is Map<String, dynamic>) {
          final groups = decoded[templateId];
          if (groups is List) {
            return groups.whereType<Map<String, dynamic>>().toList();
          }
        }
      }
    } catch (e) {
      AppLogger.e('Error loading local groups: $e');
    }
    return [];
  }

  // Groups the user may create a protocol of this template for.
  // The backend checks the same rule when saving.
  Future<List<Map<String, dynamic>>> loadSelectableGroupsForTemplate(Map<String, dynamic> template) async {
    final templateId = template['id']?.toString() ?? '';
    final ownerGroupIds = (template['groupID'] as List<dynamic>? ?? const [])
        .map((id) => id.toString())
        .toSet();

    final user = UserManager().currentUser;
    final hasGlobalWrite = user?.applicationPermissions['global']?.contains(Permission.writeProtocols) ?? false;
    bool canWrite(String groupId) {
      if (user == null) return true;
      final groupPermissions = user.groupPermissions[groupId];
      return groupPermissions != null && (hasGlobalWrite || groupPermissions.contains(Permission.writeProtocols));
    }

    final ownGroups = await loadGroupsLocal();
    final ownerGroups = ownGroups
        .where((g) => ownerGroupIds.contains(g['id']?.toString()) && canWrite(g['id'].toString()))
        .map((g) => {'id': g['id'], 'name': g['name']});

    final inheritedGroups = await loadGroupsFromAllowedListLocal(templateId);

    final seenIds = <dynamic>{};
    return [
      ...ownerGroups,
      ...inheritedGroups,
    ].where((g) => seenIds.add(g['id'])).toList();
  }

  static const String _protocolFilterGroupsCacheKey = 'protocolFilterGroupsCache';

  // The groups are stored locally, so the filter works offline.
  Future<List<Map<String, dynamic>>> loadGroupsForProtocolFilter() async {
    try {
      final response = await _apiService.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/group/protocols',
      );
      if (response.statusCode == 200) {
        final List<dynamic> groupsJson = jsonDecode(response.body);
        final groups = groupsJson.whereType<Map<String, dynamic>>().toList();

        await SecureStore.write(key: _protocolFilterGroupsCacheKey, value: jsonEncode(groups));

        return groups;
      }
    } catch (e) {
      AppLogger.e('Error loading groups for protocol filter: $e');
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> loadGroupsForProtocolFilterLocal() async {
    try {
      final cached = await SecureStore.read(key: _protocolFilterGroupsCacheKey);
      if (cached != null) {
        final decoded = jsonDecode(cached);
        if (decoded is List) {
          return decoded.whereType<Map<String, dynamic>>().toList();
        }
      }
    } catch (e) {
      AppLogger.e('Error loading cached groups for protocol filter: $e');
    }
    return [];
  }

  static const String _protocolGroupNamesCacheKey = 'protocolGroupNamesCache';

  Future<void> loadGroupNamesForProtocols() async {
    try {
      final response = await _apiService.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/group/names',
      );
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          await SecureStore.write(key: _protocolGroupNamesCacheKey, value: jsonEncode(decoded));
        }
      }
    } catch (e) {
      AppLogger.e('Error loading group names for protocols: $e');
    }
  }

  Future<Map<String, String>> loadGroupNamesForProtocolsLocal() async {
    try {
      final cached = await SecureStore.read(key: _protocolGroupNamesCacheKey);
      if (cached != null) {
        final decoded = jsonDecode(cached);
        if (decoded is Map<String, dynamic>) {
          return decoded.map((id, name) => MapEntry(id, name.toString()));
        }
      }
    } catch (e) {
      AppLogger.e('Error loading cached group names for protocols: $e');
    }
    return {};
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
      AppLogger.e('Error loading groups for statistics: $e');
    }
    return [];
  }
}