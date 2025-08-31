import 'package:app/src/role-checker/permission_table.dart';
import 'package:flutter/foundation.dart';

@immutable
class UserData {
  final Map<String, Set<Permission>> groupPermissions;
  final Map<String, Set<Permission>> applicationPermissions;

  const UserData({
    required this.groupPermissions,
    required this.applicationPermissions,
  });
}

class SystemUser {
  final String id;
  final String name;

  const SystemUser({
    required this.id,
    required this.name,
  });

  factory SystemUser.fromJson(Map<String, dynamic> json) {
    return SystemUser(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };
}