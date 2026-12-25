import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'web_storage_cipher.dart';

// Opens a box with values that are not encrypted by the app.
Future<CollectionBox<Map>> openPlainMapBox(BoxCollection collection, String name) {
  if (kIsWeb) {
    return collection.openBox<Map>(
      name,
      fromJson: (m) => Map<String, dynamic>.from(m),
    );
  }
  return collection.openBox<Map>(name);
}

// Web: encrypts every value before it is stored. IDs stay readable.

// The app does not use transactions, so txn is ignored.
class EncryptedCollectionBox implements CollectionBox<Map> {
  final CollectionBox<Map> _inner;
  final WebStorageCipher _cipher;

  EncryptedCollectionBox(this._inner, this._cipher);


  // Pending writes per box.
  static final _writes = Expando<Future<void>>('pendingWrites');

  String _context(String key) => '$name/$key';

  // Writes are stored in the order of the calls.
  Future<void> _enqueue(Future<void> Function() write) {
    final previous = _writes[_inner] ?? Future<void>.value();
    final next = previous.then((_) {}, onError: (_) {}).then((_) => write());
    _writes[_inner] = next;
    return next;
  }

  // Waits for all writes issued before.
  Future<void> _settled() => (_writes[_inner] ?? Future<void>.value()).then((_) {}, onError: (_) {});

  Future<Map?> _open(String key, Map? stored) async {
    if (stored == null) return null;
    final value = await _cipher.decrypt(stored, context: _context(key));
    return value == null ? null : Map<String, dynamic>.from(value as Map);
  }

  @override
  String get name => _inner.name;

  @override
  BoxCollection get boxCollection => _inner.boxCollection;

  @override
  Map Function(Map<String, dynamic>)? get fromJson => _inner.fromJson;

  @override
  Future<List<String>> getAllKeys([Object? txn]) async {
    await _settled();
    return _inner.getAllKeys();
  }

  @override
  Future<Map<String, Map>> getAllValues([Object? txn]) async {
    await _settled();
    final stored = await _inner.getAllValues();
    final keys = stored.keys.toList();
    final values = await Future.wait([for (final key in keys) _open(key, stored[key])]);
    return {
      for (var i = 0; i < keys.length; i++) keys[i]: values[i]!,
    };
  }

  @override
  Future<Map?> get(String key, [Object? txn]) async {
    await _settled();
    return _open(key, await _inner.get(key));
  }

  @override
  Future<List<Map?>> getAll(List<String> keys, [Object? txn]) async {
    await _settled();
    final stored = await _inner.getAll(keys);
    return Future.wait([for (var i = 0; i < keys.length; i++) _open(keys[i], stored[i])]);
  }

  @override
  Future<void> put(String key, Map val, [Object? transaction]) {
    final encrypted = _cipher.encrypt(val, context: _context(key))..ignore();
    return _enqueue(() async => _inner.put(key, await encrypted, transaction));
  }

  @override
  Future<void> delete(String key, [Object? txn]) => _enqueue(() => _inner.delete(key));

  @override
  Future<void> deleteAll(List<String> keys, [Object? txn]) => _enqueue(() => _inner.deleteAll(keys));

  @override
  Future<void> clear([Object? txn]) => _enqueue(() => _inner.clear());

  @override
  Future<void> flush() async {
    await _settled();
    return _inner.flush();
  }
}
