import 'dart:async';

class E2EEPeerLockManager {
  E2EEPeerLockManager._();
  static final E2EEPeerLockManager instance = E2EEPeerLockManager._();

  final Map<String, Future<void>> _tails = {};

  Future<T> runLocked<T>({
    required String key,
    required Future<T> Function() action,
  }) {
    final previous = _tails[key] ?? Future.value();
    final completer = Completer<void>();
    final current = previous.whenComplete(() => completer.future);

    _tails[key] = current;

    return previous.then((_) => action()).whenComplete(() {
      if (!completer.isCompleted) {
        completer.complete();
      }
      if (identical(_tails[key], current)) {
        _tails.remove(key);
      }
    });
  }

  void clearAll() {
    _tails.clear();
  }

  void clearKey(String key) {
    _tails.remove(key);
  }
}