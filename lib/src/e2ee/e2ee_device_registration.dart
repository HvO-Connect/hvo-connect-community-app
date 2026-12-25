import 'dart:convert';
import 'package:app/components/app_logger.dart';
import 'package:app/components/http_request.dart';
import 'package:app/src/secure_store.dart';
import 'package:app/src/e2ee/device_id_generator.dart';
import 'package:libsignal_protocol_dart/libsignal_protocol_dart.dart';
import 'e2ee_manager.dart';
import 'e2ee_startup_coordinator.dart';

class E2EEDeviceRegistration {
  static Future<bool>? _ensureDeviceRegisteredFuture;

  static Future<bool> ensureDeviceRegistered({bool force = false,}) async {
    final inFlight = _ensureDeviceRegisteredFuture;
    if (inFlight != null) {
      return await inFlight;
    }
    final future = _ensureDeviceRegisteredInternal(force: force);
    _ensureDeviceRegisteredFuture = future;

    try {
      return await future;
    } finally {
      if (identical(_ensureDeviceRegisteredFuture, future)) {
        _ensureDeviceRegisteredFuture = null;
      }
    }
  }

  static Future<bool> _ensureDeviceRegisteredInternal({bool force = false}) async {
    try {
      var registered = await SecureStore.read(key: 'e2ee_device_registered') == 'true';
      var serverUserId = await SecureStore.read(key: 'e2ee_server_user_id');
      var serverDeviceId = await SecureStore.read(key: 'e2ee_server_device_id');
      var entityId = await SecureStore.read(key: 'e2ee_device_entity_id');

      var hasRegistrationMetadata = _hasCompleteRegistrationData(
        deviceEntityId: entityId,
        serverUserId: serverUserId,
        serverDeviceId: serverDeviceId,
      );

      var hasLocalCoreState = await _hasCompleteLocalCoreState();

      if (registered && (!hasRegistrationMetadata || !hasLocalCoreState)) {
        AppLogger.e(
          '[E2EE-Reg] Inkonsistenter Zustand erkannt: Registrierung vorhanden, '
              'aber lokale E2EE-Core-Daten oder Registrierungsmetadaten fehlen. '
              'Lokaler Zustand wird zurückgesetzt und Gerät neu registriert.',
        );
        E2EEStartupCoordinator.instance.reset(
          reason: 'inkonsistent state detected during device registration check',
        );
        await E2EEManager().resetLocalState();
        await clearRegistration();

        registered = false;
        hasRegistrationMetadata = false;
        hasLocalCoreState = false;
      }

      final ready = registered &&
          hasRegistrationMetadata &&
          hasLocalCoreState;

      if (ready && !force) {
        AppLogger.d('[E2EE-Reg] Gerät vollständig registriert');
        return true;
      }

      final resolvedUserId = await SecureStore.read(key: 'email');
      if (resolvedUserId == null || resolvedUserId.isEmpty) {
        AppLogger.e('[E2EE-Reg] Keine userId verfügbar');
        return false;
      }

      AppLogger.d('[E2EE-Reg] Starte Geräteregistrierung für User: $resolvedUserId',);

      await _registerDevice(userId: resolvedUserId);
      return true;
    } catch (e) {
      AppLogger.e('[E2EE-Reg] Fehler bei Geräteregistrierung: $e');
      return false;
    }
  }

  static Future<void> _registerDevice({
    required String userId,
  }) async {
    try {
      final deviceId = await DeviceIdGenerator.getOrGenerateDeviceId();
      final deviceIdInt = DeviceIdGenerator.deviceIdToInt(deviceId);

      final manager = E2EEManager();
      final bundle = await manager.generateRegistrationBundle(
        userId: userId,
        deviceId: deviceIdInt,
      );

      final response = await HttpRequest().sendRequest(
        method: HttpMethod.POST,
        endpoint: '/device/register',
        data: bundle,
        allowedStatusCodes: {409},
        fastFailIfOffline: true
      );

      Map<String, dynamic>? responseData;
      if (response.body.isNotEmpty) {
        try {
          final parsed = jsonDecode(response.body);
          if (parsed is Map<String, dynamic>) {
            responseData = parsed;
          }
        } catch (_) {
          // The body may be empty or not JSON.
        }
      }

      final deviceEntityId = responseData?['id']?.toString();
      final serverUserId = responseData?['serverUserId']?.toString();
      final serverDeviceId = responseData?['serverDeviceId']?.toString();

      final hasCompleteRegistrationData = _hasCompleteRegistrationData(
        deviceEntityId: deviceEntityId,
        serverUserId: serverUserId,
        serverDeviceId: serverDeviceId,
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (!hasCompleteRegistrationData) {
          await clearRegistration();
          throw StateError(
            'Device registration response incomplete: missing deviceEntityId, '
                'serverUserId or serverDeviceId.',
          );
        }

        await persistRegistration(
          userId: userId,
          deviceId: deviceId,
          deviceEntityId: deviceEntityId!,
          serverUserId: serverUserId!,
          serverDeviceId: serverDeviceId!,
        );

        AppLogger.d(
          '[E2EE-Reg] ✓ Gerät erfolgreich registriert (DeviceId: $deviceId, Int: $deviceIdInt)',
        );
        return;
      }

      if (response.statusCode == 409) {
        if (!hasCompleteRegistrationData) {
          await clearRegistration();
          throw StateError(
            'Device already registered (409), but backend returned no complete '
                'registration metadata.',
          );
        }

        await persistRegistration(
          userId: userId,
          deviceId: deviceId,
          deviceEntityId: deviceEntityId!,
          serverUserId: serverUserId!,
          serverDeviceId: serverDeviceId!,
        );

        AppLogger.d('[E2EE-Reg] ✓ Gerät war bereits registriert (409)');
        return;
      }

      throw Exception(
        'Unerwarteter Status ${response.statusCode}: ${response.body}',
      );
    } catch (e) {
      AppLogger.e('[E2EE-Reg] ✗ Fehler bei Registrierung: $e');
      rethrow;
    }
  }

