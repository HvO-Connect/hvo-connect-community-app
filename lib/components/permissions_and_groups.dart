import 'dart:convert';
import 'package:app/components/http_request.dart';
import 'package:app/src/role-checker/group.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:app/src/role-checker/role.dart';
import 'notifier/user_manager_notifier.dart';
import 'package:app/components/notification_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PermissionAndGroupHandler {
  final HttpRequest _apiService = HttpRequest();

  Future<bool> postGroup(String name) async {
    try {
        final response = await _apiService.sendRequest(
            method: HttpMethod.POST,
            endpoint: '/group',
            data: jsonEncode(name)
        );
        if (response.statusCode == 200){
          return true;
        } else {
          return false;
        }
    } catch (e){
        return false;
    }

  }

  Future<List<Group>> getGroups() async {
    try {
      final response = await _apiService.sendRequest(
          method: HttpMethod.GET,
          endpoint: '/group'
      );
      if (response.statusCode == 200){
        final List<dynamic> decoded = jsonDecode(response.body);
        return decoded.map((json) => Group.fromJson(json)).toList();
      } else {
        throw Exception("Error fetching groups");
      }
    } catch (e){
      rethrow;
    }

  }

  Future<List<Role>> getRolesForGroup(String groupId, BuildContext context) async {
    try {
      final response = await _apiService.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/group/$groupId/roles',
      );
      if (response.statusCode == 200) {
        final List<dynamic> decoded = jsonDecode(response.body);

        final roles = decoded.map((roleJson) {
          final roleId = roleJson['id'] as String;
          final roleName = roleJson['name'] as String;
          final permissionsIdentifiers =
          roleJson['permissions'] as List<dynamic>;

          final permissions = permissionsIdentifiers.map((identifier) {
            return Permission.values.firstWhere(
                  (p) => p.label == identifier,
              orElse: () => throw Exception('Unknown permission: $identifier'),
            );
          }).toList();

          final memberIds = (roleJson['memberIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ?? [];

          return Role(id: roleId, name: roleName, permissions: permissions, memberIds: memberIds,);
        }).toList();

        return roles;
      } else {
        throw Exception("Error fetching permissions for group");
      }
    } catch (e) {
      ErrorNotification(
        AppLocalizations.of(context)!.notEnoughPermissions,
        Icons.error_outline,
      ).show(context);
      rethrow;
    }
  }

  Future<String> postRoleForGroup(String groupId, String roleName) async {
    try {
      final response = await _apiService.sendRequest(
          method: HttpMethod.POST,
          endpoint: '/group/$groupId/roles',
          data:[
          {
          "Name": roleName,
          "PermissionsIdentifiers": []
          }
          ]
    );
      if (response.statusCode == 200){
        final List<dynamic> decoded = jsonDecode(response.body);
        final id = decoded.first['id'];
        return id;
      } else {
        return "";
      }
    } catch (e) {
      return "";
    }
  }

  Future<bool> putRoleForGroup(String groupId, String roleId, List<Permission> assigned, String roleName) async {
    try {
      final List<String> permissions = assigned.map((e) => e.label).toList();
      final response = await _apiService.sendRequest(
          method: HttpMethod.PUT,
          endpoint: '/group/$groupId/roles',
          data: [
            {
              "Name": roleName,
              "Id": roleId,
              "PermissionsIdentifiers": permissions
            }
          ]
      );
      if (response.statusCode == 200){
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeRoleForGroup(String groupId, List<Permission> assigned, String roleName) async {
    try {
      final List<String> permissions = assigned.map((e) => e.label).toList();
      final response = await _apiService.sendRequest(
          method: HttpMethod.DELETE,
          endpoint: '/group/$groupId/roles',
          data: {
            "name": roleName,
            "permissionsIdentifiers": [
              permissions
            ]
          }
      );
      if (response.statusCode == 200){
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<Role> getPermissionsForApplicationRole(String roleId, BuildContext context) async {
    try {
      final response = await _apiService.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/system/roles/$roleId',
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> roleJson = jsonDecode(response.body);

        final roleId = roleJson['id'] as String;
        final roleName = roleJson['name'] as String;

        final permissionsIdentifiers = roleJson['permissions'] as List<dynamic>;
        final permissions = permissionsIdentifiers.map((identifier) {
          return Permission.values.firstWhere(
                (p) => p.label == identifier,
            orElse: () => throw Exception('Unknown permission: $identifier'),
          );
        }).toList();

        final memberIds = (roleJson['memberIds'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ?? [];

        return Role(
          id: roleId,
          name: roleName,
          permissions: permissions,
          memberIds: memberIds,
        );
      } else {
        throw Exception("Error fetching permissions for group");
      }
    } catch (e) {
      ErrorNotification(
        AppLocalizations.of(context)!.notEnoughPermissions,
        Icons.error_outline,
      ).show(context);
      rethrow;
    }
  }

  Future<List<Role>> getRolesForApplication() async {
    try {
      final response = await _apiService.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/system/roles',
      );
      if (response.statusCode == 200) {
        final List<dynamic> decoded = jsonDecode(response.body);

        final roles = decoded.map((roleJson) {
          final roleId = roleJson['id'] as String;
          final roleName = roleJson['name'] as String;
          final permissionsIdentifiers =
          roleJson['permissions'] as List<dynamic>;

          final permissions = permissionsIdentifiers.map((identifier) {
            return Permission.values.firstWhere(
                  (p) => p.label == identifier,
              orElse: () => throw Exception('Unknown permission: $identifier'),
            );
          }).toList();

          final memberIds = (roleJson['memberIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ?? [];

          return Role(id: roleId, name: roleName, permissions: permissions, memberIds: memberIds,);
        }).toList();

        return roles;
      } else {
        throw Exception("Error fetching permissions for group");
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> postRoleForApplication(String roleName) async {
    try {
      final response = await _apiService.sendRequest(
          method: HttpMethod.POST,
          endpoint: '/system/roles',
          data:
            {
              "Name": roleName,
              "PermissionsIdentifiers": []
            }

      );
      if (response.statusCode == 200){
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<bool> putRoleForApplication(String roleId, List<Permission> assigned, String roleName) async {
    try {
      final List<String> permissions = assigned.map((e) => e.label).toList();
      final response = await _apiService.sendRequest(
          method: HttpMethod.PUT,
          endpoint: '/system/roles',
          data: [
            {
              "Name": roleName,
              "Id": roleId,
              "PermissionsIdentifiers": permissions
            }
          ]
      );
      if (response.statusCode == 200){
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<bool> addUserToApplicationRole(BuildContext context, String roleId, String memberId) async {
    try {
      final userManager = context.read<UserManager>();
      final response = await _apiService.sendRequest(
          method: HttpMethod.POST,
          endpoint: '/system/roles/$roleId/members',
          data: jsonEncode([memberId])
      );
      if (response.statusCode == 200){
        await userManager.fetchAndSetUserData();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeUserFromApplicationRole(BuildContext context, String roleId, String memberId) async {
    try {
      final userManager = context.read<UserManager>();
      final response = await HttpRequest().sendRequest(
        method: HttpMethod.DELETE_WITH_BODY,
        endpoint: '/system/roles/$roleId/members',
        data: [memberId],
        context: context,
      );
      if (response.statusCode == 200){
        await userManager.fetchAndSetUserData();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<bool> addUserToRole(BuildContext context, String groupId, String roleId, String memberId) async {
    try {
      final userManager = context.read<UserManager>();
      final response = await _apiService.sendRequest(
          method: HttpMethod.POST,
          endpoint: '/group/$groupId/roles/$roleId/members',
          data: jsonEncode([memberId])
      );
      if (response.statusCode == 200){
        await userManager.fetchAndSetUserData();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeUserFromRole(BuildContext context, String groupId, String roleId, String memberId) async {
    try {
      final userManager = context.read<UserManager>();
      final response = await HttpRequest().sendRequest(
        method: HttpMethod.DELETE_WITH_BODY,
        endpoint: '/group/$groupId/roles/$roleId/members',
        data: [memberId],
        context: context,
      );
      if (response.statusCode == 200){
        await userManager.fetchAndSetUserData();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }
}