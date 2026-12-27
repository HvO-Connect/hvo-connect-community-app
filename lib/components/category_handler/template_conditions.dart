import 'category.dart';

// Templates without this format still contain the legacy rules.
const int currentConditionFormat = 2;

bool hasCurrentConditionFormat(Map<dynamic, dynamic> template) {
  final format = template['templateModel']?['ConditionFormat'];
  return format is num && format >= currentConditionFormat;
}

class FieldCondition {
  final String fieldId;
  final bool value;

  const FieldCondition({required this.fieldId, required this.value});

  static FieldCondition? tryFromJson(dynamic json) {
    if (json is! Map) return null;
    final fieldId = json['FieldId'];
    final value = json['Value'];
    if (fieldId is! String || fieldId.isEmpty) return null;
    if (json['Operator'] != 'equals' || (value != 'true' && value != 'false')) return null;
    return FieldCondition(fieldId: fieldId, value: value == 'true');
  }

  Map<String, dynamic> toJson() => {
        'FieldId': fieldId,
        'Operator': 'equals',
        'Value': value ? 'true' : 'false',
      };
}

// Conditions combined with "all" or "any".
class ConditionGroup {
  final bool matchAll;
  final List<FieldCondition> conditions;

  const ConditionGroup({required this.matchAll, required this.conditions});

  // Null when the group is missing or has no valid conditions.
  static ConditionGroup? tryFromJson(dynamic json) {
    if (json is! Map) return null;
    final conditions = (json['Conditions'] is List ? json['Conditions'] as List : const [])
        .map(FieldCondition.tryFromJson)
        .whereType<FieldCondition>()
        .toList();
    if (conditions.isEmpty) return null;
    return ConditionGroup(matchAll: json['Match'] == 'all', conditions: conditions);
  }

  Map<String, dynamic> toJson() => {
        'Match': matchAll ? 'all' : 'any',
        'Conditions': conditions.map((c) => c.toJson()).toList(),
      };
}

// showIf hides the element unless the conditions are met, hideIf when they are met.
class VisibilityRule {
  final bool showIf;
  final ConditionGroup group;

  const VisibilityRule({required this.showIf, required this.group});

  static VisibilityRule? tryFromJson(dynamic json) {
    if (json is! Map) return null;
    final mode = json['Mode'];
    if (mode != 'showIf' && mode != 'hideIf') return null;
    final group = ConditionGroup.tryFromJson(json);
    if (group == null) return null;
    return VisibilityRule(showIf: mode == 'showIf', group: group);
  }

  Map<String, dynamic> toJson() => {
        'Mode': showIf ? 'showIf' : 'hideIf',
        ...group.toJson(),
      };
}

// The conditions of one template version and their evaluation order.
class TemplateConditions {
  final List<VisibilityRule?> categoryVisibility;
  final Map<String, VisibilityRule> fieldVisibility;
  final Map<String, ConditionGroup> mandatoryOffIf;

  // Every node comes after the nodes it depends on.
  // Nodes in a cycle are left out and keep their default state.
  final List<_Node> _order;

  TemplateConditions._(this.categoryVisibility, this.fieldVisibility, this.mandatoryOffIf, this._order);

  factory TemplateConditions.fromSchema(List<dynamic> templateSchema) {
    final categoryVisibility = <VisibilityRule?>[];
    final fieldVisibility = <String, VisibilityRule>{};
    final mandatoryOffIf = <String, ConditionGroup>{};
    final categoryOfField = <String, int>{};

    for (var index = 0; index < templateSchema.length; index++) {
      final category = templateSchema[index];
      categoryVisibility.add(VisibilityRule.tryFromJson(category is Map ? category['Visibility'] : null));

      final elements = category is Map && category['Elements'] is List ? category['Elements'] as List : const [];
      for (final element in elements) {
        if (element is! Map) continue;
        final id = element['ID']?.toString();
        if (id == null || id.isEmpty) continue;
        categoryOfField[id] = index;

        final visibility = VisibilityRule.tryFromJson(element['Visibility']);
        if (visibility != null) fieldVisibility[id] = visibility;
        final mandatoryOff = ConditionGroup.tryFromJson(element['MandatoryOffIf']);
        if (mandatoryOff != null) mandatoryOffIf[id] = mandatoryOff;
      }
    }

    return TemplateConditions._(
      categoryVisibility,
      fieldVisibility,
      mandatoryOffIf,
      _evaluationOrder(categoryVisibility, fieldVisibility, categoryOfField),
    );
  }

