import 'dart:convert';
import 'dart:typed_data';

import 'package:app/components/app_logger.dart';
import 'package:pointycastle/export.dart';

// Decrypts AES-256-GCM data from the backend.
// The key must only be kept in memory.
//
// Supported formats:
// - Binary chunks: 8 byte header, then length (4 bytes, little endian),
//   nonce (12), ciphertext and tag (16) per chunk. Length 0 is the end.
// - JSON array of Base64 chunks (nonce, ciphertext, tag)
// - JSON object with nonce, ciphertext and tag
// - Raw bytes: nonce, ciphertext, tag
class AesGcmChunkedStreamDecoder {
  static const int _tagLength = 16; // 128 bit
  static const int _nonceLength = 12; // 96 bit
  static const int _tagBits = 128;

  // Header that marks the binary format.
  static const int _hvoeMagic0 = 0x48;
  static const int _hvoeMagic1 = 0x56;
  static const int _hvoeMagic2 = 0x4F;
  static const int _hvoeMagic3 = 0x45;
  static const int _hvoeHeaderLength = 8;

  // Decrypts the data with the key (64 hex characters).
  // Throws if the data was changed.
  static Uint8List decrypt(Uint8List encryptedBytes, String cekHex) {
    if (cekHex.length != 64) {
      throw ArgumentError(
          'cekHex must be 64 hex characters (256-bit key), got ${cekHex.length}');
    }

    final key = _hexToBytes(cekHex);

    if (_isHvoeFormat(encryptedBytes)) {
      AppLogger.d('[AesGcmDecoder] Detected HVOE binary chunked format');
      return _decryptHvoeFormat(encryptedBytes, key);
    }

    try {
      final bodyStr = utf8.decode(encryptedBytes, allowMalformed: true);
      final dynamic parsed = _tryParseJson(bodyStr);

      if (parsed is List) {
        return _decryptChunkArray(parsed, key);
      } else if (parsed is Map<String, dynamic>) {
        return _decryptEnvelopeObject(parsed, key);
      }
    } catch (e) {
      AppLogger.d('[AesGcmDecoder] JSON parse failed, treating as raw binary: $e');
    }

    return _decryptRawChunk(encryptedBytes, key);
  }

  static bool _isHvoeFormat(Uint8List data) {
    if (data.length < _hvoeHeaderLength) return false;
    return data[0] == _hvoeMagic0 &&
        data[1] == _hvoeMagic1 &&
        data[2] == _hvoeMagic2 &&
        data[3] == _hvoeMagic3;
  }

  static Uint8List _decryptHvoeFormat(Uint8List data, Uint8List key) {
    if (data.length < _hvoeHeaderLength) {
      throw FormatException('HVOE data too short: ${data.length} bytes');
    }
    if (data[4] != 0x01) {
      throw FormatException('Unsupported HVOE version: ${data[4]}');
    }

    var offset = _hvoeHeaderLength;
    final buffer = BytesBuilder();

    while (offset + 4 <= data.length) {
      final chunkLen = data[offset] |
          (data[offset + 1] << 8) |
          (data[offset + 2] << 16) |
          (data[offset + 3] << 24);
      offset += 4;

      if (chunkLen == 0) break;

      final end = offset + _nonceLength + chunkLen + _tagLength;
      if (end > data.length) {
        throw FormatException(
            'HVOE chunk out of bounds at offset $offset: need $end, have ${data.length}');
      }

      final nonce = data.sublist(offset, offset + _nonceLength);
      offset += _nonceLength;
      final ciphertext = data.sublist(offset, offset + chunkLen);
      offset += chunkLen;
      final tag = data.sublist(offset, offset + _tagLength);
      offset += _tagLength;

      final plain =
          _aesGcmDecrypt(key: key, nonce: nonce, ciphertext: ciphertext, tag: tag);
      buffer.add(plain);
      AppLogger.d('[AesGcmDecoder] HVOE chunk decrypted, plainSize=${plain.length}');
    }

    return buffer.takeBytes();
  }

  static Uint8List _decryptChunkArray(List<dynamic> chunks, Uint8List key) {
    final buffer = BytesBuilder();
    for (var i = 0; i < chunks.length; i++) {
      final chunkB64 = chunks[i] as String;
      final chunkBytes = base64Decode(chunkB64);
      final plain = _decryptRawChunk(chunkBytes, key);
      buffer.add(plain);
      AppLogger.d('[AesGcmDecoder] Chunk $i decrypted, size=${plain.length}');
    }
    return buffer.takeBytes();
  }

  static Uint8List _decryptEnvelopeObject(
      Map<String, dynamic> envelope, Uint8List key) {
    final nonce = base64Decode(envelope['nonce'] as String);
    final ciphertext = base64Decode(envelope['ciphertext'] as String);
    final tag = base64Decode(envelope['tag'] as String);
    return _aesGcmDecrypt(key: key, nonce: nonce, ciphertext: ciphertext, tag: tag);
  }

  static Uint8List _decryptRawChunk(Uint8List data, Uint8List key) {
    if (data.length < _nonceLength + _tagLength) {
      throw FormatException(
          'Chunk too short: ${data.length} bytes, minimum is ${_nonceLength + _tagLength}');
    }
    final nonce = data.sublist(0, _nonceLength);
    final tag = data.sublist(data.length - _tagLength);
    final ciphertext = data.sublist(_nonceLength, data.length - _tagLength);
    return _aesGcmDecrypt(key: key, nonce: nonce, ciphertext: ciphertext, tag: tag);
  }

  static Uint8List _aesGcmDecrypt({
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

  static dynamic _tryParseJson(String s) {
    try {
      return jsonDecode(s);
    } catch (_) {
      return null;
    }
  }

  static Uint8List _hexToBytes(String hex) {
    final result = Uint8List(hex.length ~/ 2);
    for (var i = 0; i < result.length; i++) {
      result[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return result;
  }
}
