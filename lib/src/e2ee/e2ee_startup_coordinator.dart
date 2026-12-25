import 'dart:async';
import 'package:app/components/app_logger.dart';
import 'package:app/src/secure_store.dart';
import 'package:app/src/e2ee/e2ee_device_registration.dart';
import 'package:app/src/e2ee/e2ee_manager.dart';

class E2EEStartupCoordinator {
  E2EEStartupCoordinator._();
  static final E2EEStartupCoordinator instance = E2EEStartupCoordinator._();

  Future<void>? _inFlight;
  bool _ready = false;
  String? _readyFingerprint;

  bool get isReady => _ready;

  Future<void> ensureReady({bool force = false}) async {
    final currentFingerprint = await _buildFingerprint();

    if (!force && await _canReuseReadyState(currentFingerprint)) {
      return;
    }

    final inFlight = _inFlight;
    if (inFlight != null) {
      await inFlight;

      final refreshedFingerprint = await _buildFingerprint();
      if (!force && await _canReuseReadyState(refreshedFingerprint)) {
        return;
      }
    }

    final future = _ensureReadyInternal();
    _inFlight = future;

    try {
      await future;
      _ready = true;
      _readyFingerprint = await _buildFingerprint();
      AppLogger.d('[E2EE] Coordinator ready. fingerprint=$_readyFingerprint');
    } finally {
      if (identical(_inFlight, future)) {
        _inFlight = null;
      }
    }
  }

  Future<bool> _canReuseReadyState(String currentFingerprint) async {
    if (!_ready) return false;
    if (_readyFingerprint == null) return false;
    if (_readyFingerprint != currentFingerprint) {
      AppLogger.d(
        '[E2EE] Ready fingerprint changed. old=$_readyFingerprint new=$currentFingerprint',
      );
      _ready = false;
      _readyFingerprint = null;
      return false;
    }

    try {
      final store = await SecureStore.readAll();
      final serverUserId = store?['e2ee_server_user_id'];
      final serverDeviceId =
      int.tryParse(store?['e2ee_server_device_id'] ?? '');

      if (serverUserId == null || serverUserId.isEmpty) {
        _ready = false;
        _readyFingerprint = null;
        return false;
      }

      if (serverDeviceId == null || serverDeviceId <= 0) {
        _ready = false;
        _readyFingerprint = null;
        return false;
      }

      await E2EEManager().initialize();

      final hasSession = await E2EEManager().hasSession(
        userId: serverUserId,
        deviceId: serverDeviceId,
      );

      if (!hasSession) {
        AppLogger.w(
          '[E2EE] Ready fingerprint matched, but session is missing. Rebuilding readiness.',
        );
        _ready = false;
        _readyFingerprint = null;
        return false;
      }

      return true;
    } catch (e) {
      AppLogger.e('[E2EE] Reuse-check failed: $e');
      _ready = false;
      _readyFingerprint = null;
      return false;
    }
  }

  Future<void> _ensureReadyInternal() async {
    final registered = await E2EEDeviceRegistration.ensureDeviceRegistered();
    if (!registered) {
      throw Exception('E2EE device registration not ready');
    }

    await E2EEManager().initialize();

    final refreshed = await SecureStore.readAll();
    final freshServerUserId = refreshed?['e2ee_server_user_id'];
    final freshServerDeviceId = int.tryParse(refreshed?['e2ee_server_device_id'] ?? '');

    if (freshServerUserId == null || freshServerUserId.isEmpty) {
      throw Exception('Missing e2ee_server_user_id');
    }

    if (freshServerDeviceId == null || freshServerDeviceId <= 0) {
      throw Exception('Missing e2ee_server_device_id');
    }

    final manager = E2EEManager();

    final hasSession = await manager.hasSession(
      userId: freshServerUserId,
      deviceId: freshServerDeviceId,
    );

    if (!hasSession) {
      AppLogger.d('[E2EE] No session yet, establishing...');
      await manager.establishSession(
        userId: freshServerUserId,
        deviceId: freshServerDeviceId,
      );
    }

    final hasSessionAfter = await manager.hasSession(
      userId: freshServerUserId,
      deviceId: freshServerDeviceId,
    );

    if (!hasSessionAfter) {
      throw Exception('E2EE session could not be established');
    }
  }

  Future<String> _buildFingerprint() async {
    final store = await SecureStore.readAll();

    final apiUrl = (store?['apiUrl'] ?? '').trim();
    final provider = (store?['authProviderId'] ?? '').trim().toLowerCase();
    final email = (store?['email'] ?? '').trim().toLowerCase();
    final preferredUsername =
    (store?['preferred_username'] ?? '').trim().toLowerCase();
    final localDeviceId = (store?['e2ee_device_id'] ?? '').trim();
    final serverUserId = (store?['e2ee_server_user_id'] ?? '').trim();
    final serverDeviceId = (store?['e2ee_server_device_id'] ?? '').trim();

    final userIdentity = email.isNotEmpty ? email : preferredUsername;

    return [
      apiUrl,
      provider,
      userIdentity,
      localDeviceId,
      serverUserId,
      serverDeviceId,
    ].join('|');
  }

  void reset({String reason = 'unknown'}) {
    AppLogger.w('[E2EE] Coordinator reset. reason=$reason');
    _ready = false;
    _readyFingerprint = null;
    _inFlight = null;
  }
}