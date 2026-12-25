import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'aes_gcm.dart';

// ignores its cipher and stores plain JS objects in IndexedDB, so the values
// Encrypts the values of the web database with AES-256-GCM.
// The key is only kept in memory.
class WebStorageCipher {
  static const int keyLength = 32; // AES-256
  static const int _nonceLength = 12; // GCM standard nonce

  // Marks an encrypted value, other values are rejected.
  static const int formatVersion = 1;

  final AesGcm _aes;
  final Random _random;

  WebStorageCipher(List<int> key, {Random? random})
      : _aes = AesGcm(Uint8List.fromList(_checked(key))),
        _random = random ?? Random.secure();

  static List<int> _checked(List<int> key) {
    if (key.length != keyLength) {
      throw ArgumentError('Web storage key must be $keyLength bytes');
    }
    return key;
  }

  // Encrypts a value.
  // The context binds the value to its box and key.
  Future<Map<String, dynamic>> encrypt(Object? value, {required String context}) async {
    final nonce = Uint8List.fromList(List.generate(_nonceLength, (_) => _random.nextInt(256)));
    final plaintext = Uint8List.fromList(utf8.encode(jsonEncode(value)));
    final sealed = await _aes.encrypt(nonce, _aad(context), plaintext);
    return {
      'v': formatVersion,
      'n': base64Encode(nonce),
      'c': base64Encode(sealed),
    };
  }

  // Decrypts a value. Throws if the key is wrong or the data was changed.
  // Error details are not logged.
  Future<Object?> decrypt(Object? stored, {required String context}) async {
    if (stored is! Map || stored['v'] != formatVersion) {
      throw const WebStorageDecryptException('not an encrypted value');
    }
    try {
      final nonce = base64Decode(stored['n'] as String);
      final sealed = base64Decode(stored['c'] as String);
      final plaintext = await _aes.decrypt(nonce, _aad(context), sealed);
      return jsonDecode(utf8.decode(plaintext));
    } catch (_) {
      throw const WebStorageDecryptException('authentication failed');
    }
  }

  static Uint8List _aad(String context) => Uint8List.fromList(utf8.encode(context));
}

class WebStorageDecryptException implements Exception {
  final String reason;
  const WebStorageDecryptException(this.reason);

  @override
  String toString() => 'WebStorageDecryptException: $reason';
}
