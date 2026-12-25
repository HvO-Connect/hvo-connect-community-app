// Checks that databases of older package versions can still be read.
// Never regenerate the fixtures with a newer version.
import 'dart:io';

import 'package:app/src/db/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  const fixtures = 'test/unit_test/src/db/fixtures/hive_ce_2_16_0';
  final oldKey = List<int>.generate(32, (i) => (i * 7 + 3) % 256);
  late Directory dir;

  Directory boxDir() => Directory('${dir.path}hvo_data');

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('hive_compat_test');
  });

  setUp(() async {
    await Hive.close();
    await boxDir().create(recursive: true);
    File('$fixtures/hvo_data_bad_keys.hive').copySync('${dir.path}/hvo_data_bad_keys.hive');
    for (final box in ['protocols', 'regexes']) {
      File('$fixtures/hvo_data_$box.hive').copySync('${boxDir().path}/hvo_data_$box.hive');
    }
  });

  tearDownAll(() async {
    await Hive.close();
    for (final d in [dir, boxDir()]) {
      if (await d.exists()) await d.delete(recursive: true);
    }
  });

  Future<BoxCollection> open(List<int> key) =>
      BoxCollection.open('hvo_data', {'protocols', 'regexes'}, path: dir.path, key: HiveAesCipher(key));

  test('data written by 2.16.0 is read unchanged', () async {
    final collection = await open(oldKey);
    final protocol = await (await collection.openBox<Map>('protocols')).get('p1');
    expect(protocol!['Name'], 'Einsatz Müller – ÄÖÜß');
    expect(protocol['Count'], 42);
    expect(protocol['Created'], DateTime.utc(2026, 12, 1, 8, 30, 15, 123));
    final fields = protocol['Fields'] as List;
    expect(fields.first, {'Id': 1, 'Value': 'a'});
    expect((fields.last as Map)['List'], [1, 2.5, true]);
    expect((fields.last as Map)['Value'], isNull);
    expect(await (await collection.openBox<Map>('regexes')).get('r1'), {'Pattern': r'^\d{5}$'});
  });

  test('a new key cannot open the old files (why DatabaseService deletes them first)', () async {
    Future<void> openAndRead() async {
      final collection = await open(Hive.generateSecureKey());
      await (await collection.openBox<Map>('protocols')).getAllKeys();
    }

    await expectLater(openAndRead(), throwsA(isA<HiveError>()));
  });

  test('after deleteCollectionFiles a new key opens an empty database', () async {
    await DatabaseService.deleteCollectionFiles(dir.path);
    final collection = await open(Hive.generateSecureKey());
    final protocols = await collection.openBox<Map>('protocols');
    expect(await protocols.getAllKeys(), isEmpty);
    await protocols.put('p2', {'a': 1});
    expect(await protocols.get('p2'), {'a': 1});
  });
}
