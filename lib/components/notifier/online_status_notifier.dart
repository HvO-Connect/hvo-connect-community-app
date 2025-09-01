import 'dart:async';
import 'package:app/src/secure_store.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class OnlineStatusNotifier extends ChangeNotifier {
  static final OnlineStatusNotifier _instance = OnlineStatusNotifier._internal();
  factory OnlineStatusNotifier() => _instance;

  OnlineStatusNotifier._internal() {
    startPeriodicCheck();
  }

  bool _isOnline = true;
  Timer? _timer;

  bool get isOnline => _isOnline;

  void _updateStatus(bool status) {
    if (_isOnline != status) {
      _isOnline = status;
      notifyListeners();
    }
  }

  Future<bool> checkBackendReachable() async {
    try {
      var readyCheck = '${(await SecureStore.read(key: "apiUrl"))!}/v1/meta/ready';

      final uri = Uri.parse(readyCheck);

      await http.get(uri).timeout(const Duration(seconds: 3));

      _updateStatus(true);
      return true;
    } catch (_) {
      _updateStatus(false);
      return false;
    }
  }

  Future<bool> checkIfSystemIsOnline({bool onlyConnectivity = false}) async {
    return await checkBackendReachable();
  }

  void startPeriodicCheck() {
    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(seconds: 40),
      (_) async {
        await checkIfSystemIsOnline();
      },);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
