import 'package:flutter/material.dart';

class BottomNavNotifier extends ChangeNotifier {
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  void setIndex(int newIndex) {
    if (newIndex == _currentIndex) return;
    _currentIndex = newIndex;
    notifyListeners();
  }
}
