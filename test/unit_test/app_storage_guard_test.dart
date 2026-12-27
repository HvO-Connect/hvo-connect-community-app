import 'dart:io';

import 'package:app/components/app_storage_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppStorageGuard.clearDirectory', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('storage_guard_test');
    });

    tearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    test('deletes files and folders inside, keeps the directory itself', () async {
      await File('${dir.path}/Protokoll_42.pdf').writeAsString('pdf');
      await Directory('${dir.path}/image_picker/nested').create(recursive: true);
      await File('${dir.path}/image_picker/nested/photo.jpg').writeAsString('jpg');

      await AppStorageGuard.clearDirectory(dir);

      expect(await dir.exists(), isTrue);
      expect(await dir.list().isEmpty, isTrue);
    });

    test('a missing directory is no error', () async {
      await dir.delete(recursive: true);
      await AppStorageGuard.clearDirectory(dir);
      expect(await dir.exists(), isFalse);
    });
  });
}
