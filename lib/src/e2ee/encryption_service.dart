import 'package:libsignal_protocol_dart/libsignal_protocol_dart.dart';
import 'package:app/src/e2ee/signal_protocol_store.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:fixnum/fixnum.dart';
import 'package:app/components/app_logger.dart';

class EncryptionException implements Exception {
  final String message;
  EncryptionException(this.message);

  @override
  String toString() => 'EncryptionException: $message';
}

class EncryptionService {
  final SignalProtocolStoreImpl _store;

  final Map<String, SessionCipher> _sessionCipherCache = {};

  EncryptionService({required SignalProtocolStoreImpl store}) : _store = store;

  Future<void> initialize() async {
    await _store.initialize();
    AppLogger.d('[E2EE] EncryptionService initialized');
  }

  Future<void> resetAllLocal() async {
    _sessionCipherCache.clear();
    await _store.clearE2EEData();
  }

  Future<Map<String, dynamic>> generatePreKeyBundle({
    required String userId,
    required int deviceId,
    int preKeyCount = 100,
  }) async {
    try {
      final preKeyRecords = <int, PreKeyRecord>{};
      for (int i = 0; i < preKeyCount; i++) {
        final preKeyId = (DateTime.now().millisecondsSinceEpoch ~/ 1000) + i;
        final keyPair = Curve.generateKeyPair();
        final preKeyRecord = PreKeyRecord(preKeyId, keyPair);
        preKeyRecords[preKeyId] = preKeyRecord;
        await _store.storePreKey(preKeyId, preKeyRecord);
      }

      final signedPreKeyId = 1;
      final signedKeyPair = Curve.generateKeyPair();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final identityKeyPair = await _store.getIdentityKeyPair();
      final signature = Curve.calculateSignature(
        identityKeyPair.getPrivateKey(),
        signedKeyPair.publicKey.serialize(),
      );

      final signedPreKeyRecord = SignedPreKeyRecord(
        signedPreKeyId,
        Int64(timestamp),
        signedKeyPair,
        signature,
      );
      await _store.storeSignedPreKey(signedPreKeyId, signedPreKeyRecord);

      final selectedPreKeyEntry = preKeyRecords.entries.first;
      final selectedPreKeyId = selectedPreKeyEntry.key;
      final selectedPreKeyPublic = base64Encode(
        selectedPreKeyEntry.value.getKeyPair().publicKey.serialize(),
      );

      return {
        'userId': userId,
        'deviceId': deviceId,
        'registrationId': await _store.getLocalRegistrationId(),
        'identityPublicKey': base64Encode(
          (await _store.getIdentityKeyPair()).getPublicKey().serialize(),
        ),
        'signedPreKey': {
          'keyId': signedPreKeyId,
          'publicKey': base64Encode(signedKeyPair.publicKey.serialize()),
          'signature': base64Encode(signature),
        },
        'signedPreKeyId': signedPreKeyId,
        'signedPreKeyPublic': base64Encode(signedKeyPair.publicKey.serialize()),
        'signedPreKeySignature': base64Encode(signature),
        'preKeyId': selectedPreKeyId,
        'preKeyPublic': selectedPreKeyPublic,
        'preKeys': preKeyRecords.entries
            .map((entry) => {
                  'keyId': entry.key,
                  'publicKey': base64Encode(
                    entry.value.getKeyPair().publicKey.serialize(),
                  ),
                })
            .toList(),
      };
    } catch (e) {
      throw EncryptionException('Fehler beim Generieren des PreKey Bundle: $e');
    }
  }

  Future<void> buildSession({
    required String userId,
    required int deviceId,
    required Map<String, dynamic> preKeyBundle,
  }) async {
    try {
      final address = SignalProtocolAddress(userId, deviceId);

      final hasSession = await _store.containsSession(address);
      if (hasSession) {
        AppLogger.d('[E2EE] Session bereits vorhanden für $userId:$deviceId');
        return;
      }

      final registrationId = preKeyBundle['registrationId'] as int;
      final identityKeyData = _normalizePublicKeyBytes(
        Uint8List.fromList(base64Decode(preKeyBundle['identityPublicKey'] as String)),
      );
      final identityKey = IdentityKey.fromBytes(identityKeyData, 0);

      final signedPreKeyId = preKeyBundle['signedPreKeyId'] as int;
      final signedPreKeyPublic = Curve.decodePoint(
        _normalizePublicKeyBytes(
          Uint8List.fromList(base64Decode(preKeyBundle['signedPreKeyPublic'] as String)),
        ),
        0,
      );
      final signedPreKeySignature = Uint8List.fromList(
        base64Decode(preKeyBundle['signedPreKeySignature'] as String),
      );

      final int? preKeyId = preKeyBundle['preKeyId'] as int?;
      ECPublicKey? preKeyPublic;
      final preKeyPublicB64 = preKeyBundle['preKeyPublic'] as String?;
      if (preKeyId != null && preKeyPublicB64 != null && preKeyPublicB64.isNotEmpty) {
        preKeyPublic = Curve.decodePoint(
          _normalizePublicKeyBytes(
            Uint8List.fromList(base64Decode(preKeyPublicB64)),
          ),
          0,
        );
      }

      final bundle = PreKeyBundle(
        registrationId,
        deviceId,
        preKeyId,
        preKeyPublic,
        signedPreKeyId,
        signedPreKeyPublic,
        signedPreKeySignature,
        identityKey,
      );

      final sessionBuilder = SessionBuilder(_store, _store, _store, _store, address);
      await sessionBuilder.processPreKeyBundle(bundle);

      _sessionCipherCache.remove('$userId:$deviceId');
      AppLogger.d('[E2EE] Session aufgebaut für $userId:$deviceId');
    } catch (e) {
      _sessionCipherCache.remove('$userId:$deviceId');
      try {
        await _store.deleteSession(SignalProtocolAddress(userId, deviceId));
      } catch (_) {}

      throw EncryptionException('Fehler beim Aufbau der Session: $e');
    }
  }

