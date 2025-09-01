import 'dart:convert';

class Category {
  final String name;
  String comment;
  final List<Field> elements;

  bool allMandatoryFilled = false;
  int notFilledButMandatory = 0;

  Category({
    required this.name,
    required this.comment,
    required this.elements,
  }){
    updateMandatoryStatus();
  }

  factory Category.fromJson(Map<String, dynamic> json, Map<String, bool> mandatoryMap) {
    return Category(
      name: json['Name'] ?? '',
      comment: json['comment'] ?? '',
      elements: (json['Elements'] as List<dynamic>)
          .map((element) => Field.fromJson(Map<String, dynamic>.from(element), mandatoryMap))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'comment': comment,
      'Elements': elements.map((element) => element.toJson()).toList(),
    };
  }

  void updateMandatoryStatus() {
    notFilledButMandatory = countMandatoryFields();
    allMandatoryFilled = allMandatoryFieldsFilled();
  }

  int countMandatoryFields() {
    return elements.where((field) {
      if (!field.isMandatory || field.deactivateMandatory) return false;
      if (field.value.isEmpty) return true;

      final hasValidEntry = field.value.any((val) {
        final str = val.toString().trim();

        if (str.toLowerCase() == 'false') return true;
        try {
          final decoded = jsonDecode(val);
          if (decoded is Map<String, dynamic>) {
            final innerValue = decoded['Value'];
            final innerStr = innerValue?.toString().trim() ?? '';
            return innerStr.isNotEmpty;
          }
        } catch (_) {

        }
        return str.isNotEmpty;
      });

      return !hasValidEntry;
    }).length;
  }

  bool allMandatoryFieldsFilled() {
    return elements.where((field) => field.isMandatory).every((field) {
      if (field.deactivateMandatory) return true;
      if (field.value.isEmpty) return false;

      final hasValidEntry = field.value.any((val) {
        final str = val.toString().trim();
        if (str.toLowerCase() == 'false') return true;
        try {
          final decoded = jsonDecode(str);
          if (decoded is Map<String, dynamic>) {
            final innerValue = decoded['Value'];
            final innerStr = innerValue?.toString().trim() ?? '';
            return innerStr.isNotEmpty && innerStr != 'false';
          }
        } catch (_) {
        }

        return str.isNotEmpty;
      });

      return hasValidEntry;
    });
  }
}

class Field {
  final String id;
  List<String> value;
  bool deactivateMandatory;
  final bool isMandatory;

  Field({
    required this.id,
    required this.value,
    required this.deactivateMandatory,
    this.isMandatory = false,
  });

  factory Field.fromJson(Map<String, dynamic> json, Map<String, bool> mandatoryMap) {
    final id = json['ID'] ?? '';
    return Field(
      id: json['ID'] ?? '',
      value: List<String>.from(json['Value'] ?? []),
      deactivateMandatory: json['DeactivateMandatory'] ?? false,
      isMandatory: mandatoryMap[id] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Value': value,
      'DeactivateMandatory': deactivateMandatory,
    };
  }
}
