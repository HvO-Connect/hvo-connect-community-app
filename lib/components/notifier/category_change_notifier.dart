import 'package:flutter/foundation.dart' show ChangeNotifier, setEquals;
import 'package:app/components/category_handler/category.dart';

class _MandatoryStatus {
  final Set<String> missingFieldIds;
  final bool allFilled;
  // False when the category is hidden by conditions.
  final bool visible;

  const _MandatoryStatus(this.missingFieldIds, this.allFilled, this.visible);

  bool sameAs(_MandatoryStatus other) =>
      allFilled == other.allFilled && visible == other.visible && setEquals(missingFieldIds, other.missingFieldIds);
}

class MandatoryStatusNotifier extends ChangeNotifier {
  final Expando<_MandatoryStatus> _lastNotified = Expando();

  void updateAllStatuses(List<Category> categories) {
    var changed = false;
    for (final cat in categories) {
      changed = _refresh(cat) || changed;
    }
    if (changed) notifyListeners();
  }

  void updateOneStatuses(Category category) {
    if (_refresh(category)) notifyListeners();
  }

  bool _refresh(Category category) {
    category.updateMandatoryStatus();
    final status = _MandatoryStatus(category.notFilledMandatoryFieldIds, category.allMandatoryFilled, category.isVisible);
    final last = _lastNotified[category];
    _lastNotified[category] = status;
    return last == null || !last.sameAs(status);
  }
}