  Future<String> encryptMessage(
    String userId,
    int deviceId,
    String plaintext,
  ) async {
    final address = SignalProtocolAddress(userId, deviceId);
    final cacheKey = '$userId:$deviceId';

    try {
      final hasSession = await _store.containsSession(address);
      if (!hasSession) {
        throw EncryptionException('Keine Session für $userId:$deviceId.');
      }

      if (!_sessionCipherCache.containsKey(cacheKey)) {
        _sessionCipherCache[cacheKey] = SessionCipher(_store, _store, _store, _store, address);
      }
      final cipher = _sessionCipherCache[cacheKey]!;

      final ciphertext = await cipher.encrypt(
        Uint8List.fromList(utf8.encode(plaintext)),
      );

      final encryptedData = {
        'type': ciphertext.getType(),
        'body': base64Encode(ciphertext.serialize()),
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      return jsonEncode(encryptedData);
    } catch (e) {
      _sessionCipherCache.remove(cacheKey);

      try {
        await _store.deleteSession(address);
      } catch (_) {}

      throw EncryptionException('Fehler beim Verschlüsseln: $e');
    }
  }

  Future<String> decryptMessage({
    required String userId,
    required int deviceId,
    required int messageType,
    required String payload,
  }) async {
    try {
      final address = SignalProtocolAddress(userId, deviceId);

      final cacheKey = '$userId:$deviceId';
      _sessionCipherCache.putIfAbsent(
        cacheKey,
            () => SessionCipher(_store, _store, _store, _store, address),
      );

      final cipher = _sessionCipherCache[cacheKey]!;
      final ciphertextBytes = base64Decode(payload);

      final Uint8List plaintext;
      if (messageType == CiphertextMessage.prekeyType) {
        final preKeySignalMessage = PreKeySignalMessage(ciphertextBytes);
        plaintext = await cipher.decrypt(preKeySignalMessage);
      } else if (messageType == CiphertextMessage.whisperType) {
        final signalMessage = SignalMessage.fromSerialized(ciphertextBytes);
        plaintext = await cipher.decryptFromSignal(signalMessage);
      } else {
        throw EncryptionException('Unbekannter messageType: $messageType');
      }

      return utf8.decode(plaintext);
    } catch (e) {
      throw EncryptionException('Fehler beim Entschlüsseln: $e');
    }
  }

  Future<bool> hasSession(String userId, int deviceId) async {
    final address = SignalProtocolAddress(userId, deviceId);
    final exists = await _store.containsSession(address);
    if (!exists) {
      _sessionCipherCache.remove('$userId:$deviceId');
    }
    return exists;
  }

  Future<void> resetSessionAndIdentity(String userId, int deviceId) async {
    final address = SignalProtocolAddress(userId, deviceId);
    await _store.deleteSession(address);
    await _store.clearTrustedIdentity(address);
    _sessionCipherCache.remove('$userId:$deviceId');
    AppLogger.d('[E2EE] Session + IdentityKey zurückgesetzt für $userId:$deviceId');
  }

  Uint8List _normalizePublicKeyBytes(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw EncryptionException('Public key bytes are empty');
    }

    if (bytes[0] != 0x30) {
      return bytes;
    }

    final extracted = _extractPublicKeyFromSubjectPublicKeyInfo(bytes);
    if (extracted.isNotEmpty) {
      return extracted;
    }
    return bytes;
  }

  Uint8List _extractPublicKeyFromSubjectPublicKeyInfo(Uint8List der) {
    var offset = 0;
    if (der.length < 2 || der[offset++] != 0x30) {
      return Uint8List(0);
    }

    final lengthResult = _readDerLength(der, offset);
    offset = lengthResult.offset;

    while (offset < der.length) {
      final tag = der[offset++];
      final itemLenRes = _readDerLength(der, offset);
      final itemLen = itemLenRes.length;
      offset = itemLenRes.offset;

      if (tag == 0x03) {
        if (itemLen < 1) return Uint8List(0);
        final unusedBits = der[offset];
        if (unusedBits != 0) {
          throw EncryptionException('Unsupported BIT STRING unused bits: $unusedBits');
        }
        return der.sublist(offset + 1, offset + itemLen);
      }

      offset += itemLen;
    }

    return Uint8List(0);
  }

  _DerLengthResult _readDerLength(Uint8List bytes, int offset) {
    if (offset >= bytes.length) {
      throw EncryptionException('DER length encoding truncated');
    }

    final first = bytes[offset++];
    if (first < 0x80) {
      return _DerLengthResult(first, offset);
    }

    final numBytes = first & 0x7F;
    if (numBytes == 0 || numBytes > 4 || offset + numBytes > bytes.length) {
      throw EncryptionException('Unsupported DER length encoding');
    }

    var length = 0;
    for (var i = 0; i < numBytes; i++) {
      length = (length << 8) | bytes[offset++];
    }

    return _DerLengthResult(length, offset);
  }
}

class _DerLengthResult {
  final int length;
  final int offset;

  _DerLengthResult(this.length, this.offset);
}

