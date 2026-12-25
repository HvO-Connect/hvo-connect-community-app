import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app/src/db/database_service.dart';
import 'package:app/src/db/encrypted_collection_box.dart';
import 'package:app/src/db/web_database_opener.dart';
import 'package:app/src/db/web_storage_cipher.dart';
import 'package:app/src/db/web_storage_key.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

const _boxNames = {'protocols', 'unsafed_protocols', 'local_protocol_templates'};

final _key1 = List<int>.generate(32, (i) => i);
final _key2 = List<int>.generate(32, (i) => 255 - i);

class _MemoryMarker implements WebDatabaseMarker {
  String? name;
  final writes = <String>[];

  @override
  Future<String?> read() async => name;

  @override
  Future<void> write(String value) async {
    writes.add(value);
    name = value;
  }

  @override
  Future<void> clear() async => name = null;
}

// Behaves like the database of a browser.
// It only has the stores it was created with.
class _BrowserLikeCollection implements BoxCollection {
  final BoxCollection _inner;
  final Set<String> _stores;
  final void Function() _onDelete;
  _BrowserLikeCollection(this._inner, this._stores, this._onDelete);

  @override
  String get name => _inner.name;

  @override
  Set<String> get boxNames => _inner.boxNames;

  @override
  Future<CollectionBox<V>> openBox<V>(
    String name, {
    bool preload = false,
    Object? boxCreator,
    V Function(Map<String, dynamic>)? fromJson,
  }) {
    if (!_stores.contains(name)) throw StateError('NotFoundError: no object store $name');
    return _inner.openBox<V>(name, preload: preload, fromJson: fromJson);
  }

  @override
  Future<void> transaction(Future<void> Function() action, {List<String>? boxNames, bool readOnly = false}) =>
      _inner.transaction(action, boxNames: boxNames, readOnly: readOnly);

  @override
  void close() => _inner.close();

  @override
  Future<void> deleteFromDisk() async {
    for (final box in _stores.intersection(boxNames)) {
      await (await openPlainMapBox(_inner, box)).clear();
    }
    _onDelete();
  }
}

class _MemoryLegacyKey implements LegacyWebKey {
  bool present;
  _MemoryLegacyKey(this.present);

  @override
  Future<bool> exists() async => present;

  @override
  Future<void> delete() async => present = false;
}

