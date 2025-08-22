import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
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
    if(kIsWeb){
      return await checkBackendReachable();
    }

    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      _updateStatus(false);
      return false;
    }

    try {
      final backendUrl = await SecureStore.read(key: "apiUrl");
      if (backendUrl == null) {
        _updateStatus(false);
        return false;
      }

      await Future.delayed(const Duration(milliseconds: 200));

      return await checkBackendReachable();
      /*
      final host = Uri.parse(backendUrl).host;
      final result = await InternetAddress.lookup(host);
      final reachable = result.isNotEmpty && result.first.rawAddress.isNotEmpty;
      _updateStatus(reachable);
      return reachable;
       */
    } on SocketException catch (_) {
      _updateStatus(false);
      return false;
    } catch (e) {
      _updateStatus(false);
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
