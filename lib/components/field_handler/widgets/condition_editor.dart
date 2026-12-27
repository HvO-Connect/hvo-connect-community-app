import 'package:app/components/app_logger.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/category_handler/condition_editor_model.dart';
import 'package:app/components/category_handler/template_conditions.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

String _triggerName(AppLocalizations l10n, TemplateConditionIndex index, String fieldId) {
  final field = index.field(fieldId);
  if (field == null) return l10n.conditionsDeletedField;
  return field.name.trim().isNotEmpty ? field.name.trim() : l10n.unnamedTemplateTag;
}

String _valueLabel(AppLocalizations l10n, String? triggerType, bool value) {
  if (triggerType == 'YesNo') return value ? l10n.conditionsYes : l10n.conditionsNo;
  return value ? l10n.conditionsChecked : l10n.conditionsUnchecked;
}

// Readable text of a condition.
String conditionText(AppLocalizations l10n, TemplateConditionIndex index, FieldCondition condition) =>
    '${_triggerName(l10n, index, condition.fieldId)} ${l10n.conditionsIs} '
    '${_valueLabel(l10n, index.field(condition.fieldId)?.type, condition.value)}';

// Readable text of a visibility rule.
String visibilityText(AppLocalizations l10n, TemplateConditionIndex index, VisibilityRule rule) =>
    '${rule.showIf ? l10n.conditionsShowShort : l10n.conditionsHideShort} '
    '${_groupText(l10n, index, rule.group)}';

String mandatoryOffText(AppLocalizations l10n, TemplateConditionIndex index, ConditionGroup group) =>
    '${l10n.conditionsMandatoryOffShort} ${_groupText(l10n, index, group)}';

String _groupText(AppLocalizations l10n, TemplateConditionIndex index, ConditionGroup group) =>
    '(${group.matchAll ? l10n.conditionsMatchAllShort : l10n.conditionsMatchAnyShort}): '
    '${group.conditions.map((c) => conditionText(l10n, index, c)).join('; ')}';

// Text of a conversion warning.
String conversionWarningText(AppLocalizations l10n, String code) => switch (code) {
      'yesNoUnansweredChanged' => l10n.conditionWarningYesNoUnansweredChanged,
      'mixedShowHide' => l10n.conditionWarningMixedShowHide,
      'cycleRemoved' => l10n.conditionWarningCycleRemoved,
      'triggerMissing' => l10n.conditionWarningTriggerMissing,
      'unsupportedRule' => l10n.conditionWarningUnsupportedRule,
      _ => code,
    };

// Warning icon with the number of open conversion warnings.
// A tap opens the list where they are marked as done.
class ConversionWarningsButton extends StatelessWidget {
  final List<ConversionWarning> warnings;
  final TemplateConditionIndex index;
  // Removes the finished warnings and saves the template.
  final Future<void> Function(Set<ConversionWarning> done) onDone;

  const ConversionWarningsButton({
    super.key,
    required this.warnings,
    required this.index,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    if (warnings.isEmpty) return const SizedBox.shrink();
    return IconButton(
      tooltip: AppLocalizations.of(context)!.conditionsWarningsTitle,
      icon: Badge(
        label: Text('${warnings.length}'),
        child: Icon(Icons.warning_amber_rounded, color: Colors.orange.shade700),
      ),
      onPressed: () => showConversionWarningsDialog(context, warnings: warnings, index: index, onDone: onDone),
    );
  }
}

// If saving fails, the warnings stay in the list.
Future<void> showConversionWarningsDialog(
  BuildContext context, {
  required List<ConversionWarning> warnings,
  required TemplateConditionIndex index,
  required Future<void> Function(Set<ConversionWarning> done) onDone,
}) {
  final l10n = AppLocalizations.of(context)!;
  int position(ConversionWarning warning) {
    final categoryIndex = index.categoryOf(warning.targetId) ?? index.categories.length;
    final fields = categoryIndex < index.categories.length ? index.categories[categoryIndex].fields : const [];
    return categoryIndex * 100000 + fields.indexWhere((f) => f.id == warning.targetId);
  }

  final open = [...warnings]..sort((a, b) => position(a).compareTo(position(b)));
  var saving = false;

  return showUnfocusingDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) {
        Future<void> markDone(Set<ConversionWarning> done) async {
          if (saving) return;
          setDialogState(() => saving = true);
          try {
            await onDone(done);
            open.removeWhere(done.contains);
          } catch (e) {
            AppLogger.e('Conversion warnings could not be marked as done: $e');
          } finally {
            if (context.mounted) setDialogState(() => saving = false);
          }
          if (open.isEmpty && dialogContext.mounted) Navigator.pop(dialogContext);
        }

        return BaseDialog(
          title: l10n.conditionsWarningsTitle,
          content: [
            Text(
              l10n.conditionsWarningsHint,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
            ),
            const SizedBox(height: 8),
            for (final warning in open)
              ListTile(
                key: ValueKey('${warning.targetId}|${warning.code}'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.warning_amber_rounded, color: Colors.orange.shade700),
                title: Text(
                  [
                    _triggerName(l10n, index, warning.targetId),
                    if (index.categoryOf(warning.targetId) case final categoryIndex?)
                      index.categories[categoryIndex].name.trim(),
                  ].where((part) => part.isNotEmpty).join(' · '),
                ),
                subtitle: Text(conversionWarningText(l10n, warning.code)),
                trailing: IconButton(
                  icon: const Icon(Icons.check, color: Colors.green),
                  tooltip: l10n.conditionsWarningDone,
                  onPressed: saving ? null : () => markDone({warning}),
                ),
              ),
          ],
          onClose: () => Navigator.pop(dialogContext),
          onSave: open.isEmpty ? null : () => markDone(open.toSet()),
          saveButtonText: l10n.conditionsWarningsAllDone,
          showIcon: false,
        );
      },
    ),
  );
}

