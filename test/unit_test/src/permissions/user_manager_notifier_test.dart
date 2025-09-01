import 'dart:convert';
import 'package:collection/collection.dart';
import 'package:app/src/role-checker/user_data.dart';
import 'package:flutter/cupertino.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:app/components/http_request.dart';
import 'package:flutter_test/flutter_test.dart';

class UserManager with ChangeNotifier {
  UserData? _currentUser;

  UserData? get currentUser => _currentUser;

  final FakeSecureStore _fakeSecureStore = FakeSecureStore();
  final FakeHttpRequest _fakeHttpRequest;

  UserManager() : _fakeHttpRequest = FakeHttpRequest({
    '1': jsonEncode(["full_access_protocols"]),
    '2': jsonEncode("read_protocols"),
  });

  Future<void> fetchAndSetUserData() async {
    try {
      final authData = await _fakeSecureStore.getSavedAuth();
      final groupsString = authData['groups'] as String?;
      if (groupsString == null || groupsString.isEmpty) {
        debugPrint("No groups found");
        return;
      }
      final List<String> userGroupIds =
      groupsString.split(',').map((s) => s.trim()).toList();

      final groupPermissionsMap = <String, Set<Permission>>{};

      for (final groupId in userGroupIds) {
        final response = await _fakeHttpRequest.sendRequest(
          method: HttpMethod.GET,
          endpoint: '/group/$groupId/roles',
        );

        final dynamic decoded = jsonDecode(response.body);
        final List<dynamic> groupPermissions;
        if (decoded is List) {
          groupPermissions = decoded;
        } else if (decoded is String) {
          groupPermissions = decoded.split(',').map((s) => s.trim()).toList();
        } else {
          groupPermissions = [];
        }

        final permissionSet = <Permission>{};
        for (final permission in groupPermissions) {
          final foundPerm = Permission.values.firstWhereOrNull(
                  (p) => p.label == permission);
          if (foundPerm != null) {
            permissionSet.addAll(foundPerm.expandAll());
          }
        }
        groupPermissionsMap[groupId] = permissionSet;
      }
      _currentUser = UserData(groupPermissions: groupPermissionsMap, applicationPermissions: {
        'global': {
          Permission.createGroup,
          Permission.createRole,
        }
      },);
      notifyListeners();
    } catch (e) {
      debugPrint("Nothing found: $e");
    }
  }

  void clearUserData() {
    _currentUser = null;
    notifyListeners();
  }

  bool hasPermission(
      Permission perm, {
        bool checkApplication = true,
        bool checkGroups = true,
      }) {
    final user = _currentUser;
    if (user == null) return false;

    final hasGroup = checkGroups &&
        user.groupPermissions.values.any((set) => set.contains(perm));

    final hasApp = checkApplication &&
        user.applicationPermissions.values.any((set) => set.contains(perm));

    return hasApp || hasGroup;
  }
}

class Response {
  final String body;
  Response({required this.body});
}

class FakeHttpRequest {
  final Map<String, String> responses;
  FakeHttpRequest(this.responses);

  Future<Response> sendRequest({required HttpMethod method, required String endpoint}) async {
    final parts = endpoint.split('/');
    // parts[0] leer, parts[1] == group, parts[2] == groupId, parts[3] == roles
    final groupId = parts[2];
    final body = responses[groupId] ?? '[]';
    return Response(body: body);
  }
}

class FakeSecureStore {
  Future<dynamic> getSavedAuth() async {
    return {'groups': '1,2'};
  }
}

void main() {

  group('UserManager', () {
    late UserManager userManager;

    setUp(() {
      userManager = UserManager();
    });

    test('fetchAndSetUserData loads permissions correctly', () async {
      await userManager.fetchAndSetUserData();

      expect(userManager.currentUser, isNotNull);

      expect(userManager.hasPermission(Permission.readProtocols), isTrue);
      expect(userManager.hasPermission(Permission.writeProtocols), isTrue);
      //expect(userManager.hasPermission(Permission.writeGroupProtocols), isTrue);
      //expect(userManager.hasPermission(Permission.readGroupProtocols), isTrue);
      expect(userManager.hasPermission(Permission.fullAccessProtocols), isTrue);

      expect(userManager.hasPermission(Permission.manageGroup), isFalse);
      expect(userManager.hasPermission(Permission.createRole), isTrue);
    });
  });


}