  static List<_Node> _evaluationOrder(
    List<VisibilityRule?> categoryVisibility,
    Map<String, VisibilityRule> fieldVisibility,
    Map<String, int> categoryOfField,
  ) {
    List<_Node> dependencies(_Node node) => [
          ...?(node.isCategory ? categoryVisibility[node.categoryIndex!] : fieldVisibility[node.fieldId])
              ?.group
              .conditions
              .map((c) => _Node.field(c.fieldId)),
          if (!node.isCategory && categoryOfField[node.fieldId] != null) _Node.category(categoryOfField[node.fieldId]!),
        ];

    final order = <_Node>[];
    final state = <_Node, bool>{};
    final inCycle = <_Node>{};

    void visit(_Node node, List<_Node> path) {
      if (state[node] == true) return;
      if (state[node] == false) {
        inCycle.addAll(path.sublist(path.indexOf(node)));
        return;
      }
      state[node] = false;
      path.add(node);
      for (final dependency in dependencies(node)) {
        visit(dependency, path);
      }
      path.removeLast();
      state[node] = true;
      order.add(node);
    }

    for (var index = 0; index < categoryVisibility.length; index++) {
      visit(_Node.category(index), []);
    }
    for (final fieldId in categoryOfField.keys) {
      visit(_Node.field(fieldId), []);
    }
    return order.where((node) => !inCycle.contains(node)).toList();
  }

  // Applies the conditions to every field and category of the protocol.
  void apply(List<Category> categories) {
    final fields = {
      for (final category in categories)
        for (final field in category.elements) field.id: field,
    };
    final categoryOfField = {
      for (var index = 0; index < categories.length; index++)
        for (final field in categories[index].elements) field.id: index,
    };
    final visible = <_Node, bool>{};

    bool isVisible(_Node node) => visible[node] ?? _defaultVisible(node);

    bool met(ConditionGroup group) {
      bool conditionMet(FieldCondition condition) {
        final trigger = fields[condition.fieldId];
        if (trigger == null || !isVisible(_Node.field(trigger.id))) return false;
        final answer = _answer(trigger);
        return answer != null && answer == condition.value;
      }

      return group.matchAll ? group.conditions.every(conditionMet) : group.conditions.any(conditionMet);
    }

    bool visibleBy(VisibilityRule? rule) => rule == null || (rule.showIf ? met(rule.group) : !met(rule.group));

    for (final node in _order) {
      if (node.isCategory) {
        visible[node] = visibleBy(categoryVisibility[node.categoryIndex!]);
      } else {
        final categoryIndex = categoryOfField[node.fieldId];
        final categoryVisible = categoryIndex == null || isVisible(_Node.category(categoryIndex));
        visible[node] = categoryVisible && visibleBy(fieldVisibility[node.fieldId]);
      }
    }

    for (var index = 0; index < categories.length; index++) {
      final categoryVisible = isVisible(_Node.category(index));
      for (final field in categories[index].elements) {
        final node = _Node.field(field.id);
        field.hiddenByRuleset = !categoryVisible || !(visible[node] ?? _defaultVisible(node));
        final mandatoryOff = mandatoryOffIf[field.id];
        field.mandatoryDeactivatedByRuleset = mandatoryOff != null && met(mandatoryOff);
      }
      categories[index].updateMandatoryStatus();
    }
  }

  // State of a node that is not evaluated: its conditions count as not met.
  bool _defaultVisible(_Node node) {
    final rule = node.isCategory
        ? (node.categoryIndex! < categoryVisibility.length ? categoryVisibility[node.categoryIndex!] : null)
        : fieldVisibility[node.fieldId];
    return rule == null || !rule.showIf;
  }

  // Answer of the trigger field, or null when it is not answered.
  static bool? _answer(Field trigger) {
    final value = trigger.value.map((v) => v.trim()).where((v) => v.isNotEmpty).firstOrNull;
    switch (trigger.type) {
      case 'Checkbox':
        return value == 'true';
      case 'YesNo':
        return value == 'true' ? true : (value == 'false' ? false : null);
      default:
        return null;
    }
  }
}

class _Node {
  final int? categoryIndex;
  final String? fieldId;

  const _Node.category(int this.categoryIndex) : fieldId = null;
  const _Node.field(String this.fieldId) : categoryIndex = null;

  bool get isCategory => categoryIndex != null;

  @override
  bool operator ==(Object other) =>
      other is _Node && other.categoryIndex == categoryIndex && other.fieldId == fieldId;

  @override
  int get hashCode => Object.hash(categoryIndex, fieldId);
}
