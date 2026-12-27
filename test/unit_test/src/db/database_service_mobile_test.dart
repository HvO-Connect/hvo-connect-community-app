import 'dart:io';

import 'package:app/src/db/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory dir;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('mobile_db_test');
  });

  Directory boxDir() => Directory('${dir.path}hvo_data');

  tearDownAll(() async {
    await Hive.close();
    for (final d in [dir, boxDir()]) {
      if (await d.exists()) await d.delete(recursive: true);
    }
  });

  Future<List<String>> collectionFiles() async => [
        for (final d in [dir, boxDir()])
          if (await d.exists())
            await for (final entity in d.list())
              if (entity is File && entity.uri.pathSegments.last.startsWith('hvo_data_'))
                entity.uri.pathSegments.last,
      ];

  Future<BoxCollection> openWithData() async {
    final collection = await BoxCollection.open(
      'hvo_data',
      {'protocols', 'unsafed_protocols'},
      path: dir.path,
      key: HiveAesCipher(List<int>.generate(32, (i) => i)),
    );
    await (await collection.openSmartMapBox('protocols')).put('p1', {'a': 1});
    await (await collection.openSmartMapBox('unsafed_protocols')).put('p2', {'b': 2});
    return collection;
  }

  test('hive_ce: BoxCollection.deleteFromDisk leaves the files (why deleteCollectionFiles exists)', () async {
    final collection = await openWithData();
    await collection.deleteFromDisk();

    expect(await collectionFiles(), containsAll(['hvo_data_protocols.hive', 'hvo_data_unsafed_protocols.hive']));
    await DatabaseService.deleteCollectionFiles(dir.path);
  });

  test('deleteCollectionFiles removes everything while the boxes are open', () async {
    await openWithData();
    expect(await collectionFiles(), containsAll(['hvo_data_protocols.hive', 'hvo_data_bad_keys.hive']));

    await DatabaseService.deleteCollectionFiles(dir.path);

    expect(await collectionFiles(), isEmpty);
  });

  test('deleteCollectionFiles removes everything when the collection is not open', () async {
    await openWithData();
    await Hive.close();

    await DatabaseService.deleteCollectionFiles(dir.path);

    expect(await collectionFiles(), isEmpty);
  });

  test('a new collection after the delete starts empty', () async {
    await openWithData();
    await DatabaseService.deleteCollectionFiles(dir.path);

    final collection = await BoxCollection.open(
      'hvo_data',
      {'protocols', 'unsafed_protocols'},
      path: dir.path,
      key: HiveAesCipher(List<int>.generate(32, (i) => 255 - i)),
    );
    expect(await (await collection.openSmartMapBox('protocols')).getAllKeys(), isEmpty);
  });
}
