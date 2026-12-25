// Checks that stored E2EE data of older package versions can still be read.
// Never regenerate the fixtures with a newer version.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:libsignal_protocol_dart/libsignal_protocol_dart.dart';
import 'package:pointycastle/export.dart';

void main() {
  final f = jsonDecode(File('test/unit_test/src/e2ee/fixtures/e2ee_libsignal_0_7_2.json')
      .readAsStringSync()) as Map<String, dynamic>;
  Uint8List b(String k) => base64Decode(f[k] as String);
  String text(Uint8List x) => utf8.decode(x);

  const aliceAddr = SignalProtocolAddress('alice', 1);
  const bobAddr = SignalProtocolAddress('bob', 1);
  const carolAddr = SignalProtocolAddress('carol', 1);

  Future<InMemorySignalProtocolStore> aliceStore() async {
    final s = InMemorySignalProtocolStore(IdentityKeyPair.fromSerialized(b('aliceIdentity')), f['aliceReg'] as int);
    await s.storeSession(bobAddr, SessionRecord.fromSerialized(b('aliceSessionWithBob')));
    return s;
  }

  Future<InMemorySignalProtocolStore> bobStore() async {
    final s = InMemorySignalProtocolStore(IdentityKeyPair.fromSerialized(b('bobIdentity')), f['bobReg'] as int);
    await s.storeSession(aliceAddr, SessionRecord.fromSerialized(b('bobSessionWithAlice')));
    await s.storePreKey(2, PreKeyRecord.fromBuffer(b('bobPreKey2')));
    await s.storeSignedPreKey(7, SignedPreKeyRecord.fromSerialized(b('bobSignedPreKey')));
    return s;
  }

  group('stored records re-serialize byte-identically', () {
    test('identity key pairs', () {
      expect(IdentityKeyPair.fromSerialized(b('aliceIdentity')).serialize(), b('aliceIdentity'));
      expect(IdentityKeyPair.fromSerialized(b('bobIdentity')).serialize(), b('bobIdentity'));
    });
    test('pre keys', () {
      expect(PreKeyRecord.fromBuffer(b('bobPreKey2')).serialize(), b('bobPreKey2'));
      expect(SignedPreKeyRecord.fromSerialized(b('bobSignedPreKey')).serialize(), b('bobSignedPreKey'));
    });
    test('sessions', () {
      expect(SessionRecord.fromSerialized(b('aliceSessionWithBob')).serialize(), b('aliceSessionWithBob'));
      expect(SessionRecord.fromSerialized(b('bobSessionWithAlice')).serialize(), b('bobSessionWithAlice'));
    });
  });

  test('stored sessions decrypt messages written by the old version', () async {
    final alice = await aliceStore();
    final bob = await bobStore();
    final fromBob = await SessionCipher.fromStore(alice, bobAddr)
        .decryptFromSignal(SignalMessage.fromSerialized(b('replyFromBob')));
    expect(text(fromBob), 'antwort an alice');
    final fromAlice = await SessionCipher.fromStore(bob, aliceAddr)
        .decrypt(PreKeySignalMessage(b('nextFromAlice')));
    expect(text(fromAlice), 'zweite nachricht');
  });

  test('stored pre keys accept an undelivered pre-key message', () async {
    final bob = await bobStore();
    final plain = await SessionCipher.fromStore(bob, carolAddr)
        .decrypt(PreKeySignalMessage(b('carolPreKeyMessage')));
    expect(text(plain), 'hallo von carol');
  });

  test('restored sessions keep working in both directions', () async {
    final alice = await aliceStore();
    final bob = await bobStore();
    final aCipher = SessionCipher.fromStore(alice, bobAddr);
    final bCipher = SessionCipher.fromStore(bob, aliceAddr);
    await aCipher.decryptFromSignal(SignalMessage.fromSerialized(b('replyFromBob')));
    await bCipher.decrypt(PreKeySignalMessage(b('nextFromAlice')));

    final out = await aCipher.encrypt(Uint8List.fromList(utf8.encode('neu von alice')));
    expect(text(await bCipher.decryptFromSignal(SignalMessage.fromSerialized(out.serialize()))), 'neu von alice');
    final back = await bCipher.encrypt(Uint8List.fromList(utf8.encode('neu von bob')));
    expect(text(await aCipher.decryptFromSignal(SignalMessage.fromSerialized(back.serialize()))), 'neu von bob');
  });

  group('pointycastle AES-256-GCM', () {
    GCMBlockCipher gcm(bool encrypt) => GCMBlockCipher(AESEngine())
      ..init(encrypt, AEADParameters(KeyParameter(b('gcmKey')), 128, b('gcmNonce'), b('gcmAad')));

    test('produces the same ciphertext', () {
      expect(gcm(true).process(Uint8List.fromList(utf8.encode('geheimer inhalt'))), b('gcmCiphertext'));
    });
    test('decrypts the old ciphertext', () {
      expect(text(gcm(false).process(b('gcmCiphertext'))), 'geheimer inhalt');
    });
  });
}
