import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../components/app_logger.dart';

class SecureStore {
  SecureStore._();

  // iOS: keeps the entries out of backups for other devices.
  static const _iosOptions = IOSOptions(accessibility: KeychainAccessibility.unlocked_this_device);
  // iOS: options used by older app versions.
  static const _legacyIosOptions = IOSOptions();
  static const _migrationPrefix = '__accessibility_migration__.';
  // Set once the migration is complete.
  static const _migrationDoneKey = '__accessibility_migration_done__';

  static final storage = FlutterSecureStorage(iOptions: _iosOptions);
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
      await _migrateIosAccessibility();

      const testKey = 'storage___initialization';
      const testValue = 'initialized';

      final existingValue = await storage.read(key: testKey);

      if (existingValue == null) {
        await storage.write(key: testKey, value: testValue);
        AppLogger.d("Test key written successfully.");
      } else {
        AppLogger.d("Test key already exists in SecureStore.");
      }

      final testRead = await storage.read(key: testKey);
      if (testRead != testValue && existingValue == null) {
        throw Exception('Storage initialization verification failed');
      }

      await storage.delete(key: testKey);
      _isInitialized = true;
      AppLogger.d("SecureStore initialized successfully.");
    } on PlatformException catch (e) {
      if (e.code == '-25299') {
        AppLogger.d("Key already exists, skipping initialization: $e");
        _isInitialized = true;
      } else if (_isAlgorithmChangedError(e)) {
        AppLogger.d("[SecureStore] Algorithm changed detected during init – wiping all keys for fresh start.");
        await _wipeAllIgnoreErrors();
        _isInitialized = true;
      } else {
        AppLogger.e("Unexpected error during initialization: $e");
        rethrow;
      }
    } catch (e, stackTrace) {
      AppLogger.e("Error during SecureStore initialization: $e\n$stackTrace");
      throw Exception('SecureStore initialization failed: $e');
    } finally {
      _isInitializing = false;
    }
  }

  static Future<String?> read({required String key}) async {
    await _ensureInitialized();
    try {
      return await storage.read(key: key) ?? await _readLegacyIos(key);
    } on PlatformException catch (e) {
      if (_isAlgorithmChangedError(e)) {
        AppLogger.d("[SecureStore] Algorithm changed detected on read($key) – wiping all keys.");
        await _wipeAllIgnoreErrors();
        return null;
      }
      rethrow;
    }
  }

  static Future<Map<String, String>?> readAll() async {
    await _ensureInitialized();
    try {
      return await storage.readAll();
    } on PlatformException catch (e) {
      if (_isAlgorithmChangedError(e)) {
        AppLogger.d("[SecureStore] Algorithm changed detected on readAll() – wiping all keys.");
        await _wipeAllIgnoreErrors();
        return null;
      }
      rethrow;
    }
  }

  static Future<List<String>?> getAllKeys() async {
    final all = await readAll();
    return all?.keys.toList(growable: false);
  }

  static Future<void> write({required String key, required String value}) async {
    await _ensureInitialized();
    try {
      return await storage.write(key: key, value: value);
    } on PlatformException catch (e) {
      if (_isAlgorithmChangedError(e)) {
        AppLogger.d("[SecureStore] Algorithm changed detected on write($key) – wiping all keys and retrying.");
        await _wipeAllIgnoreErrors();
        return await storage.write(key: key, value: value);
      }
      rethrow;
    }
  }

  static Future<void> delete({required String key}) async {
    await _ensureInitialized();
    try {
      await storage.delete(key: key);
    } on PlatformException catch (e) {
      if (_isAlgorithmChangedError(e)) {
        await _wipeAllIgnoreErrors();
        return;
      }
      rethrow;
    }
  }

  static Future<void> deleteAll() async {
    await _ensureInitialized();
    await _wipeAllIgnoreErrors();
  }

  static Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  // iOS: moves the entries of older app versions to the current options.
  // A temporary copy keeps the value if the app stops in between.
  // Never throws.
  static Future<void> _migrateIosAccessibility() async {
    if (kIsWeb || !Platform.isIOS) return;
    try {
      if (await storage.read(key: _migrationDoneKey) != null) return;
      final legacy = await storage.readAll(iOptions: _legacyIosOptions);
      final current = await storage.readAll();
      for (final entry in current.entries.where((e) => e.key.startsWith(_migrationPrefix))) {
        final key = entry.key.substring(_migrationPrefix.length);
        if (!current.containsKey(key) && !legacy.containsKey(key)) {
          await storage.write(key: key, value: entry.value);
        }
        await storage.delete(key: entry.key);
      }
      final toMove = legacy.entries.where((e) => !e.key.startsWith(_migrationPrefix)).toList();
      for (final entry in toMove) {
        await _moveToThisDevice(entry.key, entry.value);
      }
      if (toMove.isNotEmpty) {
        AppLogger.i('[SecureStore] ${toMove.length} keychain items moved to this-device-only.');
      }
      await storage.write(key: _migrationDoneKey, value: '1');
    } catch (e) {
      AppLogger.e('[SecureStore] Keychain accessibility migration failed: $e');
    }
  }

  static Future<void> _moveToThisDevice(String key, String value) async {
    await storage.write(key: '$_migrationPrefix$key', value: value);
    await storage.delete(key: key);
    await storage.write(key: key, value: value);
    await storage.delete(key: '$_migrationPrefix$key');
  }

  // iOS: reads an entry that was not moved yet.
  static Future<String?> _readLegacyIos(String key) async {
    if (kIsWeb || !Platform.isIOS) return null;
    final value = await storage.read(key: key, iOptions: _legacyIosOptions);
    if (value != null) {
      try {
        await _moveToThisDevice(key, value);
      } catch (e) {
        AppLogger.e('[SecureStore] Moving $key to this-device-only failed: $e');
      }
    }
    return value;
  }

  // Whether the error is caused by a changed encryption of the device storage.
  static bool _isAlgorithmChangedError(PlatformException e) {
    final msg = (e.message ?? '').toLowerCase();
    final code = e.code.toLowerCase();
    return msg.contains('algorithm') ||
        msg.contains('algorithmchanged') ||
        code.contains('algorithm') ||
        code == 'exception' && msg.contains('badpadding');
  }

  // Deletes all entries and ignores errors.
  static Future<void> _wipeAllIgnoreErrors() async {
    try {
      await storage.deleteAll();
      AppLogger.d("[SecureStore] All keys wiped (fresh start).");
    } catch (e) {
      AppLogger.d("[SecureStore] Warning: could not wipe all keys: $e");
    }
  }
}