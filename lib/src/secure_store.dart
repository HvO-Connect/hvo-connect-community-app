import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  SecureStore._();

  static final storage = FlutterSecureStorage(); //for testing -> remove final
  static bool _isInitialized = false;
  static bool _isInitializing = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    if (_isInitializing) {
      while (_isInitializing) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
      if (_isInitialized) return;
      throw Exception("SecureStore initialization failed.");
    }
    _isInitializing = true;
    try {
      const testKey = 'storage___initialization';
      const testValue = 'initialized';

      final existingValue = await storage.read(key: testKey);

      if (existingValue == null) {
        await storage.write(key: testKey, value: testValue);
        print("Test key written successfully.");
      } else {
        print("Test key already exists in SecureStore.");
      }

      final testRead = await storage.read(key: testKey);
      if (testRead != testValue && existingValue == null) {
        throw Exception('Storage initialization verification failed');
      }

      await storage.delete(key: testKey);
      _isInitialized = true;
      print("SecureStore initialized successfully.");
    } on PlatformException catch (e) {
      if (e.code == '-25299') {
        print("Key already exists, skipping initialization: $e");
        _isInitialized = true;
      } else {
        rethrow;
      }
    } catch (e) {
      throw Exception('SecureStore initialization failed: $e');
    } finally {
      _isInitializing = false;
    }
  }

  static Future<String?> read({required String key}) async {
    await _ensureInitialized();
    return storage.read(key: key);
  }

  static Future<void> write({required String key, required String value}) async {
    await _ensureInitialized();
    return storage.write(key: key, value: value);
  }

  static Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }
}