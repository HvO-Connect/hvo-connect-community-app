import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:app/src/secure_store.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class OnlineStatusNotifier extends ChangeNotifier {
  static final OnlineStatusNotifier _instance = OnlineStatusNotifier._internal();
  factory OnlineStatusNotifier() => _instance;
  OnlineStatusNotifier._internal() {
  }

  bool _isOnline = true;
  bool _isChecking = false;
  int _consecutiveFailures = 0;
  static const int _failuresBeforeOffline = 2;
  Timer? _timer;

  bool get isOnline => _isOnline;

  void _updateStatus(bool status) {
    if (_isOnline != status) {
      _isOnline = status;
      notifyListeners();
    }
  }

  void registerRequestSuccess() {
    _consecutiveFailures = 0;
    _updateStatus(true);
  }

  void registerRequestFailure() {
    _consecutiveFailures++;
    if (_consecutiveFailures >= _failuresBeforeOffline) {
      _updateStatus(false);
    }
  }

  void registerHardOffline() {
    _consecutiveFailures = _failuresBeforeOffline;
    _updateStatus(false);
  }

  Future<bool> checkBackendReachable() async {
    if (_isChecking) {
      return _isOnline;
    }

    _isChecking = true;
    try {
      final apiUrl = await SecureStore.read(key: "apiUrl");
      if (apiUrl == null || apiUrl.isEmpty) {
        _updateStatus(false);
        return false;
      }

      final readyCheck = '$apiUrl/v1/meta/ready';
      final uri = Uri.parse(readyCheck);

      await http.get(uri).timeout(const Duration(seconds: 2));
      registerRequestSuccess();
      return true;
    } catch (_) {
      registerRequestFailure();
      return false;
    } finally {
      _isChecking = false;
    }
  }

  Future<bool> checkIfSystemIsOnline({bool onlyConnectivity = false}) async {
    if(kIsWeb){
      return await checkBackendReachable();
    }

    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none)) {
        registerHardOffline();
        return false;
      }

      final backendUrl = await SecureStore.read(key: "apiUrl");
      if (backendUrl == null || backendUrl.isEmpty) {
        registerHardOffline();
        return false;
      }

      return await checkBackendReachable();
    } catch (e) {
      registerRequestFailure();
      return false;
    }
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
