import 'package:flutter/material.dart';
import 'package:app/components/category_handler/category.dart';

class MandatoryStatusNotifier extends ChangeNotifier {

  void updateAllStatuses(List<Category> categories) {
    for (var cat in categories) {
      cat.updateMandatoryStatus();
    }
    notifyListeners();
  }

  void updateOneStatuses(Category category) {
    category.updateMandatoryStatus();
    notifyListeners();
  }
}
