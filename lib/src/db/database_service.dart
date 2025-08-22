import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:app/src/secure_store.dart';
import 'package:path_provider/path_provider.dart';

extension BoxCollectionX on BoxCollection {
  Future<CollectionBox<Map>> openSmartMapBox(String name) {
    if (kIsWeb) {
      return openBox<Map>(
        name,
        fromJson: (m) => Map<String, dynamic>.from(m),
      );
    } else {
      return openBox<Map>(name);
    }
  }
}


class DatabaseService {
  DatabaseService._internal();
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;

  BoxCollection? _collection;
  bool _isInitialized = false;
  bool _isInitializing = false;

  Future<BoxCollection> get collection async {
    if (!_isInitialized) {
      await initializeBoxCollection();
    }
    return _collection!;
  }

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
      String? encodedKey = await SecureStore.read(key: 'hive_secure_key');

      late List<int> key;
      if (encodedKey == null) {
        key = Hive.generateSecureKey();
        await SecureStore.write(key: 'hive_secure_key', value: base64Encode(key));
      } else {
        key = base64Decode(encodedKey);
      }

      String? path;
      if (kIsWeb) {
        path = null;
      } else {
        final appDir = await getApplicationDocumentsDirectory();
        path = '${appDir.path}/hvo_data';
      }

      _collection = await BoxCollection.open(
        'hvo_data',
        {'protocol_templates', 'fillable_protocol_templates', 'protocols', 'user_in_own_groups', 'regexes', 'unsafed_protocols'},
        path: path,
        key: HiveAesCipher(key),
      );
      _isInitialized = true;
    } catch (e) {
      debugPrint("Error while initialising db: $e");
      _isInitialized = false;
      rethrow;
    } finally {
      _isInitializing = false;
    }
  }

  Future<void> clearDatabase() async {
    if (!_isInitialized || _collection == null) return;

    try {
      _collection!.close();
      await _collection!.deleteFromDisk();
      _collection = null;
      _isInitialized = false;
    } catch (e) {
      debugPrint("Error while clearing database: $e");
    }
  }

}
