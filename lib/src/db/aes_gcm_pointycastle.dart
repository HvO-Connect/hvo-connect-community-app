import 'dart:typed_data';

import 'package:pointycastle/export.dart';

// AES-256-GCM in pure Dart, only used outside the browser.
class AesGcm {
  static const _tagBits = 128;

  final Uint8List _key;

  AesGcm(Uint8List key) : _key = key;

  Future<Uint8List> encrypt(Uint8List nonce, Uint8List aad, Uint8List plaintext) async =>
      _cipher(true, nonce, aad).process(plaintext);

  // Throws if the key is wrong or the data was changed.
  Future<Uint8List> decrypt(Uint8List nonce, Uint8List aad, Uint8List sealed) async =>
      _cipher(false, nonce, aad).process(sealed);

  GCMBlockCipher _cipher(bool forEncryption, Uint8List nonce, Uint8List aad) {
    return GCMBlockCipher(AESEngine())
      ..init(forEncryption, AEADParameters(KeyParameter(_key), _tagBits, nonce, aad));
  }
}
