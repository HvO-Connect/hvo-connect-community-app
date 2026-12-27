import 'package:app/components/app_logger.dart';
import 'package:app/src/secure_store.dart';
import 'dart:math';

class DeviceIdGenerator {
  static const String _deviceIdKey = 'e2ee_device_id';

  static Future<String> getOrGenerateDeviceId() async {
    final existingId = await SecureStore.read(key: _deviceIdKey);

    if (existingId != null && existingId.isNotEmpty) {
      AppLogger.d('[Device-ID] Bestehende Device-ID geladen: ${existingId.substring(0, 8)}...');
      return existingId;
    }

    final newId = _generateUniqueDeviceId();
    await SecureStore.write(key: _deviceIdKey, value: newId);

    AppLogger.d('[Device-ID] Neue Device-ID generiert und gespeichert: ${newId.substring(0, 8)}...');
    return newId;
  }

  static String _generateUniqueDeviceId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random.secure();
    final randomPart = List.generate(16, (_) => random.nextInt(256))
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();

    return 'device-$timestamp-$randomPart';
  }

  static int deviceIdToInt(String deviceId) {
    if (deviceId.isEmpty) {
      AppLogger.e('[Device-ID] WARNUNG: Leere Device-ID übergeben, verwende Fallback');
      return 1;
    }

    var hash = 2166136261;
    for (var i = 0; i < deviceId.length; i++) {
      hash ^= deviceId.codeUnitAt(i);
      hash *= 16777619;
      hash = hash & 0x7FFFFFFF;
    }

    if (hash == 0) {
      hash = deviceId.length + 1;
    }

    AppLogger.d('[Device-ID] Hash für $deviceId: $hash');
    return hash;
  }

  static Future<void> clearDeviceId() async {
    await SecureStore.delete(key: _deviceIdKey);
    AppLogger.d('[Device-ID] Device-ID gelöscht');
  }

  static Future<bool> hasDeviceId() async {
    final existingId = await SecureStore.read(key: _deviceIdKey);
    return existingId != null && existingId.isNotEmpty;
  }
}
