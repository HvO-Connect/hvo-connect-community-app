import 'dart:convert';

import 'package:app/src/secure_store.dart';

import 'protocol_share_models.dart';

// Stores access codes in the secure storage until they expire.
abstract class ShareCodeStore {
  Future<void> save(StoredShareCode entry);
  Future<StoredShareCode?> get(String shareId);
  Future<void> remove(String shareId);

  // Deletes expired entries and returns their number.
  Future<int> purgeExpired(DateTime now);
}

class SecureShareCodeStore implements ShareCodeStore {
  static const _indexKey = 'share_code_index';
  static String _key(String shareId) => 'share_code_$shareId';

  Future<List<String>> _readIndex() async {
    final raw = await SecureStore.read(key: _indexKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List).map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeIndex(List<String> ids) =>
      SecureStore.write(key: _indexKey, value: jsonEncode(ids));

  @override
  Future<void> save(StoredShareCode entry) async {
    await SecureStore.write(key: _key(entry.shareId), value: jsonEncode(entry.toJson()));
    final ids = await _readIndex();
    if (!ids.contains(entry.shareId)) {
      ids.add(entry.shareId);
      await _writeIndex(ids);
    }
  }

  @override
  Future<StoredShareCode?> get(String shareId) async {
    final raw = await SecureStore.read(key: _key(shareId));
    if (raw == null) return null;
    try {
      return StoredShareCode.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> remove(String shareId) async {
    await SecureStore.delete(key: _key(shareId));
    final ids = await _readIndex();
    if (ids.remove(shareId)) await _writeIndex(ids);
  }

  @override
  Future<int> purgeExpired(DateTime now) async {
    var removed = 0;
    for (final id in await _readIndex()) {
      final entry = await get(id);
      if (entry == null || !entry.expiresAt.isAfter(now)) {
        await remove(id);
        removed++;
      }
    }
    return removed;
  }
}

// For tests.
class InMemoryShareCodeStore implements ShareCodeStore {
  final Map<String, StoredShareCode> entries = {};

  @override
  Future<void> save(StoredShareCode entry) async => entries[entry.shareId] = entry;

  @override
  Future<StoredShareCode?> get(String shareId) async => entries[shareId];

  @override
  Future<void> remove(String shareId) async => entries.remove(shareId);

  @override
  Future<int> purgeExpired(DateTime now) async {
    final expired = entries.values.where((e) => !e.expiresAt.isAfter(now)).map((e) => e.shareId).toList();
    expired.forEach(entries.remove);
    return expired.length;
  }
}
