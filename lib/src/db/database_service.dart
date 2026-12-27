import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:app/src/secure_store.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../components/app_logger.dart';
import 'encrypted_collection_box.dart';
import 'web_database_opener.dart';
import 'web_storage_cipher.dart';
import 'web_storage_key.dart';

// Web: cipher of an opened collection.
final _webCiphers = Expando<WebStorageCipher>('webStorageCipher');

extension BoxCollectionX on BoxCollection {
  Future<CollectionBox<Map>> openSmartMapBox(String name) async {
    if (kIsWeb) {
      final cipher = _webCiphers[this];
      if (cipher == null) {
        throw StateError('Web collection opened without the storage key');
      }
      return EncryptedCollectionBox(await openPlainMapBox(this, name), cipher);
    } else {
      return openBox<Map>(name);
    }
  }
}


class DatabaseService {
  DatabaseService._internal();
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;

  static const _boxNames = {'protocol_templates', 'fillable_protocol_templates', 'protocols', 'user_in_own_groups', 'regexes', 'unsafed_protocols', 'vehicles_in_own_groups', 'vascular_access_catalog', 'blood_gas_catalog', 'address_book', 'local_protocol_templates', 'error_reports'};

  // Web: wait time before a failed key request is repeated.
  static const _webKeyRetryDelay = Duration(seconds: 6);

  // Web: shows notices to the user.
  static void Function(WebStorageNotice notice)? onWebStorageNotice;

  BoxCollection? _collection;
  bool _isInitialized = false;
  bool _isInitializing = false;

  WebStorageKeyException? _webKeyFailure;
  DateTime? _webKeyFailureAt;

  // Whether the database is already open.
  bool get isInitialized => _isInitialized;

  Future<BoxCollection> get collection async {
    if (!_isInitialized) {
      await initializeBoxCollection();
    }
    return _collection!;
  }

  // Files without their key cannot be read and are deleted first.
  Future<void> initializeBoxCollection() async {
    if (_isInitialized) {
      return;
    }

    if (_isInitializing) {
      while (_isInitializing) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
      if (_isInitialized) return;
      throw Exception("Database initialization failed.");
    }

    _isInitializing = true;

    try {
      if (kIsWeb) {
        await _openWebCollection();
      } else {
        String? encodedKey = await SecureStore.read(key: 'hive_secure_key');

        final appDir = await getApplicationDocumentsDirectory();
        final path = '${appDir.path}/hvo_data';

        late List<int> key;
        if (encodedKey == null) {
          await deleteCollectionFiles(path);
          key = Hive.generateSecureKey();
          await SecureStore.write(key: 'hive_secure_key', value: base64Encode(key));
        } else {
          key = base64Decode(encodedKey);
        }

        _collection = await BoxCollection.open(
          'hvo_data',
          _boxNames,
          path: path,
          key: HiveAesCipher(key),
        );
      }
      AppLogger.d("Initialized!");
      _isInitialized = true;
    } catch (e) {
      AppLogger.e("Error while initialising db: $e");
      _isInitialized = false;
      rethrow;
    } finally {
      _isInitializing = false;
    }
  }

  // Web: opens the database with the key from the backend.
  // The key is only kept in memory.
  Future<void> _openWebCollection() async {
    final failure = _webKeyFailure;
    final failedAt = _webKeyFailureAt;
    if (failure != null && failedAt != null && DateTime.now().difference(failedAt) < _webKeyRetryDelay) {
      throw failure;
    }
    try {
      final db = await _webOpener().open(_boxNames);
      _webCiphers[db.collection] = db.cipher;
      _collection = db.collection;
      _webKeyFailure = null;
      _webKeyFailureAt = null;
    } on WebStorageKeyException catch (e) {
      if (e.failure == WebStorageKeyFailure.notLoggedIn) rethrow;
      _webKeyFailure = e;
      _webKeyFailureAt = DateTime.now();
      _notifyWeb(WebStorageNotice(switch (e.failure) {
        WebStorageKeyFailure.unreachable => WebStorageNoticeKind.unreachable,
        WebStorageKeyFailure.unauthorized => WebStorageNoticeKind.unauthorized,
        _ => WebStorageNoticeKind.serverError,
      }));
      rethrow;
    }
  }

  static void _notifyWeb(WebStorageNotice notice) => onWebStorageNotice?.call(notice);

  static WebDatabaseOpener _webOpener() {
    return WebDatabaseOpener(
      fetchKey: fetchWebStorageKey,
      userIdentity: () async {
        final user = await SecureStore.read(key: 'e2ee_server_user_id');
        if (user == null || user.isEmpty) {
          throw const WebStorageKeyException(WebStorageKeyFailure.notLoggedIn);
        }
        return '${await SecureStore.read(key: 'apiUrl') ?? ''}|$user';
      },
      openCollection: (name, boxNames) => BoxCollection.open(name, boxNames),
      marker: _PrefsWebDatabaseMarker(),
      legacyKey: _SecureStoreLegacyWebKey(),
      onNotice: _notifyWeb,
    );
  }

  // The state is reset first, so a failed delete does not block the next login.
  Future<void> clearDatabase() async {
    if (kIsWeb) {
      await _clearWebDatabase();
      return;
    }
    if (!_isInitialized || _collection == null) return;

    _collection = null;
    _isInitialized = false;
    try {
      await deleteCollectionFiles('${(await getApplicationDocumentsDirectory()).path}/hvo_data');
    } catch (e) {
      AppLogger.e("Error while clearing database: $e");
    }
  }

  // Mobile: deletes the files of the database in the given path.
  @visibleForTesting
  static Future<void> deleteCollectionFiles(String path) {
    final collectionPath = '${path}hvo_data';
    return Future.wait([
      for (final box in _boxNames) Hive.deleteBoxFromDisk('hvo_data_$box', path: collectionPath),
      Hive.deleteBoxFromDisk('hvo_data_bad_keys', path: path),
    ]);
  }

  // Web: removes the key from memory and deletes the database.
  Future<void> _clearWebDatabase() async {
    final collection = _collection;
    _collection = null;
    _isInitialized = false;
    _webKeyFailure = null;
    _webKeyFailureAt = null;

    final opener = _webOpener();
    try {
      if (collection != null) {
        _webCiphers[collection] = null;
        await collection.deleteFromDisk();
      } else {
        final name = await opener.marker.read();
        if (name != null) {
          await (await opener.openCollection(name, {..._boxNames, WebDatabaseOpener.metaBox})).deleteFromDisk();
        }
      }
      await opener.marker.clear();
      if (await opener.legacyKey.exists()) {
        await (await opener.openCollection(WebDatabaseOpener.legacyName, _boxNames)).deleteFromDisk();
      }
    } catch (e) {
      AppLogger.e("Error while clearing database: $e");
    }
  }

}

class _PrefsWebDatabaseMarker implements WebDatabaseMarker {
  static const _key = 'web_db_name';

  @override
  Future<String?> read() async => (await SharedPreferences.getInstance()).getString(_key);

  @override
  Future<void> write(String name) async => (await SharedPreferences.getInstance()).setString(_key, name);

  @override
  Future<void> clear() async => (await SharedPreferences.getInstance()).remove(_key);
}

class _SecureStoreLegacyWebKey implements LegacyWebKey {
  static const _key = 'hive_secure_key';

  @override
  Future<bool> exists() async => await SecureStore.read(key: _key) != null;

  @override
  Future<void> delete() => SecureStore.delete(key: _key);
}
