import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

// Encrypts and decrypts files with AES-256-GCM.
// The key of the file is sent inside the end-to-end encrypted message.
class BinaryEncryptionService {
  static const int _keyLength = 32; // 256 bit
  static const int _nonceLength = 12; // 96 bit
  static const int _tagBits = 128; // 16 bytes

  static Uint8List generateKey() {
    final rng = Random.secure();
    return Uint8List.fromList(List.generate(_keyLength, (_) => rng.nextInt(256)));
  }

  static Uint8List generateNonce() {
    final rng = Random.secure();
    return Uint8List.fromList(List.generate(_nonceLength, (_) => rng.nextInt(256)));
  }

  // Encrypts the data and returns ciphertext and tag.
  static ({Uint8List ciphertext, Uint8List tag}) encrypt({
    required Uint8List key,
    required Uint8List nonce,
    required Uint8List plaintext,
  }) {
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(KeyParameter(key), _tagBits, nonce, Uint8List(0)),
      );

    final output = cipher.process(plaintext);
    final ciphertext = output.sublist(0, plaintext.length);
    final tag = output.sublist(plaintext.length);
    return (ciphertext: ciphertext, tag: tag);
  }

  // Decrypts the data. Throws if it was changed.
  static Uint8List decrypt({
    required Uint8List key,
    required Uint8List nonce,
    required Uint8List ciphertext,
    required Uint8List tag,
  }) {
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        false,
        AEADParameters(KeyParameter(key), _tagBits, nonce, Uint8List(0)),
      );

    final combined = Uint8List(ciphertext.length + tag.length)
      ..setAll(0, ciphertext)
      ..setAll(ciphertext.length, tag);

    return cipher.process(combined);
  }

  // Encrypts a file and puts it with its key into a JSON message.
  // The message has to be encrypted before it is sent.
  static String wrapBinaryUpload({
    required Uint8List bytes,
    required String contentType,
  }) {
    final key = generateKey();
    final nonce = generateNonce();
    final (:ciphertext, :tag) = encrypt(key: key, nonce: nonce, plaintext: bytes);

    return jsonEncode({
      '__type': 'binary_upload',
      'contentType': contentType,
      'key': base64Encode(key),
      'nonce': base64Encode(nonce),
      'tag': base64Encode(tag),
      'ciphertext': base64Encode(ciphertext),
      'size': bytes.length,
    });
  }

  // Decrypts a file received from the backend. Throws if it was changed.
  static Uint8List unwrapBinaryAttachment({
    required String keyMaterialJson,
    required String ciphertextB64,
  }) {
    final Map<String, dynamic> km;
    try {
      km = jsonDecode(keyMaterialJson) as Map<String, dynamic>;
    } catch (e) {
      throw FormatException('binary_attachment: invalid key material JSON – $e');
    }

    final key = Uint8List.fromList(base64Decode(km['key'] as String));
    final nonce = Uint8List.fromList(base64Decode(km['nonce'] as String));
    final tag = Uint8List.fromList(base64Decode(km['tag'] as String));
    final ciphertext = Uint8List.fromList(base64Decode(ciphertextB64));

    return decrypt(key: key, nonce: nonce, ciphertext: ciphertext, tag: tag);
  }
}
