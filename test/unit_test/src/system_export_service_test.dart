import 'dart:convert';
import 'dart:typed_data';

import 'package:app/src/e2ee/aes_gcm_chunked_stream_decoder.dart';
import 'package:app/src/e2ee/binary_encryption_service.dart';
import 'package:app/src/system_export/models/export_metadata.dart';
import 'package:app/src/system_export/models/import_result.dart';
import 'package:flutter_test/flutter_test.dart';

// Helper for the import result tests.
class _ImportResultHelper {
  static ImportResult fromJson(Map<String, dynamic> json) =>
      ImportResult.fromJson(json);
}

void main() {
  group('ExportMetadata', () {
    test('fromJson / toJson round-trip', () {
      final json = {
        'objectName': 'export-2026-04-01-12345.zip',
        'createdAt': '2026-04-01T12:00:00Z',
        'scope': 'all',
        'status': 'completed',
        'objectSize': 1234567,
      };

      final meta = ExportMetadata.fromJson(json);

      expect(meta.id, 'export-2026-04-01-12345.zip');
      expect(meta.objectName, 'export-2026-04-01-12345.zip');
      expect(meta.scope, 'all');
      expect(meta.status, 'completed');
      expect(meta.size, 1234567);
      expect(meta.isCompleted, isTrue);
      expect(meta.isPending, isFalse);
      expect(meta.isFailed, isFalse);

      final roundTripped = ExportMetadata.fromJson(meta.toJson());
      expect(roundTripped.id, meta.id);
      expect(roundTripped.objectName, meta.objectName);
    });

    test('status helpers: pending', () {
      final meta = ExportMetadata(
        id: 'x',
        objectName: 'x.hvoe',
        createdAt: DateTime.now(),
        scope: 'groups',
        status: 'pending',
      );
      expect(meta.isPending, isTrue);
      expect(meta.isCompleted, isFalse);
      expect(meta.isFailed, isFalse);
    });

    test('status helpers: failed', () {
      final meta = ExportMetadata(
        id: 'x',
        objectName: 'x.hvoe',
        createdAt: DateTime.now(),
        scope: 'all',
        status: 'failed',
      );
      expect(meta.isFailed, isTrue);
    });
  });

  group('ImportResult', () {
    test('fromJson success', () {
      final result = _ImportResultHelper.fromJson({
        'success': true,
        'message': 'Import completed',
      });
      expect(result.success, isTrue);
      expect(result.message, 'Import completed');
    });

    test('fromJson failure with missing success field defaults to false', () {
      final result = _ImportResultHelper.fromJson({
        'message': 'something went wrong',
      });
      expect(result.success, isFalse);
    });
  });

  group('AesGcmChunkedStreamDecoder', () {
    test('decrypt(encrypt(plaintext)) == plaintext – Variant C (raw bytes)', () {
      final key = BinaryEncryptionService.generateKey();
      final nonce = BinaryEncryptionService.generateNonce();
      final plaintext = utf8.encode('Hello, HvO-Connect export!');

      final (:ciphertext, :tag) = BinaryEncryptionService.encrypt(
        key: key,
        nonce: nonce,
        plaintext: Uint8List.fromList(plaintext),
      );

      final wireBytes = Uint8List(nonce.length + ciphertext.length + tag.length)
        ..setAll(0, nonce)
        ..setAll(nonce.length, ciphertext)
        ..setAll(nonce.length + ciphertext.length, tag);

      final cekHex = key.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      final decrypted = AesGcmChunkedStreamDecoder.decrypt(wireBytes, cekHex);
      expect(utf8.decode(decrypted), 'Hello, HvO-Connect export!');
    });

    test('decrypt – Variant B (JSON envelope object)', () {
      final key = BinaryEncryptionService.generateKey();
      final nonce = BinaryEncryptionService.generateNonce();
      final plaintext = Uint8List.fromList(utf8.encode('Variant B test'));

      final (:ciphertext, :tag) = BinaryEncryptionService.encrypt(
        key: key,
        nonce: nonce,
        plaintext: plaintext,
      );

      final envelope = jsonEncode({
        'nonce': base64Encode(nonce),
        'ciphertext': base64Encode(ciphertext),
        'tag': base64Encode(tag),
      });

      final cekHex = key.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      final wireBytes = Uint8List.fromList(utf8.encode(envelope));
      final decrypted = AesGcmChunkedStreamDecoder.decrypt(wireBytes, cekHex);
      expect(utf8.decode(decrypted), 'Variant B test');
    });

    test('decrypt – Variant A (JSON array of base64 chunks)', () {
      final key = BinaryEncryptionService.generateKey();
      final nonce1 = BinaryEncryptionService.generateNonce();
      final nonce2 = BinaryEncryptionService.generateNonce();

      final chunk1 = Uint8List.fromList(utf8.encode('chunk ONE'));
      final chunk2 = Uint8List.fromList(utf8.encode(' chunk TWO'));

      final r1 = BinaryEncryptionService.encrypt(
        key: key, nonce: nonce1, plaintext: chunk1,
      );
      final r2 = BinaryEncryptionService.encrypt(
        key: key, nonce: nonce2, plaintext: chunk2,
      );

      Uint8List makeChunkB64bytes(Uint8List nonce, Uint8List ct, Uint8List t) {
        return Uint8List(nonce.length + ct.length + t.length)
          ..setAll(0, nonce)
          ..setAll(nonce.length, ct)
          ..setAll(nonce.length + ct.length, t);
      }

      final jsonArray = jsonEncode([
        base64Encode(makeChunkB64bytes(nonce1, r1.ciphertext, r1.tag)),
        base64Encode(makeChunkB64bytes(nonce2, r2.ciphertext, r2.tag)),
      ]);

      final cekHex = key.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      final wireBytes = Uint8List.fromList(utf8.encode(jsonArray));
      final decrypted = AesGcmChunkedStreamDecoder.decrypt(wireBytes, cekHex);
      expect(utf8.decode(decrypted), 'chunk ONE chunk TWO');
    });

    test('throws on wrong key (authentication failure)', () {
      final key = BinaryEncryptionService.generateKey();
      final nonce = BinaryEncryptionService.generateNonce();
      final plaintext = Uint8List.fromList(utf8.encode('secret'));

      final (:ciphertext, :tag) = BinaryEncryptionService.encrypt(
        key: key, nonce: nonce, plaintext: plaintext,
      );
      final wireBytes = Uint8List(nonce.length + ciphertext.length + tag.length)
        ..setAll(0, nonce)
        ..setAll(nonce.length, ciphertext)
        ..setAll(nonce.length + ciphertext.length, tag);

      final wrongCekHex = '0' * 64;
      expect(
        () => AesGcmChunkedStreamDecoder.decrypt(wireBytes, wrongCekHex),
        throwsA(anything),
      );
    });

    test('throws on invalid cekHex length', () {
      expect(
        () => AesGcmChunkedStreamDecoder.decrypt(Uint8List(28), 'deadbeef'),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
