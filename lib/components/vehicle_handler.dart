import 'dart:convert';
import 'package:app/components/http_request.dart';
import 'package:app/components/vehicle.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/src/secure_store.dart';

class VehicleHandler {
  final HttpRequest _apiService = HttpRequest();
  static const String _cacheBoxName = 'vehicles_in_own_groups';

  Future<List<Vehicle>> getVehiclesForGroup(String groupId) async {
    final response = await _apiService.sendRequest(
      method: HttpMethod.GET,
      endpoint: '/vehicle/group/$groupId',
    );
    if (response.statusCode == 200) {
      final List<dynamic> decoded = jsonDecode(response.body);
      return decoded.map((json) => Vehicle.fromJson(json)).toList();
    } else {
      throw Exception("Error fetching vehicles for group");
    }
  }

  Future<List<Vehicle>> getPickerVehiclesForGroup(String groupId) async {
    final response = await _apiService.sendRequest(
      method: HttpMethod.GET,
      endpoint: '/vehicle/group/$groupId/picker',
    );
    if (response.statusCode == 200) {
      final List<dynamic> decoded = jsonDecode(response.body);
      return decoded.map((json) => Vehicle.fromJson(json)).toList();
    } else {
      throw Exception("Error fetching picker vehicles for group");
    }
  }

  // If loading fails, the stored vehicles are kept.
  Future<void> cacheVehiclesForOwnGroups() async {
    final groups = await SecureStore.read(key: "groupIds");
    final decodedGroups = groups != null ? jsonDecode(groups) as List : [];
    final groupIds = decodedGroups.map((e) => e['id'].toString()).toList();

    final coll = await DatabaseService().collection;
    final box = await coll.openSmartMapBox(_cacheBoxName);

    for (final groupId in groupIds) {
      List<Vehicle> groupVehicles;
      try {
        groupVehicles = await getPickerVehiclesForGroup(groupId);
      } catch (_) {
        continue;
      }

      final keys = await box.getAllKeys();
      for (final key in keys) {
        final data = await box.get(key);
        if (data != null && _cachedForGroup(data) == groupId) {
          await box.delete(key);
        }
      }
      for (final vehicle in groupVehicles) {
        await box.put('$groupId|${vehicle.id}', {
          ...vehicle.toJson(),
          _cachedForGroupIdKey: groupId,
        });
      }
    }
  }

  static const String _cachedForGroupIdKey = 'cachedForGroupId';

  static String? _cachedForGroup(Map data) => data[_cachedForGroupIdKey] as String?;

  Future<List<Vehicle>> getCachedVehiclesForGroup(String groupId) async {
    final coll = await DatabaseService().collection;
    final box = await coll.openSmartMapBox(_cacheBoxName);
    final keys = await box.getAllKeys();

    final vehicles = <Vehicle>[];
    for (final key in keys) {
      final data = await box.get(key);
      if (data != null && _cachedForGroup(data) == groupId) {
        vehicles.add(Vehicle.fromJson(Map<String, dynamic>.from(data)));
      }
    }
    return vehicles;
  }

  Future<Vehicle> getVehicleById(String vehicleId, {String? groupId}) async {
    final response = await _apiService.sendRequest(
      method: HttpMethod.GET,
      endpoint: groupId != null
          ? '/vehicle/$vehicleId?groupId=${Uri.encodeQueryComponent(groupId)}'
          : '/vehicle/$vehicleId',
    );
    if (response.statusCode == 200) {
      return Vehicle.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error fetching vehicle");
    }
  }

  Future<Vehicle> createVehicle(
    String groupId, {
    required String fahrzeugkennung,
    required String kennzeichen,
    String? responsibleUserId,
    int? initialOdometerKm,
    bool isSharedWithSubgroups = false,
  }) async {
    final response = await _apiService.sendRequest(
      method: HttpMethod.POST,
      endpoint: '/vehicle/group/$groupId',
      data: {
        'fahrzeugkennung': fahrzeugkennung,
        'kennzeichen': kennzeichen,
        'responsibleUserId': responsibleUserId,
        'initialOdometerKm': initialOdometerKm,
        'isSharedWithSubgroups': isSharedWithSubgroups,
      },
    );
    if (response.statusCode == 200) {
      return Vehicle.fromJson(jsonDecode(response.body));
    } else {
      throw HttpException(response.statusCode, response.body);
    }
  }

  Future<Vehicle> updateVehicle(
    String vehicleId, {
    required String fahrzeugkennung,
    required String kennzeichen,
    String? responsibleUserId,
    String? nextMonthEndCheckDueDate,
    required bool isSharedWithSubgroups,
  }) async {
    final response = await _apiService.sendRequest(
      method: HttpMethod.PUT,
      endpoint: '/vehicle/$vehicleId',
      data: {
        'fahrzeugkennung': fahrzeugkennung,
        'kennzeichen': kennzeichen,
        'responsibleUserId': responsibleUserId,
        'nextMonthEndCheckDueDate': nextMonthEndCheckDueDate,
        'isSharedWithSubgroups': isSharedWithSubgroups,
      },
    );
    if (response.statusCode == 200) {
      return Vehicle.fromJson(jsonDecode(response.body));
    } else {
      throw HttpException(response.statusCode, response.body);
    }
  }

  Future<Vehicle> archiveVehicle(String vehicleId) async {
    final response = await _apiService.sendRequest(
      method: HttpMethod.POST,
      endpoint: '/vehicle/$vehicleId/archive',
    );
    if (response.statusCode == 200) {
      return Vehicle.fromJson(jsonDecode(response.body));
    } else {
      throw HttpException(response.statusCode, response.body);
    }
  }

  Future<Vehicle> markVehicleUnavailable(String vehicleId, String reason) async {
    final response = await _apiService.sendRequest(
      method: HttpMethod.POST,
      endpoint: '/vehicle/$vehicleId/unavailable',
      data: {'reason': reason},
    );
    if (response.statusCode == 200) {
      return Vehicle.fromJson(jsonDecode(response.body));
    } else {
      throw HttpException(response.statusCode, response.body);
    }
  }

  Future<Vehicle> markVehicleAvailable(String vehicleId) async {
    final response = await _apiService.sendRequest(
      method: HttpMethod.POST,
      endpoint: '/vehicle/$vehicleId/available',
    );
    if (response.statusCode == 200) {
      return Vehicle.fromJson(jsonDecode(response.body));
    } else {
      throw HttpException(response.statusCode, response.body);
    }
  }
}
