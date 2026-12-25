import 'package:app/components/app_logger.dart';
import 'package:app/src/secure_store.dart';
import 'package:libsignal_protocol_dart/libsignal_protocol_dart.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

class CorruptedE2EEStateException implements Exception {
  final String message;
  CorruptedE2EEStateException(this.message);

  @override
  String toString() => 'CorruptedE2EEStateException: $message';
}

class SignalProtocolStoreImpl
    implements
        SignalProtocolStore,
        IdentityKeyStore,
        PreKeyStore,
        SignedPreKeyStore,
        SessionStore {
  static const String _registrationIdKey = 'registration_id';
  static const String _preKeyPrefix = 'pre_key_';
  static const String _signedPreKeyPrefix = 'signed_pre_key_';
  static const String _sessionPrefix = 'session_';

  late int _registrationId;
  late IdentityKeyPair _identityKeyPair;

  Future<void> initialize() async {
    try {
      await _initializeInternal();
    } catch (e) {
      if (!_isRecoverableSecureStoreError(e)) {
        rethrow;
      }
      await clearE2EEData();
      await _initializeInternal();
    }
  }

  bool _isRecoverableSecureStoreError(Object e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('key mismatch') ||
        msg.contains('cipher') ||
        msg.contains('keychainaccess') ||
        msg.contains('keystore') ||
        msg.contains('algorithm') ||
        msg.contains('badpadding');
  }

  Future<void> _initializeInternal() async {
    final isDeviceRegistered = await SecureStore.read(key: 'e2ee_device_registered') == 'true';
    final storedRegId = await SecureStore.read(key: _registrationIdKey);
    if (isDeviceRegistered && (storedRegId == null || storedRegId.isEmpty)) {
      throw CorruptedE2EEStateException(
        'E2EE device is marked as registered, but registration_id is missing.',
      );
    }

    if (storedRegId != null && storedRegId.isNotEmpty) {
      try {
        _registrationId = int.parse(storedRegId);
      } catch (e) {
        throw CorruptedE2EEStateException(
          'Invalid registration_id: $e',
        );
      }
    } else {
      _registrationId = generateRegistrationId(false);
      await SecureStore.write(
        key: _registrationIdKey,
        value: _registrationId.toString(),
      );
    }

    final identityKeyKey = 'identity_key_pair_$_registrationId';
    final storedKeyPair = await SecureStore.read(key: identityKeyKey);
    if (isDeviceRegistered && (storedKeyPair == null || storedKeyPair.isEmpty)) {
      throw CorruptedE2EEStateException(
        'E2EE device is marked as registered, but $identityKeyKey is missing.',
      );
    }

    if (storedKeyPair != null && storedKeyPair.isNotEmpty) {
      try {
        final bytes = base64Decode(storedKeyPair);
        _identityKeyPair = IdentityKeyPair.fromSerialized(bytes);
      } catch (e) {
        throw CorruptedE2EEStateException('Invalid identity_key_pair: $e');
      }
    } else {
      _identityKeyPair = generateIdentityKeyPair();
      await SecureStore.write(
        key: identityKeyKey,
        value: base64Encode(_identityKeyPair.serialize()),
      );
    }
  }

  @override
  Future<int> getLocalRegistrationId() async => _registrationId;

  @override
  Future<IdentityKeyPair> getIdentityKeyPair() async {
    return _identityKeyPair;
  }

  @override
  Future<bool> saveIdentity(
      SignalProtocolAddress address, IdentityKey? identityKey) async {
    if (identityKey == null) return false;
    final key = _getStorageKey(address, 'identity');
    final serialized = base64Encode(identityKey.serialize());
    await SecureStore.write(key: key, value: serialized);
    return true;
  }

  // The first key of a contact is trusted automatically.
  @override
  Future<bool> isTrustedIdentity(SignalProtocolAddress address,
      IdentityKey? identityKey, Direction direction) async {
    if (identityKey == null) return false;
    final key = _getStorageKey(address, 'identity');
    final stored = await SecureStore.read(key: key);
    if (stored == null) return true;

    try {
      final storedKeyBytes = base64Decode(stored);
      final storedKey = IdentityKey.fromBytes(Uint8List.fromList(storedKeyBytes), 0);
      final currentKeyBytes = identityKey.serialize();
      final storedKeyBytesCompare = storedKey.serialize();

      return _bytesEqual(currentKeyBytes, storedKeyBytesCompare);
    } catch (e) {
      return false;
    }
  }

  @override
  Future<IdentityKey?> getIdentity(SignalProtocolAddress address) async {
    final key = _getStorageKey(address, 'identity');
    final stored = await SecureStore.read(key: key);
    if (stored == null) return null;

    try {
      final bytes = base64Decode(stored);
      return IdentityKey.fromBytes(Uint8List.fromList(bytes), 0);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<PreKeyRecord> loadPreKey(int preKeyId) async {
    final serialized = await SecureStore.read(key: '$_preKeyPrefix$preKeyId');
    if (serialized == null) {
      throw Exception('PreKey not found: $preKeyId');
    }
    try {
      final bytes = base64Decode(serialized);
      return PreKeyRecord.fromBuffer(Uint8List.fromList(bytes));
    } catch (e) {
      throw Exception('Fehler beim Laden von PreKey $preKeyId: $e');
    }
  }

  @override
  Future<void> storePreKey(int preKeyId, PreKeyRecord record) async {
    try {
      final serialized = base64Encode(record.serialize());
      await SecureStore.write(
        key: '$_preKeyPrefix$preKeyId',
        value: serialized,
      );
    } catch (e) {
      throw Exception('Fehler beim Speichern von PreKey $preKeyId: $e');
    }
  }

  @override
  Future<bool> containsPreKey(int preKeyId) async {
    try {
      final stored = await SecureStore.read(key: '$_preKeyPrefix$preKeyId');
      return stored != null;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> removePreKey(int preKeyId) async {
    try {
      await SecureStore.delete(key: '$_preKeyPrefix$preKeyId');
    } catch (e) {
      // Ignore errors while deleting.
    }
  }

  @override
  Future<SignedPreKeyRecord> loadSignedPreKey(int signedPreKeyId) async {
    final serialized =
        await SecureStore.read(key: '$_signedPreKeyPrefix$signedPreKeyId');
    if (serialized == null) {
      throw Exception('SignedPreKey not found: $signedPreKeyId');
    }
    try {
      final bytes = base64Decode(serialized);
      return SignedPreKeyRecord.fromSerialized(bytes);
    } catch (e) {
      throw Exception('Fehler beim Laden von SignedPreKey $signedPreKeyId: $e');
    }
  }

  @override
  Future<List<SignedPreKeyRecord>> loadSignedPreKeys() async {
    try {
      final keys = await SecureStore.getAllKeys();
      final records = <SignedPreKeyRecord>[];

      if (keys == null) return records;

      for (final key in keys) {
        if (!key.startsWith(_signedPreKeyPrefix)) continue;

        try {
          final serialized = await SecureStore.read(key: key);
          if (serialized == null || serialized.isEmpty) continue;

          final bytes = base64Decode(serialized);
          records.add(SignedPreKeyRecord.fromSerialized(bytes));
        } catch (_) {
          // Skip invalid entries.
        }
      }
      return records;
    } catch (_) {
      return <SignedPreKeyRecord>[];
    }
  }

  @override
  Future<void> storeSignedPreKey(
      int signedPreKeyId, SignedPreKeyRecord record) async {
    try {
      final serialized = base64Encode(record.serialize());
      await SecureStore.write(
        key: '$_signedPreKeyPrefix$signedPreKeyId',
        value: serialized,
      );
    } catch (e) {
      throw Exception('Fehler beim Speichern von SignedPreKey $signedPreKeyId: $e');
    }
  }

  @override
  Future<bool> containsSignedPreKey(int signedPreKeyId) async {
    try {
      final stored =
          await SecureStore.read(key: '$_signedPreKeyPrefix$signedPreKeyId');
      return stored != null;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> removeSignedPreKey(int signedPreKeyId) async {
    try {
      await SecureStore.delete(key: '$_signedPreKeyPrefix$signedPreKeyId');
    } catch (e) {
      // Ignore errors while deleting.
    }
  }

  @override
  Future<SessionRecord> loadSession(SignalProtocolAddress address) async {
    final key = _getStorageKey(address, 'session');

    final serialized = await SecureStore.read(key: key);
    if (serialized == null || serialized.isEmpty) {
      return SessionRecord();
    }

    try {
      final bytes = base64Decode(serialized);
      return SessionRecord.fromSerialized(bytes);
    } catch (e) {
      try {
        await SecureStore.delete(key: key);
      } catch (_) {}

      throw CorruptedE2EEStateException(
        'Invalid session for ${address.getName()}:${address.getDeviceId()}: $e',
      );
    }
  }

  @override
  Future<void> storeSession(
      SignalProtocolAddress address, SessionRecord record) async {
    final key = _getStorageKey(address, 'session');
    try {
      final serialized = base64Encode(record.serialize());
      await SecureStore.write(key: key, value: serialized);
    } catch (e) {
      throw Exception('Fehler beim Speichern der Session: $e');
    }
  }

  @override
  Future<bool> containsSession(SignalProtocolAddress address) async {
    final key = _getStorageKey(address, 'session');
    try {
      final serialized = await SecureStore.read(key: key);
      if (serialized == null || serialized.isEmpty) {
        return false;
      }

      final bytes = base64Decode(serialized);
      SessionRecord.fromSerialized(bytes);

      return true;
    } catch (e) {
      try {
        await SecureStore.delete(key: key);
      } catch (_) {}
      AppLogger.e(
        '[E2EE] Korruptes Session-State erkannt und gelöscht für '
            '${address.getName()}:${address.getDeviceId()} - $e',
      );
      return false;
    }
  }

  @override
  Future<void> deleteSession(SignalProtocolAddress address) async {
    final key = _getStorageKey(address, 'session');
    try {
      await SecureStore.delete(key: key);
    } catch (e) {
      // Ignore errors while deleting.
    }
  }

  @override
  Future<void> deleteAllSessions(String name) async {
    try {
      final keys = await SecureStore.getAllKeys();
      if (keys == null) return;
      for (final entry in keys) {
        if (entry.startsWith('$_sessionPrefix$name')) {
          await SecureStore.delete(key: entry);
        }
      }
    } catch (e) {
      // Ignore errors.
    }
  }

  @override
  Future<List<int>> getSubDeviceSessions(String name) async {
    try {
      final keys = await SecureStore.getAllKeys();
      final deviceIds = <int>[];

      if (keys == null) return deviceIds;

      for (final entry in keys) {
        if (entry.startsWith('$_sessionPrefix$name')) {
          final parts = entry.split('_');
          if (parts.length >= 2) {
            try {
              final deviceId = int.parse(parts.last);
              deviceIds.add(deviceId);
            } catch (e) {
              // Ignored on purpose.
            }
          }
        }
      }
      return deviceIds;
    } catch (e) {
      return <int>[];
    }
  }

  Future<void> debugDumpE2EEState() async {
    final keys = await SecureStore.getAllKeys() ?? <String>[];

    AppLogger.d('[E2EE][DEBUG] ===== META =====');
    for (final k in const [
      'e2ee_device_registered',
      'e2ee_user_id',
      'e2ee_device_id',
      'e2ee_server_user_id',
      'e2ee_server_device_id',
      'e2ee_device_entity_id',
      'registration_id',
    ]) {
      AppLogger.d('[E2EE][DEBUG] $k = ${await SecureStore.read(key: k)}');
    }

    AppLogger.d('[E2EE][DEBUG] ===== SESSIONS =====');
    final sessionKeys = keys.where((k) => k.startsWith(_sessionPrefix)).toList()
      ..sort();

    if (sessionKeys.isEmpty) {
      AppLogger.d('[E2EE][DEBUG] Keine Session-Keys gefunden');
    }

    for (final key in sessionKeys) {
      final raw = await SecureStore.read(key: key);
      if (raw == null || raw.isEmpty) {
        AppLogger.d('[E2EE][DEBUG] $key -> leer');
        continue;
      }

      try {
        final bytes = base64Decode(raw);
        SessionRecord.fromSerialized(bytes);
        AppLogger.d('[E2EE][DEBUG] $key -> VALID (${bytes.length} bytes)');
      } catch (e) {
        AppLogger.e('[E2EE][DEBUG] $key -> INVALID: $e');
      }
    }

    AppLogger.d('[E2EE][DEBUG] ===== IDENTITIES =====');
    final identityKeys = keys.where((k) => k.startsWith('identity_')).toList()
      ..sort();

    for (final key in identityKeys) {
      AppLogger.d('[E2EE][DEBUG] $key');
    }
  }

  String _getStorageKey(SignalProtocolAddress address, String type) {
    return '${type}_${address.getName()}_${address.getDeviceId()}';
  }

  bool _bytesEqual(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Future<List<Map<String, dynamic>>> exportPreKeysAsync(
      List<int> preKeyIds) async {
    final preKeys = <Map<String, dynamic>>[];

    for (final preKeyId in preKeyIds) {
      try {
        final record = await loadPreKey(preKeyId);
        preKeys.add({
          'id': preKeyId,
          'key': base64Encode(record.serialize()),
        });
      } catch (e) {
        // Ignored on purpose.
      }
    }

    return preKeys;
  }

  Future<Map<String, dynamic>> exportSignedPreKeyAsync(
      int signedPreKeyId) async {
    try {
      final record = await loadSignedPreKey(signedPreKeyId);
      final signature = record.signature;

      return {
        'id': signedPreKeyId,
        'key': base64Encode(record.serialize()),
        'signature': base64Encode(signature),
      };
    } catch (e) {
      throw Exception('Fehler beim Exportieren des SignedPreKey: $e');
    }
  }

  Map<String, dynamic> exportIdentityKeyBundle() {
    return {
      'registrationId': _registrationId,
      'identityKey': base64Encode(_identityKeyPair.getPublicKey().serialize()),
    };
  }

  Future<void> clearTrustedIdentity(SignalProtocolAddress address) async {
    final key = _getStorageKey(address, 'identity');
    try {
      await SecureStore.delete(key: key);
    } catch (_) {}
  }

  Future<void> clearE2EEData() async {
    try {
      final keys = await SecureStore.getAllKeys();
      if (keys == null) return;

      for (final key in keys) {
        if (_isE2EEKey(key)) {
          await SecureStore.delete(key: key);
        }
      }

      AppLogger.d('[E2EE] Nur E2EE-Keys wurden aus dem SecureStore entfernt');
    } catch (e) {
      AppLogger.e('[E2EE] Fehler beim gezielten Löschen der E2EE-Keys: $e');
      rethrow;
    }
  }

  bool _isE2EEKey(String key) {
    return key == _registrationIdKey ||
        key.startsWith('identity_key_pair_') ||
        key.startsWith(_preKeyPrefix) ||
        key.startsWith(_signedPreKeyPrefix) ||
        key.startsWith(_sessionPrefix) ||
        key.startsWith('identity_') ||
        key.startsWith('e2ee_');
  }
}