  static Future<void> forceReregisterCurrentDevice() async {
    AppLogger.d('[E2EE-Reg] Erzwinge vollständige Re-Registrierung des aktuellen Geräts');
    E2EEStartupCoordinator.instance.reset(
      reason: 'force re-registration of current device',
    );
    await E2EEManager().resetLocalState();
    await clearRegistration();

    final resolvedUserId = await SecureStore.read(key: 'email');
    if (resolvedUserId == null || resolvedUserId.isEmpty) {
      throw StateError('No userId available for E2EE re-registration');
    }

    await _registerDevice(userId: resolvedUserId);
  }

  static Future<bool> _hasCompleteLocalCoreState() async {
    try {
      final regIdRaw = await SecureStore.read(key: 'registration_id');
      if (regIdRaw == null || regIdRaw.isEmpty) {
        return false;
      }

      final regId = int.tryParse(regIdRaw);
      if (regId == null || regId <= 0) {
        return false;
      }

      final identityKeyRaw =
      await SecureStore.read(key: 'identity_key_pair_$regId');
      if (identityKeyRaw == null || identityKeyRaw.isEmpty) {
        return false;
      }

      final identityBytes = base64Decode(identityKeyRaw);
      IdentityKeyPair.fromSerialized(identityBytes);

      return true;
    } catch (e) {
      AppLogger.e('[E2EE-Reg] Lokaler E2EE-Core-State ungültig: $e');
      return false;
    }
  }

  static bool _hasCompleteRegistrationData({
    String? deviceEntityId,
    String? serverUserId,
    String? serverDeviceId,
  }) {
    return (deviceEntityId?.isNotEmpty ?? false) &&
        (serverUserId?.isNotEmpty ?? false) &&
        (serverDeviceId?.isNotEmpty ?? false);
  }

  static Future<void> clearRegistration() async {
    await SecureStore.storage.delete(key: 'e2ee_device_registered');
    await SecureStore.storage.delete(key: 'e2ee_user_id');
    await SecureStore.storage.delete(key: 'e2ee_server_user_id');
    await SecureStore.storage.delete(key: 'e2ee_server_device_id');
    await SecureStore.storage.delete(key: 'e2ee_device_entity_id');
    AppLogger.d('[E2EE-Reg] Registrierungs-Metadaten gelöscht');
  }

  static Future<void> persistRegistration({
    required String userId,
    required String deviceId,
    required String deviceEntityId,
    required String serverUserId,
    required String serverDeviceId,
  }) async {
    for (var i = 0; i < 3; i++) {
      try {
        await SecureStore.write(key: 'e2ee_device_registered', value: 'true');
        await SecureStore.write(key: 'e2ee_user_id', value: userId);
        await SecureStore.write(key: 'e2ee_device_id', value: deviceId);
        await SecureStore.write(key: 'e2ee_device_entity_id', value: deviceEntityId);
        await SecureStore.write(key: 'e2ee_server_user_id', value: serverUserId);
        await SecureStore.write(key: 'e2ee_server_device_id', value: serverDeviceId);
        return;
      } catch (e) {
        AppLogger.d('[E2EE-Reg] Schreibversuch ${i + 1} fehlgeschlagen: $e');
        await Future.delayed(const Duration(milliseconds: 100));
        if (i == 2) rethrow;
      }
    }
  }

  static Future<void> deleteDeviceFromBackend() async {
    try {
      final entityId = await SecureStore.read(key: 'e2ee_device_entity_id');
      if (entityId == null || entityId.isEmpty) {
        AppLogger.d(
          '[E2EE-Reg] Kein deviceEntityId gespeichert – Backend-Revocation übersprungen',
        );
        return;
      }

      final response = await HttpRequest().sendRequest(
        method: HttpMethod.DELETE,
        endpoint: '/device/$entityId',
        allowedStatusCodes: {404},
        fastFailIfOffline: true
      );

      if (response.statusCode == 204 || response.statusCode == 404) {
        AppLogger.d(
          '[E2EE-Reg] ✓ Backend-Device widerrufen (Status ${response.statusCode})',
        );
      } else {
        AppLogger.e(
          '[E2EE-Reg] ⚠ Backend antwortete mit ${response.statusCode}: ${response.body}',
        );
      }
    } catch (e) {
      AppLogger.e(
        '[E2EE-Reg] ⚠ Backend-Revocation fehlgeschlagen (wird ignoriert): $e',
      );
    }
  }
}