class _ConditionRow {
  String? fieldId;
  bool value;

  _ConditionRow(this.fieldId, this.value);
}

// Edits the conditions of one group.
class ConditionGroupEditor extends StatefulWidget {
  final ConditionGroup? initial;
  final List<TriggerOptionGroup> options;
  final TemplateConditionIndex index;
  final ValueChanged<ConditionGroup?> onChanged;

  const ConditionGroupEditor({
    super.key,
    required this.initial,
    required this.options,
    required this.index,
    required this.onChanged,
  });

  @override
  State<ConditionGroupEditor> createState() => _ConditionGroupEditorState();
}

class _ConditionGroupEditorState extends State<ConditionGroupEditor> {
  late bool _matchAll = widget.initial?.matchAll ?? false;
  late final List<_ConditionRow> _rows = [
    for (final condition in widget.initial?.conditions ?? const <FieldCondition>[])
      _ConditionRow(condition.fieldId, condition.value),
  ];

  @override
  void initState() {
    super.initState();
    if (_rows.isEmpty && widget.options.isNotEmpty) _rows.add(_ConditionRow(null, true));
  }

  void _emit() {
    final conditions = [
      for (final row in _rows)
        if (row.fieldId != null) FieldCondition(fieldId: row.fieldId!, value: row.value),
    ];
    widget.onChanged(conditions.isEmpty ? null : ConditionGroup(matchAll: _matchAll, conditions: conditions));
  }

  void _update(VoidCallback change) {
    setState(change);
    _emit();
  }

  // A stored trigger that is no longer offered stays visible.
  List<DropdownMenuItem<String>> _triggerItems(String? current) {
    final theme = Theme.of(context);
    final offered = {for (final group in widget.options) ...group.triggers.map((t) => t.id)};
    return [
      for (final group in widget.options) ...[
        DropdownMenuItem(
          value: '\u0000${group.categoryIndex}',
          enabled: false,
          child: Text(
            group.categoryName,
            style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
          ),
        ),
        for (final trigger in group.triggers)
          DropdownMenuItem(
            value: trigger.id,
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(
                trigger.name.trim().isNotEmpty ? trigger.name.trim() : AppLocalizations.of(context)!.unnamedTemplateTag,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
      ],
      if (current != null && !offered.contains(current))
        DropdownMenuItem(
          value: current,
          child: Text(
            _triggerName(AppLocalizations.of(context)!, widget.index, current),
            style: TextStyle(color: theme.colorScheme.error),
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (widget.options.isEmpty && _rows.isEmpty) {
      return Text(
        l10n.conditionsNoTriggers,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.blueGrey, fontStyle: FontStyle.italic),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_rows.length > 1) ...[
          DropdownButtonFormField<bool>(
            initialValue: _matchAll,
            isExpanded: true,
            decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
            items: [
              DropdownMenuItem(value: true, child: Text(l10n.conditionsMatchAll)),
              DropdownMenuItem(value: false, child: Text(l10n.conditionsMatchAny)),
            ],
            onChanged: (value) => _update(() => _matchAll = value ?? false),
          ),
          const SizedBox(height: 8),
        ],
        for (final (position, row) in _rows.indexed)
          Padding(
            key: ObjectKey(row),
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    initialValue: row.fieldId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.conditionsTrigger,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _triggerItems(row.fieldId),
                    onChanged: (value) => _update(() => row.fieldId = value),
                  ),
                ),
                const SizedBox(width: 8),
                Text(l10n.conditionsIs),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<bool>(
                    initialValue: row.value,
                    isExpanded: true,
                    decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                    items: [
                      for (final value in [true, false])
                        DropdownMenuItem(
                          value: value,
                          child: Text(_valueLabel(l10n, widget.index.field(row.fieldId ?? '')?.type, value)),
                        ),
                    ],
                    onChanged: (value) => _update(() => row.value = value ?? true),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => _update(() => _rows.removeAt(position)),
                ),
              ],
            ),
          ),
        if (widget.options.isNotEmpty)
          TextButton.icon(
            onPressed: () => _update(() => _rows.add(_ConditionRow(null, true))),
            icon: const Icon(Icons.add),
            label: Text(l10n.conditionsAdd),
          ),
      ],
    );
  }
}

