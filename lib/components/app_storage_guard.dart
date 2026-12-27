import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'app_logger.dart';

// Removes temporary files and keeps app data out of backups. Mobile only.
class AppStorageGuard {
  AppStorageGuard._();

  static const _backupChannel = MethodChannel('backup_exclusion');

  // Deletes temporary files. Called on app start and logout.
  static Future<void> clearTemporaryFiles() async {
    if (kIsWeb) return;
    try {
      final dirs = {(await getTemporaryDirectory()).path};
      if (Platform.isIOS) dirs.add(Directory.systemTemp.path);
      for (final path in dirs) {
        await clearDirectory(Directory(path));
      }
    } catch (e) {
      AppLogger.w('Clearing temporary files failed: $e');
    }
  }

  // Deletes everything inside the folder but keeps the folder itself.
  // Files still in use are skipped.
  @visibleForTesting
  static Future<void> clearDirectory(Directory dir) async {
    if (!await dir.exists()) return;
    await for (final entity in dir.list(followLinks: false)) {
      try {
        await entity.delete(recursive: true);
      } catch (e) {
        AppLogger.w('Could not delete ${entity.path}: $e');
      }
    }
  }

  // Keeps the app's own files out of iCloud and computer backups.
  static Future<void> excludeAppDataFromBackup() async {
    if (kIsWeb || !Platform.isIOS) return;
    try {
      final dirs = [
        await getApplicationDocumentsDirectory(),
        await getApplicationSupportDirectory(),
      ];
      for (final dir in dirs) {
        await dir.create(recursive: true);
        await _backupChannel.invokeMethod<void>('exclude', dir.path);
      }
    } catch (e) {
      AppLogger.w('Excluding app data from backup failed: $e');
    }
  }
}
