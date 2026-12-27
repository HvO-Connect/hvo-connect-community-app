import 'package:app/src/e2ee/index.dart';
import 'package:app/components/app_logger.dart';

import 'e2ee_startup_coordinator.dart';

class E2EEManager {
  static final E2EEManager _instance = E2EEManager._internal();

  factory E2EEManager() {
    return _instance;
  }

  E2EEManager._internal();

  late SignalProtocolStoreImpl _store;
  late EncryptionService _encryptionService;
  late DeviceManagementService _deviceManagementService;

  bool _initialized = false;
  Future<void>? _initializeFuture;

  Future<void> initialize() async {
    if (_initialized) {
      AppLogger.d('[E2EE-Manager] Manager bereits initialisiert');
      return;
    }

    final inFlight = _initializeFuture;
    if (inFlight != null) {
      await inFlight;
      return;
    }

    final future = _initializeInternal();
    _initializeFuture = future;

    try {
      await future;
    } finally {
      if (identical(_initializeFuture, future)) {
        _initializeFuture = null;
      }
    }
  }

  Future<void> _initializeInternal() async {
    try {
      _store = SignalProtocolStoreImpl();
      _encryptionService = EncryptionService(store: _store);
      await _encryptionService.initialize();
    } on CorruptedE2EEStateException catch (e) {
      AppLogger.e('[E2EE-Manager] Korruptes lokales E2EE-State erkannt: $e');
      E2EEStartupCoordinator.instance.reset(
        reason: 'corrupted local E2EE state detected during manager initialization',
      );
      await resetLocalState();
      _store = SignalProtocolStoreImpl();
      _encryptionService = EncryptionService(store: _store);
      await _encryptionService.initialize();
    }

    _deviceManagementService = DeviceManagementService();
    _initialized = true;
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await initialize();
  }

  bool isE2EEEnabled() {
    return _initialized;
  }

  Future<void> resetLocalState() async {
    try {
      if (_initialized) {
        await _encryptionService.resetAllLocal();
      } else {
        try {
          await _encryptionService.resetAllLocal();
        } catch (_) {
          await SignalProtocolStoreImpl().clearE2EEData();
        }
      }
    } finally {
      _initialized = false;
    }
  }

  Future<void> resetSessionAndIdentity({
    required String userId,
    required int deviceId,
  }) async {
    await _ensureInitialized();
    await _encryptionService.resetSessionAndIdentity(userId, deviceId);
  }

  Future<Map<String, dynamic>> generateRegistrationBundle({
    required String userId,
    required int deviceId,
  }) async {
    await _ensureInitialized();

    return await _encryptionService.generatePreKeyBundle(
      userId: userId,
      deviceId: deviceId,
    );
  }

  Future<void> establishSession({
    required String userId,
    required int deviceId,
  }) async {
    await _ensureInitialized();

    try {
      final preKeyBundle =
          await _deviceManagementService.getPreKeyBundle(
        userId: userId,
        deviceId: deviceId,
      );

      await _encryptionService.buildSession(
        userId: userId,
        deviceId: deviceId,
        preKeyBundle: preKeyBundle,
      );

      AppLogger.d('[E2EE-Manager] Session mit $userId:$deviceId etabliert');
    } catch (e) {
      AppLogger.e('[E2EE-Manager] Fehler beim Etablieren der Session: $e');
      rethrow;
    }
  }

  Future<String> encryptMessage({
    required String userId,
    required int deviceId,
    required String plaintext,
  }) async {
    await _ensureInitialized();

    return await _encryptionService.encryptMessage(
      userId,
      deviceId,
      plaintext,
    );
  }

  Future<String> decryptMessage({
    required String userId,
    required int deviceId,
    required int messageType,
    required String payload,
  }) async {
    await _ensureInitialized();

    await E2EEManager().debugDumpLocalState();
    return await _encryptionService.decryptMessage(
      userId: userId,
      deviceId: deviceId,
      messageType: messageType,
      payload: payload,
    );
  }

  Future<bool> hasSession({
    required String userId,
    required int deviceId,
  }) async {
    await _ensureInitialized();
    return await _encryptionService.hasSession(userId, deviceId);
  }

  Future<void> debugDumpLocalState() async {
    await _ensureInitialized();
    await _store.debugDumpE2EEState();
  }
}

