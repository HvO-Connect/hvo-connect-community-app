import 'package:flutter/cupertino.dart';

class ProtocolEvaluationNotifier with ChangeNotifier {
  bool _statusChanged = false;

  bool get statusChanged => _statusChanged;

  void notifyProtocolEvaluationUpdated() {
    _statusChanged = !_statusChanged;
    notifyListeners();
  }

  void resetStatus(){
    _statusChanged = false;
  }
}