void main() {
  group('WebStorageCipher', () {
    final cipher = WebStorageCipher(_key1);

    test('round trip; the stored form contains no plain text', () async {
      final stored = await cipher.encrypt({'patient': 'Erika Mustermann'}, context: 'protocols/p1');

      expect(jsonEncode(stored), isNot(contains('Mustermann')));
      expect(await cipher.decrypt(stored, context: 'protocols/p1'), {'patient': 'Erika Mustermann'});
    });

    test('a fresh nonce per write', () async {
      final a = await cipher.encrypt({'x': 1}, context: 'b/k');
      final b = await cipher.encrypt({'x': 1}, context: 'b/k');
      expect(a['n'], isNot(b['n']));
      expect(a['c'], isNot(b['c']));
    });

    test('wrong key, moved entry, tampering and plain values are rejected', () async {
      final stored = await cipher.encrypt({'x': 1}, context: 'protocols/p1');
      final tampered = Map<String, dynamic>.from(stored);
      final bytes = base64Decode(tampered['c'] as String)..[0] ^= 1;
      tampered['c'] = base64Encode(bytes);
      final rejected = throwsA(isA<WebStorageDecryptException>());

      await expectLater(WebStorageCipher(_key2).decrypt(stored, context: 'protocols/p1'), rejected);
      await expectLater(cipher.decrypt(stored, context: 'protocols/p2'), rejected);
      await expectLater(cipher.decrypt(tampered, context: 'protocols/p1'), rejected);
      await expectLater(cipher.decrypt({'x': 1}, context: 'protocols/p1'), rejected);
    });

    test('only 32-byte keys', () {
      expect(() => WebStorageCipher(List.filled(16, 0)), throwsArgumentError);
    });
  });

  group('parseWebStorageKey', () {
    test('valid answer', () {
      final key = parseWebStorageKey(jsonEncode({'keyId': '1', 'key': base64Encode(_key1)}));
      expect(key.keyId, '1');
      expect(key.bytes, _key1);
    });

    test('wrong length or garbage is a server error', () {
      for (final body in [
        jsonEncode({'keyId': '1', 'key': base64Encode(List.filled(16, 0))}),
        jsonEncode({'keyId': '1', 'key': 'not base64!'}),
        jsonEncode({'key': base64Encode(_key1)}),
        'nonsense',
      ]) {
        expect(
          () => parseWebStorageKey(body),
          throwsA(isA<WebStorageKeyException>().having((e) => e.failure, 'failure', WebStorageKeyFailure.server)),
        );
      }
    });
  });

  late Directory dir;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('web_db_test');
    Hive.init(dir.path);
  });

  tearDown(() => Hive.deleteFromDisk());

  tearDownAll(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  group('WebDatabaseOpener', () {
    late _MemoryMarker marker;
    late _MemoryLegacyKey legacyKey;
    late List<WebStorageNotice> notices;
    late Future<WebStorageKey> Function() fetchKey;
    late String user;
    late Set<String> unopenable;
    late Map<String, Set<String>> stores;

    Future<BoxCollection> openCollection(String name, Set<String> boxNames) async {
      if (unopenable.contains(name)) throw StateError('cannot open $name');
      final created = stores.putIfAbsent(name, () => {...boxNames});
      return _BrowserLikeCollection(await BoxCollection.open(name, boxNames), created, () => stores.remove(name));
    }

    WebDatabaseOpener opener() => WebDatabaseOpener(
          fetchKey: () => fetchKey(),
          userIdentity: () async => 'https://api.example|$user',
          openCollection: openCollection,
          marker: marker,
          legacyKey: legacyKey,
          onNotice: notices.add,
        );

    Future<Map?> rawValue(String dbName, String box, String key) async {
      final collection = await openCollection(dbName, {..._boxNames, WebDatabaseOpener.metaBox});
      return (await openPlainMapBox(collection, box)).get(key);
    }

    Future<CollectionBox<Map>> encryptedBox(WebDatabase db, String box) async =>
        EncryptedCollectionBox(await openPlainMapBox(db.collection, box), db.cipher);

    setUp(() async {
      marker = _MemoryMarker();
      legacyKey = _MemoryLegacyKey(false);
      notices = [];
      user = 'user-1';
      unopenable = {};
      stores = {};
      fetchKey = () async => WebStorageKey('1', _key1);
    });

    test('key only in memory: stored values encrypted, nothing key-related persisted', () async {
      final db = await opener().open(_boxNames);
      await (await encryptedBox(db, 'unsafed_protocols')).put('p1', {'patient': 'Erika Mustermann'});

      final raw = await rawValue(db.name, 'unsafed_protocols', 'p1');
      expect(raw!.keys, unorderedEquals(['v', 'n', 'c']));
      expect(jsonEncode(raw), isNot(contains('Mustermann')));

      expect(marker.writes, [db.name]);
      expect(marker.writes.join(), isNot(contains(base64Encode(_key1))));
      expect(legacyKey.present, isFalse);
      expect(notices, isEmpty);
    });

    test('writes keep their call order, reads see earlier writes', () async {
      final db = await opener().open(_boxNames);
      final box = await encryptedBox(db, 'protocols');

      unawaited(box.put('p1', {'v': 'first'}));
      unawaited(box.put('p1', {'v': 'second'}));
      unawaited(box.put('p2', {'v': 'gone'}));
      unawaited(box.delete('p2'));
      unawaited(box.put('p3', {'v': 'kept'}));

      expect(await box.get('p1'), {'v': 'second'});
      expect(await box.get('p2'), isNull);
      expect(await box.getAllKeys(), unorderedEquals(['p1', 'p3']));
      expect(await (await encryptedBox(db, 'protocols')).getAllValues(), {
        'p1': {'v': 'second'},
        'p3': {'v': 'kept'},
      });
    });

    test('same user and keyId reopen the same database', () async {
      final first = await opener().open(_boxNames);
      await (await encryptedBox(first, 'protocols')).put('p1', {'a': 1});

      final second = await opener().open(_boxNames);
      expect(second.name, first.name);
      expect(await (await encryptedBox(second, 'protocols')).get('p1'), {'a': 1});
    });

    test('keyId change: new database, old one deleted after a warning', () async {
      final first = await opener().open(_boxNames);
      await (await encryptedBox(first, 'unsafed_protocols')).put('p1', {'a': 1});

      fetchKey = () async => WebStorageKey('2', _key2);
      final second = await opener().open(_boxNames);

      expect(second.name, isNot(first.name));
      expect(await (await encryptedBox(second, 'unsafed_protocols')).getAllKeys(), isEmpty);
      expect(await rawValue(first.name, 'unsafed_protocols', 'p1'), isNull);
      expect(notices.single.kind, WebStorageNoticeKind.unsyncedDataDiscarded);
      expect(notices.single.unsyncedCount, 1);
    });

    test('user change: new database', () async {
      final first = await opener().open(_boxNames);
      await (await encryptedBox(first, 'protocols')).put('p1', {'a': 1});

      user = 'user-2';
      final second = await opener().open(_boxNames);

      expect(second.name, isNot(first.name));
      expect(await rawValue(first.name, 'protocols', 'p1'), isNull);
      expect(notices, isEmpty);
    });

    test('same keyId but another key (server reset): database rebuilt', () async {
      final first = await opener().open(_boxNames);
      await (await encryptedBox(first, 'local_protocol_templates')).put('t1', {'a': 1});

      fetchKey = () async => WebStorageKey('1', _key2);
      final second = await opener().open(_boxNames);

      expect(second.name, first.name);
      expect(await (await encryptedBox(second, 'local_protocol_templates')).getAllKeys(), isEmpty);
      expect(notices.single.unsyncedCount, 1);
    });

    for (final failure in [
      WebStorageKeyFailure.server,
      WebStorageKeyFailure.unreachable,
      WebStorageKeyFailure.unauthorized,
      WebStorageKeyFailure.badRequest,
      WebStorageKeyFailure.notLoggedIn,
    ]) {
      test('${failure.name}: no database, local one untouched', () async {
        final first = await opener().open(_boxNames);
        await (await encryptedBox(first, 'unsafed_protocols')).put('p1', {'a': 1});

        fetchKey = () async => throw WebStorageKeyException(failure);
        await expectLater(opener().open(_boxNames), throwsA(isA<WebStorageKeyException>()));

        expect(marker.name, first.name);
        fetchKey = () async => WebStorageKey('1', _key1);
        final again = await opener().open(_boxNames);
        expect(await (await encryptedBox(again, 'unsafed_protocols')).get('p1'), {'a': 1});
        expect(notices, isEmpty);
      });
    }

    test('user identity not available (E2EE re-registering): local database untouched', () async {
      final first = await opener().open(_boxNames);
      await (await encryptedBox(first, 'unsafed_protocols')).put('p1', {'a': 1});

      final failing = WebDatabaseOpener(
        fetchKey: () => fetchKey(),
        userIdentity: () async => throw const WebStorageKeyException(WebStorageKeyFailure.notLoggedIn),
        openCollection: openCollection,
        marker: marker,
        legacyKey: legacyKey,
        onNotice: notices.add,
      );
      await expectLater(failing.open(_boxNames), throwsA(isA<WebStorageKeyException>()));

      expect(marker.name, first.name);
      final again = await opener().open(_boxNames);
      expect(await (await encryptedBox(again, 'unsafed_protocols')).get('p1'), {'a': 1});
      expect(notices, isEmpty);
    });

    test('migration: old clear-text database moved into the encrypted one', () async {
      final legacy = await openCollection(WebDatabaseOpener.legacyName, _boxNames);
      await (await openPlainMapBox(legacy, 'unsafed_protocols')).put('p1', {'patient': 'Erika'});
      await (await openPlainMapBox(legacy, 'local_protocol_templates')).put('t1', {'name': 'RTW'});
      legacyKey.present = true;

      final db = await opener().open(_boxNames);

      expect(await (await encryptedBox(db, 'unsafed_protocols')).get('p1'), {'patient': 'Erika'});
      expect(await (await encryptedBox(db, 'local_protocol_templates')).get('t1'), {'name': 'RTW'});
      expect(jsonEncode(await rawValue(db.name, 'unsafed_protocols', 'p1')), isNot(contains('Erika')));
      expect(legacyKey.present, isFalse);
      final legacyAgain = await openCollection(WebDatabaseOpener.legacyName, _boxNames);
      expect(await (await openPlainMapBox(legacyAgain, 'unsafed_protocols')).getAllKeys(), isEmpty);
    });

    test('migration: a box newer than the old database (error_reports) does not discard it', () async {
      final legacy = await openCollection(WebDatabaseOpener.legacyName, _boxNames);
      await (await openPlainMapBox(legacy, 'unsafed_protocols')).put('p1', {'patient': 'Erika'});
      legacyKey.present = true;

      final db = await opener().open({..._boxNames, 'error_reports'});

      expect(await (await encryptedBox(db, 'unsafed_protocols')).get('p1'), {'patient': 'Erika'});
      expect(notices, isEmpty);
      expect(legacyKey.present, isFalse);
      await (await encryptedBox(db, 'error_reports')).put('e1', {'kind': 'timeout'});
      expect(await (await encryptedBox(db, 'error_reports')).get('e1'), {'kind': 'timeout'});
    });

    test('migration: an unreadable old database is discarded, the new one opens', () async {
      legacyKey.present = true;
      unopenable.add(WebDatabaseOpener.legacyName);

      final db = await opener().open(_boxNames);

      expect(legacyKey.present, isFalse);
      expect(await (await encryptedBox(db, 'protocols')).getAllKeys(), isEmpty);
    });
  });

  group('mobile path unchanged', () {
    test('openSmartMapBox returns the plain Hive box (encryption by HiveAesCipher)', () async {
      final collection = await BoxCollection.open(
        'mobile_data',
        _boxNames,
        key: HiveAesCipher(_key1),
      );
      final box = await collection.openSmartMapBox('protocols');
      await box.put('p1', {'a': 1});

      expect(box, isNot(isA<EncryptedCollectionBox>()));
      expect(await box.get('p1'), {'a': 1});
    });
  });
}
