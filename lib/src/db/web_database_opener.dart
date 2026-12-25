import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:hive_ce/hive.dart';

import '../../components/app_logger.dart';
import 'encrypted_collection_box.dart';
import 'web_storage_cipher.dart';
import 'web_storage_key.dart';

enum WebStorageNoticeKind { unreachable, serverError, unauthorized, unsyncedDataDiscarded }

class WebStorageNotice {
  final WebStorageNoticeKind kind;
  final int unsyncedCount;

  const WebStorageNotice(this.kind, {this.unsyncedCount = 0});
}

// Stores the name of the current web database.
abstract class WebDatabaseMarker {
  Future<String?> read();
  Future<void> write(String name);
  Future<void> clear();
}

// Key of older app versions.
abstract class LegacyWebKey {
  Future<bool> exists();
  Future<void> delete();
}

typedef CollectionOpener = Future<BoxCollection> Function(String name, Set<String> boxNames);

class WebDatabase {
  final String name;
  final BoxCollection collection;
  final WebStorageCipher cipher;

  WebDatabase(this.name, this.collection, this.cipher);
}

// Opens the encrypted web database.
// Local data is only discarded after the backend delivered a valid key.
class WebDatabaseOpener {
  // Database name of older app versions.
  static const legacyName = 'hvo_data';
  static const metaBox = '_meta';
  static const _canaryKey = 'canary';

  // Boxes with entries that may not be on the server yet.
  static const unsyncedBoxes = {'unsafed_protocols', 'local_protocol_templates'};

  // Boxes that do not exist in older databases.
  static const notInLegacy = {'error_reports'};

  final Future<WebStorageKey> Function() fetchKey;

  // Identifies the user. Only the hash is used.
  final Future<String> Function() userIdentity;
  final CollectionOpener openCollection;
  final WebDatabaseMarker marker;
  final LegacyWebKey legacyKey;
  final void Function(WebStorageNotice notice)? onNotice;

  WebDatabaseOpener({
    required this.fetchKey,
    required this.userIdentity,
    required this.openCollection,
    required this.marker,
    required this.legacyKey,
    this.onNotice,
  });

  static String databaseName(String userIdentity, String keyId) {
    final userTag = _hash(userIdentity);
    final keyTag = RegExp(r'^[A-Za-z0-9_-]{1,32}$').hasMatch(keyId) ? keyId : _hash(keyId);
    return '${legacyName}_${userTag}_k$keyTag';
  }

  static String _hash(String value) => sha256.convert(utf8.encode(value)).toString().substring(0, 16);

  Future<WebDatabase> open(Set<String> boxNames) async {
    final key = await fetchKey();
    final cipher = WebStorageCipher(key.bytes);
    final name = databaseName(await userIdentity(), key.keyId);
    final allBoxes = {...boxNames, metaBox};

    final previous = await marker.read();
    if (previous != null && previous != name) {
      AppLogger.w('[WebDB] key or user changed, discarding previous database');
      await discard(previous, allBoxes);
    }

    var collection = await openCollection(name, allBoxes);
    if (!await _fitsKey(collection, cipher)) {
      AppLogger.w('[WebDB] database does not open with the current key, discarding it');
      await _discardOpen(collection);
      collection = await openCollection(name, allBoxes);
    }
    await _writeCanaryIfMissing(collection, cipher);
    await marker.write(name);

    if (await legacyKey.exists()) {
      await _migrateLegacy(collection, cipher, boxNames);
    }
    return WebDatabase(name, collection, cipher);
  }

  // Deletes the database and warns if unsynced entries are lost.
  Future<void> discard(String name, Set<String> boxNames) async {
    await _discardOpen(await openCollection(name, boxNames));
  }

  Future<void> _discardOpen(BoxCollection collection) async {
    final unsynced = await _countUnsynced(collection);
    if (unsynced > 0) {
      onNotice?.call(WebStorageNotice(WebStorageNoticeKind.unsyncedDataDiscarded, unsyncedCount: unsynced));
    }
    await collection.deleteFromDisk();
  }

  // Number of entries that are not on the server yet.
  Future<int> _countUnsynced(BoxCollection collection) async {
    var count = 0;
    for (final box in unsyncedBoxes.intersection(collection.boxNames)) {
      try {
        count += (await (await openPlainMapBox(collection, box)).getAllKeys()).length;
      } catch (e) {
        AppLogger.e('[WebDB] could not count entries of $box: ${e.runtimeType}');
      }
    }
    return count;
  }

  Future<bool> _fitsKey(BoxCollection collection, WebStorageCipher cipher) async {
    final meta = await openPlainMapBox(collection, metaBox);
    final canary = await meta.get(_canaryKey);
    if (canary == null) return true;
    try {
      await EncryptedCollectionBox(meta, cipher).get(_canaryKey);
      return true;
    } on WebStorageDecryptException {
      return false;
    }
  }

  Future<void> _writeCanaryIfMissing(BoxCollection collection, WebStorageCipher cipher) async {
    final meta = await openPlainMapBox(collection, metaBox);
    if (await meta.get(_canaryKey) == null) {
      await EncryptedCollectionBox(meta, cipher).put(_canaryKey, {'ok': true});
    }
  }

  // Copies the data of older app versions into the encrypted database.
  Future<void> _migrateLegacy(BoxCollection target, WebStorageCipher cipher, Set<String> boxNames) async {
    BoxCollection? legacy;
    final Map<String, Map<String, Map>> content;
    final legacyBoxes = boxNames.difference(notInLegacy);
    try {
      legacy = await openCollection(legacyName, legacyBoxes);
      content = {
        for (final box in legacyBoxes) box: await (await openPlainMapBox(legacy, box)).getAllValues(),
      };
    } catch (e) {
      AppLogger.e('[WebDB] old database not readable, discarding it: ${e.runtimeType}');
      try {
        if (legacy != null) await _discardOpen(legacy);
      } catch (_) {}
      await legacyKey.delete();
      return;
    }

    for (final MapEntry(key: box, value: values) in content.entries) {
      final encrypted = EncryptedCollectionBox(await openPlainMapBox(target, box), cipher);
      for (final entry in values.entries) {
        await encrypted.put(entry.key, Map<String, dynamic>.from(entry.value));
      }
    }
    AppLogger.i('[WebDB] migrated ${content.values.fold<int>(0, (n, v) => n + v.length)} entries from the old database');
    await legacy.deleteFromDisk();
    await legacyKey.delete();
  }
}