// Edits the visibility of a field or category.
class VisibilityRuleEditor extends StatefulWidget {
  final VisibilityRule? initial;
  final List<TriggerOptionGroup> options;
  final TemplateConditionIndex index;
  final ValueChanged<VisibilityRule?> onChanged;

  const VisibilityRuleEditor({
    super.key,
    required this.initial,
    required this.options,
    required this.index,
    required this.onChanged,
  });

  @override
  State<VisibilityRuleEditor> createState() => _VisibilityRuleEditorState();
}

class _VisibilityRuleEditorState extends State<VisibilityRuleEditor> {
  // Null = always visible, true = showIf, false = hideIf
  late bool? _showIf = widget.initial?.showIf;
  late ConditionGroup? _group = widget.initial?.group;

  void _emit() {
    widget.onChanged(_showIf == null || _group == null ? null : VisibilityRule(showIf: _showIf!, group: _group!));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<bool?>(
          initialValue: _showIf,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.conditionsVisibility,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
          items: [
            DropdownMenuItem(value: null, child: Text(l10n.conditionsAlwaysVisible)),
            DropdownMenuItem(value: true, child: Text(l10n.conditionsShowIf)),
            DropdownMenuItem(value: false, child: Text(l10n.conditionsHideIf)),
          ],
          onChanged: (value) {
            setState(() => _showIf = value);
            _emit();
          },
        ),
        if (_showIf != null) ...[
          const SizedBox(height: 8),
          ConditionGroupEditor(
            initial: _group,
            options: widget.options,
            index: widget.index,
            onChanged: (group) {
              _group = group;
              _emit();
            },
          ),
        ],
      ],
    );
  }
}

// Edits when a mandatory field is no longer mandatory.
class MandatoryOffIfEditor extends StatefulWidget {
  final ConditionGroup? initial;
  final List<TriggerOptionGroup> options;
  final TemplateConditionIndex index;
  final ValueChanged<ConditionGroup?> onChanged;

  const MandatoryOffIfEditor({
    super.key,
    required this.initial,
    required this.options,
    required this.index,
    required this.onChanged,
  });

  @override
  State<MandatoryOffIfEditor> createState() => _MandatoryOffIfEditorState();
}

class _MandatoryOffIfEditorState extends State<MandatoryOffIfEditor> {
  late bool _enabled = widget.initial != null;
  late ConditionGroup? _group = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.conditionsMandatoryOff),
          value: _enabled,
          onChanged: (value) {
            setState(() => _enabled = value);
            widget.onChanged(value ? _group : null);
          },
        ),
        if (_enabled)
          ConditionGroupEditor(
            initial: _group,
            options: widget.options,
            index: widget.index,
            onChanged: (group) {
              _group = group;
              widget.onChanged(group);
            },
          ),
      ],
    );
  }
}

// Read-only list of every condition of a template.
Future<void> showConditionsOverview(BuildContext context, List<dynamic> schema) {
  final l10n = AppLocalizations.of(context)!;
  final index = TemplateConditionIndex([
    for (final category in schema)
      if (category is Map) EditorCategory.fromJson(category),
  ]);

  final entries = <Widget>[];
  for (final category in index.categories) {
    if (category.visibility != null) {
      entries.add(ListTile(
        dense: true,
        leading: const Icon(Icons.folder_outlined),
        title: Text(category.name),
        subtitle: Text(visibilityText(l10n, index, category.visibility!)),
      ));
    }
    for (final field in category.fields) {
      if (field.visibility == null && field.mandatoryOffIf == null) continue;
      entries.add(ListTile(
        dense: true,
        leading: const Icon(Icons.rule),
        title: Text('${field.name.trim().isNotEmpty ? field.name.trim() : l10n.unnamedTemplateTag} · ${category.name}'),
        subtitle: Text([
          if (field.visibility != null) visibilityText(l10n, index, field.visibility!),
          if (field.mandatoryOffIf != null) mandatoryOffText(l10n, index, field.mandatoryOffIf!),
        ].join('\n')),
      ));
    }
  }

  return showDialog(
    context: context,
    builder: (dialogContext) => BaseDialog(
      title: l10n.conditionsOverview,
      content: entries.isEmpty ? [Text(l10n.conditionsOverviewEmpty)] : entries,
      onClose: () => Navigator.of(dialogContext).pop(),
    ),
  );
}
