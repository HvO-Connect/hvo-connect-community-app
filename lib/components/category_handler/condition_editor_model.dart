import 'template_conditions.dart';

class EditorField {
  final String id;
  final String name;
  final String type;
  final VisibilityRule? visibility;
  final ConditionGroup? mandatoryOffIf;

  const EditorField({
    required this.id,
    required this.name,
    required this.type,
    this.visibility,
    this.mandatoryOffIf,
  });

  bool get isTrigger => type == 'YesNo' || type == 'Checkbox';

  factory EditorField.fromJson(Map<dynamic, dynamic> json) => EditorField(
        id: json['ID']?.toString() ?? '',
        name: json['Name']?.toString() ?? '',
        type: json['Type']?.toString() ?? '',
        visibility: VisibilityRule.tryFromJson(json['Visibility']),
        mandatoryOffIf: ConditionGroup.tryFromJson(json['MandatoryOffIf']),
      );
}

class EditorCategory {
  final String name;
  final VisibilityRule? visibility;
  final List<EditorField> fields;

  const EditorCategory({required this.name, this.visibility, required this.fields});

  factory EditorCategory.fromJson(Map<dynamic, dynamic> json) => EditorCategory(
        name: json['Name']?.toString() ?? '',
        visibility: VisibilityRule.tryFromJson(json['Visibility']),
        fields: [
          for (final element in (json['Elements'] is List ? json['Elements'] as List : const []))
            if (element is Map) EditorField.fromJson(element),
        ],
      );
}

// What a condition belongs to: a field or a whole category.
class ConditionTarget {
  final String? fieldId;
  final int? categoryIndex;

  const ConditionTarget.field(String this.fieldId) : categoryIndex = null;
  const ConditionTarget.category(int this.categoryIndex) : fieldId = null;
}

class TriggerOptionGroup {
  final int categoryIndex;
  final String categoryName;
  final List<EditorField> triggers;

  const TriggerOptionGroup(this.categoryIndex, this.categoryName, this.triggers);
}

// All conditions of a template for the editor.
class TemplateConditionIndex {
  final List<EditorCategory> categories;

  TemplateConditionIndex(this.categories);

  int? categoryOf(String fieldId) {
    for (var index = 0; index < categories.length; index++) {
      if (categories[index].fields.any((f) => f.id == fieldId)) return index;
    }
    return null;
  }

  EditorField? field(String fieldId) {
    for (final category in categories) {
      for (final field in category.fields) {
        if (field.id == fieldId) return field;
      }
    }
    return null;
  }

  // Fields that may be triggers for the target, grouped by category.
  // Fields that would create a cycle are left out.
  List<TriggerOptionGroup> triggerOptions(ConditionTarget target, {required bool forVisibility}) {
    return [
      for (var index = 0; index < categories.length; index++)
        if (target.categoryIndex != index)
          TriggerOptionGroup(index, categories[index].name, [
            for (final field in categories[index].fields)
              if (field.isTrigger &&
                  field.id != target.fieldId &&
                  (!forVisibility || !_dependsOn(_Node.field(field.id), _Node.of(target))))
                field,
          ]),
    ].where((group) => group.triggers.isNotEmpty).toList();
  }

  // Whether the node depends on the target, directly or through other nodes.
  bool _dependsOn(_Node node, _Node target) {
    final seen = <_Node>{};
    final pending = [node];
    while (pending.isNotEmpty) {
      final current = pending.removeLast();
      if (current == target) return true;
      if (!seen.add(current)) continue;
      pending.addAll(_dependencies(current));
    }
    return false;
  }

  List<_Node> _dependencies(_Node node) {
    if (node.categoryIndex != null) {
      final index = node.categoryIndex!;
      if (index >= categories.length) return const [];
      return [...?categories[index].visibility?.group.conditions.map((c) => _Node.field(c.fieldId))];
    }
    final categoryIndex = categoryOf(node.fieldId!);
    return [
      ...?field(node.fieldId!)?.visibility?.group.conditions.map((c) => _Node.field(c.fieldId)),
      if (categoryIndex != null) _Node.category(categoryIndex),
    ];
  }

