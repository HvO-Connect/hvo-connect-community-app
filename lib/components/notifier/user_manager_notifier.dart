import 'dart:async';
import 'dart:convert';
import 'package:app/components/app_logger.dart';
import 'package:collection/collection.dart';
import 'package:app/src/role-checker/user_data.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:app/components/http_request.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/src/secure_store.dart';
import 'package:flutter/foundation.dart';
import '../../src/e2ee/e2ee_startup_coordinator.dart';

class UserManager with ChangeNotifier {
  static final UserManager _instance = UserManager._internal();
  factory UserManager() => _instance;

  UserManager._internal() {
    loadPermissionsFromCache();
    startPeriodicCheck();
  }

  UserData? _currentUser;
  final HttpRequest _apiService = HttpRequest();
  final _equality = const DeepCollectionEquality();

  Timer? _timer;
  UserData? get currentUser => _currentUser;

  Object? _lastFetchError;
  Object? get lastFetchError => _lastFetchError;
  final databaseService = DatabaseService();

  List<dynamic> parsePermissions(dynamic decoded) {
    if (decoded is List) {
      return decoded;
    } else if (decoded is String) {
      return decoded.split(',').map((s) => s.trim()).toList();
    } else {
      return [];
    }
  }

  void startPeriodicCheck() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 10), (_) async {
      await fetchAndSetUserData();
    });
  }

  void stopAutoRefresh() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  Future<void> loadPermissionsFromCache() async {
    final jsonString = await SecureStore.read(key: 'cachedPermissions');

    if (jsonString != null) {
      final Map<String, dynamic> decoded = jsonDecode(jsonString);
      final groupRaw = decoded['group'] as Map<String, dynamic>? ?? {};
      final appRaw = decoded['application'] as Map<String, dynamic>? ?? {};

      final groupMap = <String, Set<Permission>>{};
      final appMap = <String, Set<Permission>>{};

      groupRaw.forEach((groupId, rawList) {
        final labels = (rawList as List).cast<String>();
        final perms = labels
            .map((lbl) => Permission.values.firstWhereOrNull((p) => p.label == lbl))
            .whereType<Permission>()
            .expand((p) => p.expandAll())
            .toSet();
        groupMap[groupId] = perms;
      });

      appRaw.forEach((key, rawList) {
        final labels = (rawList as List).cast<String>();
        final perms = labels
            .map((lbl) => Permission.values.firstWhereOrNull((p) => p.label == lbl))
            .whereType<Permission>()
            .expand((p) => p.expandAll())
            .toSet();
        appMap[key] = perms;
      });

      _currentUser = UserData(groupPermissions: groupMap, applicationPermissions: appMap);
      notifyListeners();
    }
  }

  Future<bool> canFetch() async {
    final all = await SecureStore.readAll();

    if (kIsWeb) {
      final access = all?['accessToken'];
      return access != null && access.isNotEmpty;
    } else {
      final oidc = all?['oidc_credential'];
      return oidc != null && oidc.isNotEmpty;
    }
  }

  Future<void> fetchAndSetUserData() async {
    _lastFetchError = null;
    try {
      await loadPermissionsFromCache();
      if (!await canFetch()) return;
      await E2EEStartupCoordinator.instance.ensureReady();

      final authData =  await _apiService.sendRequest(
        method: HttpMethod.GET,
        endpoint: '/user/groups',
        fastFailIfOffline: true
      );
      final groupsString = jsonDecode(authData.body);
      await SecureStore.write(key: "groupIds", value: jsonEncode(groupsString));

      final groupPermissionsMap = <String, Set<Permission>>{};
      final globalPermissionSet = <Permission>{};

      if (groupsString.isEmpty) {
        final globalResponse = await _apiService.sendRequest(
          method: HttpMethod.GET,
          endpoint: '/user/permissions',
            fastFailIfOffline: true
        );
        final dynamic decodedGlobalResponse = jsonDecode(globalResponse.body);
        final List<dynamic> globalPermissionsList = parsePermissions(decodedGlobalResponse);

        for (final permission in globalPermissionsList) {
          final foundPerm = Permission.values.firstWhereOrNull((p) => p.label == permission);
          if (foundPerm != null) {
            globalPermissionSet.addAll(foundPerm.expandAll());
          }
        }
        groupPermissionsMap['global'] = globalPermissionSet;
      } else {
        for (final group in groupsString) {
          final permissionSet = <Permission>{};
          final userSpecificResponse = await _apiService.sendRequest(
            method: HttpMethod.GET,
            endpoint: '/user/permissions/${group['id']}',
              fastFailIfOffline: true
          );
          final dynamic decodedUserSpecificResponse = jsonDecode(userSpecificResponse.body);

          final List<dynamic> userPermissionsList = parsePermissions(decodedUserSpecificResponse);

          for (final permission in userPermissionsList) {
            final foundPerm = Permission.values.firstWhereOrNull((p) => p.label == permission);
            if (foundPerm != null) {
              permissionSet.addAll(foundPerm.expandAll());
            }
          }
          groupPermissionsMap[group['id']] = permissionSet;
        }

        final globalResponse = await _apiService.sendRequest(
          method: HttpMethod.GET,
          endpoint: '/user/permissions',
            fastFailIfOffline: true
        );
        final dynamic decodedGlobalResponse = jsonDecode(globalResponse.body);
        final List<dynamic> globalPermissionsList = parsePermissions(decodedGlobalResponse);

        for (final permission in globalPermissionsList) {
          final foundPerm = Permission.values.firstWhereOrNull((p) => p.label == permission);
          if (foundPerm != null) {
            globalPermissionSet.addAll(foundPerm.expandAll());
          }
        }
      }

      final applicationPermissionsMap = <String, Set<Permission>>{
        'global': globalPermissionSet,
      };

      final newUser = UserData(groupPermissions: groupPermissionsMap, applicationPermissions: applicationPermissionsMap);

      if (_currentUser == null ||
          !_equality.equals(_currentUser!.groupPermissions, newUser.groupPermissions) ||
          !_equality.equals(_currentUser!.applicationPermissions, newUser.applicationPermissions)) {
        _currentUser = newUser;

        final cacheMap = {
          'group': _currentUser!.groupPermissions.map(
                (groupId, permSet) => MapEntry(groupId, permSet.map((p) => p.label).toList()),
          ),
          'application': _currentUser!.applicationPermissions.map(
                (key, permSet) => MapEntry(key, permSet.map((p) => p.label).toList()),
          ),
        };

        await SecureStore.write(
          key: 'cachedPermissions',
          value: jsonEncode(cacheMap),
        );

        notifyListeners();
      }

    } catch (e) {
      _lastFetchError = e;
      notifyListeners();
      AppLogger.e("Nothing found or no Internet: $e");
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
