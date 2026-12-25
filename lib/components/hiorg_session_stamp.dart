import 'dart:async';
import 'package:app/src/secure_store.dart';

class SessionStamp {
  SessionStamp._();

  static const _key = 'lastOnlineAuthAtUtcMs';
  static const _minWriteInterval = Duration(minutes: 10);

  static int? _memLastOnline;
  static int? _memLastWriteAtMs;

  static Future<void> markOnlineOkThrottled() async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    final lastWrite = _memLastWriteAtMs;
    if (lastWrite != null &&
        (now - lastWrite) < _minWriteInterval.inMilliseconds) {
      return;
    }

    _memLastWriteAtMs = now;
    _memLastOnline = now;
    await SecureStore.write(key: _key, value: now.toString());
  }

  static Future<bool> withinGrace(Duration grace) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    final mem = _memLastOnline;
    if (mem != null) {
      return (now - mem) <= grace.inMilliseconds;
    }

    final raw = await SecureStore.read(key: _key);
    final v = int.tryParse(raw ?? '');
    if (v == null) return false;

    _memLastOnline = v;
    return (now - v) <= grace.inMilliseconds;
  }
}