  // Number of conditions that use one of the fields as trigger.
  int usagesOf(Set<String> fieldIds) {
    int count(ConditionGroup? group) =>
        group?.conditions.where((c) => fieldIds.contains(c.fieldId)).length ?? 0;

    var total = 0;
    for (final category in categories) {
      total += count(category.visibility?.group);
      for (final field in category.fields) {
        total += count(field.visibility?.group) + count(field.mandatoryOffIf);
      }
    }
    return total;
  }
}

// The group without conditions on the given fields, or null when none is left.
ConditionGroup? withoutTriggers(ConditionGroup? group, Set<String> fieldIds) {
  if (group == null) return null;
  final conditions = group.conditions.where((c) => !fieldIds.contains(c.fieldId)).toList();
  if (conditions.isEmpty) return null;
  return ConditionGroup(matchAll: group.matchAll, conditions: conditions);
}

VisibilityRule? visibilityWithoutTriggers(VisibilityRule? rule, Set<String> fieldIds) {
  final group = withoutTriggers(rule?.group, fieldIds);
  return group == null ? null : VisibilityRule(showIf: rule!.showIf, group: group);
}

// A legacy rule that could not be converted exactly.
// It stays until it is marked as done.
class ConversionWarning {
  final String targetId;
  final String code;

  const ConversionWarning(this.targetId, this.code);

  static ConversionWarning? tryFromJson(dynamic json) {
    if (json is! Map) return null;
    final targetId = json['TargetId'];
    final code = json['Code'];
    if (targetId is! String || targetId.isEmpty || code is! String || code.isEmpty) return null;
    return ConversionWarning(targetId, code);
  }

  Map<String, String> toJson() => {'TargetId': targetId, 'Code': code};

  @override
  bool operator ==(Object other) => other is ConversionWarning && other.targetId == targetId && other.code == code;

  @override
  int get hashCode => Object.hash(targetId, code);
}

// Open warnings on fields that still exist, each once.
List<ConversionWarning> openConversionWarnings(dynamic warnings, List<dynamic> schema) {
  final fieldIds = {
    for (final category in schema)
      if (category is Map && category['Elements'] is List)
        for (final element in category['Elements'] as List)
          if (element is Map && element['ID'] != null) element['ID'].toString(),
  };
  return (warnings is List ? warnings : const [])
      .map(ConversionWarning.tryFromJson)
      .whereType<ConversionWarning>()
      .where((warning) => fieldIds.contains(warning.targetId))
      .toSet()
      .toList();
}

List<Map<String, String>> openConversionWarningsJson(dynamic warnings, List<dynamic> schema) =>
    openConversionWarnings(warnings, schema).map((warning) => warning.toJson()).toList();

// Removes every condition on the given fields and returns the number removed.
int removeConditionsOnFields(List<dynamic> schema, Set<String> fieldIds) {
  var removed = 0;

  void clean(Map<dynamic, dynamic> json, String key) {
    final rule = key == 'Visibility' ? VisibilityRule.tryFromJson(json[key]) : null;
    final group = rule?.group ?? ConditionGroup.tryFromJson(json[key]);
    final hits = group?.conditions.where((c) => fieldIds.contains(c.fieldId)).length ?? 0;
    if (hits == 0) return;

    removed += hits;
    final cleaned = rule != null
        ? visibilityWithoutTriggers(rule, fieldIds)?.toJson()
        : withoutTriggers(group, fieldIds)?.toJson();
    if (cleaned == null) {
      json.remove(key);
    } else {
      json[key] = cleaned;
    }
  }

  for (final category in schema) {
    if (category is! Map) continue;
    clean(category, 'Visibility');
    for (final element in (category['Elements'] is List ? category['Elements'] as List : const [])) {
      if (element is! Map) continue;
      clean(element, 'Visibility');
      clean(element, 'MandatoryOffIf');
    }
  }
  return removed;
}

class _Node {
  final int? categoryIndex;
  final String? fieldId;

  const _Node.category(int this.categoryIndex) : fieldId = null;
  const _Node.field(String this.fieldId) : categoryIndex = null;

  factory _Node.of(ConditionTarget target) =>
      target.fieldId != null ? _Node.field(target.fieldId!) : _Node.category(target.categoryIndex!);

  @override
  bool operator ==(Object other) =>
      other is _Node && other.categoryIndex == categoryIndex && other.fieldId == fieldId;

  @override
  int get hashCode => Object.hash(categoryIndex, fieldId);
}
