import 'insurance_card_scan_result.dart';

// Fields with a check digit need fewer matching reads.
const Set<InsuranceCardField> kInsuranceCardCheckedFields = {
  InsuranceCardField.insuranceNumber,
  InsuranceCardField.insuranceIk,
};

// A field is accepted once the same value was read several times.
// Single misread images do not reset the count.
class InsuranceCardStabilityTracker {
  final int requiredFrames;
  final int checkedFrames;
  final int window;
  final List<InsuranceCardField> fields;

  final Map<InsuranceCardField, String> _stable = {};
  final Map<InsuranceCardField, List<String?>> _history = {};

  InsuranceCardStabilityTracker({
    this.requiredFrames = 3,
    this.checkedFrames = 2,
    this.window = 6,
    this.fields = kInsuranceCardRequiredFields,
  });

  void add(Map<InsuranceCardField, String> frame, {int weight = 1}) {
    for (final field in fields) {
      if (_stable.containsKey(field)) continue;
      final history = _history.putIfAbsent(field, () => []);
      for (var i = 0; i < weight; i++) {
        history.add(frame[field]);
      }
      while (history.length > window) {
        history.removeAt(0);
      }
      final value = frame[field];
      if (value == null) continue;

      final count = history.where((v) => v == value).length;
      final needed = kInsuranceCardCheckedFields.contains(field) ? checkedFrames : requiredFrames;
      if (count >= needed) {
        _stable[field] = value;
        _history.remove(field);
      }
    }
  }

  Set<InsuranceCardField> get stableFields => _stable.keys.toSet();

  bool get isComplete => fields.every(_stable.containsKey);

  InsuranceCardScanResult get result => InsuranceCardScanResult.fromFields(_stable);
}
