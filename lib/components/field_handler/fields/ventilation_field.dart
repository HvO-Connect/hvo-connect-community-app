import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:app/components/app_time_picker.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/regex_loader.dart';
import 'package:app/components/category_handler/ventilation.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/fields/handler/ventilation_device_presets.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';


class VentilationEntry {
  final String timestamp;
  final String mode;

  final Map<String, String> values;

  VentilationEntry({
    this.timestamp = '',
    this.mode = '',
    Map<String, String>? values,
  }) : values = values ?? {};

  bool get isEmpty => timestamp.isEmpty && mode.isEmpty && values.isEmpty;

  bool isValidFor(List<VentilationMode> modes) => ventilationEntryValid(toJsonString(), modes);

  DateTime? get dateTime => LocalDateTimeCodec.decodeDateTime(timestamp);

  factory VentilationEntry.fromJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final values = <String, String>{};
        for (final e in decoded.entries) {
          if (e.key == kVentilationTimestampKey || e.key == kVentilationModeKey) continue;
          final value = (e.value ?? '').toString().trim();
          if (value.isNotEmpty) values[e.key] = value;
        }
        return VentilationEntry(
          timestamp: (decoded[kVentilationTimestampKey] ?? '').toString().trim(),
          mode: (decoded[kVentilationModeKey] ?? '').toString(),
          values: values,
        );
      }
    } catch (_) {}
    return VentilationEntry();
  }

  String toJsonString() {
    return jsonEncode({
      kVentilationTimestampKey: timestamp,
      kVentilationModeKey: mode,
      for (final key in sortVentilationParameters(values.keys))
        if (values[key]!.isNotEmpty) key: values[key],
    });
  }
}

String ventilationEntrySummary(VentilationEntry entry) {
  final ts = entry.dateTime;
  final time = ts != null ? LocalDateTimeCodec.formatDateTime(ts) : entry.timestamp;
  final parts = <String>[entry.mode];
  for (final key in sortVentilationParameters(entry.values.keys)) {
    final label = kVentilationParametersByKey[key]?.shortLabel ?? key;
    final value = entry.values[key]!;
    parts.add(key == 'fio2' ? '$label $value %' : '$label $value');
  }
  return '$time – ${parts.join(' · ')}';
}

String _parameterLabel(AppLocalizations l10n, String key) {
  switch (key) {
    case 'af':
      return l10n.ventParamAf;
    case 'vt':
      return l10n.ventParamVt;
    case 'ti':
      return l10n.ventParamTi;
    case 'te':
      return l10n.ventParamTe;
    case 'ie':
      return l10n.ventParamIe;
    case 'fio2':
      return l10n.ventParamFio2;
    case 'peep':
      return l10n.ventParamPeep;
    case 'pinsp':
      return l10n.ventParamPinsp;
    case 'deltaPinsp':
      return l10n.ventParamDeltaPinsp;
    case 'deltaPsupp':
      return l10n.ventParamDeltaPsupp;
    case 'pmax':
      return l10n.ventParamPmax;
    case 'flow':
      return l10n.ventParamFlow;
    case 'fhf':
      return l10n.ventParamFhf;
    case 'amplitude':
      return l10n.ventParamAmplitude;
    case 'map':
      return l10n.ventParamMap;
  }
  return key;
}

String _parameterGroupLabel(AppLocalizations l10n, String group) {
  switch (group) {
    case 'timing':
      return l10n.ventilationGroupTiming;
    case 'volume':
      return l10n.ventilationGroupVolume;
    case 'pressure':
      return l10n.ventilationGroupPressure;
    case 'oxygen':
      return l10n.ventilationGroupOxygen;
    case 'hfo':
      return l10n.ventilationGroupHfo;
  }
  return group;
}

TextInputType _keyboardFor(String key) {
  if (kIsWeb || key == 'ie') return TextInputType.text;
  return TextInputType.numberWithOptions(decimal: key != 'fio2');
}

List<VentilationEntry> _parseEntries(List<String> values) {
  return values
      .map(VentilationEntry.fromJsonString)
      .where((e) => !e.isEmpty)
      .toList();
}

void _sortByTimestamp(List<VentilationEntry> entries) {
  entries.sort((a, b) {
    final ta = a.dateTime;
    final tb = b.dateTime;
    if (ta == null || tb == null) return ta == null ? (tb == null ? 0 : 1) : -1;
    return ta.compareTo(tb);
  });
}

class VentilationFieldTemplate extends TemplateField {
  List<String> options;

  VentilationFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
  }) : super(type: 'Ventilation');

  @override
  Map<String, dynamic> toJson() => {
        'ID': id,
        'Name': name,
        'Type': type,
        'Mandatory': mandatory,
        'AbleToDeactivateMandatory': ableToDeactivateMandatory,
        'Options': options,
      };

  @override
  Widget buildExtraFields(BuildContext context) {
    return _VentilationModesEditor(template: this);
  }
}

class _ModeDraft {
  final TextEditingController name;
  final List<String> parameters;

  _ModeDraft(String name, Iterable<String> parameters)
      : name = TextEditingController(text: name),
        parameters = sortVentilationParameters(parameters.toSet());

  VentilationMode toMode() => VentilationMode(name: name.text.trim(), parameters: List.of(parameters));
}

class _VentilationModesEditor extends StatefulWidget {
  final VentilationFieldTemplate template;

  const _VentilationModesEditor({required this.template});

  @override
  State<_VentilationModesEditor> createState() => _VentilationModesEditorState();
}

class _VentilationModesEditorState extends State<_VentilationModesEditor> {
  late final List<_ModeDraft> _drafts;

  @override
  void initState() {
    super.initState();
    _drafts = parseVentilationModes(widget.template.options)
        .map((m) => _ModeDraft(m.name, m.parameters))
        .toList();
  }

  @override
  void dispose() {
    for (final d in _drafts) {
      d.name.dispose();
    }
    super.dispose();
  }

  void _write() {
    widget.template.options = _drafts.map((d) => d.toMode().toOption()).toList();
  }

  void _toggleParameter(_ModeDraft draft, String key, bool selected) {
    setState(() {
      final params = {...draft.parameters};
      selected ? params.add(key) : params.remove(key);
      draft.parameters
        ..clear()
        ..addAll(sortVentilationParameters(params));
      _write();
    });
  }

  void _addMode() {
    setState(() {
      _drafts.add(_ModeDraft('', const []));
      _write();
    });
  }

  Future<void> _deleteMode(_ModeDraft draft) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => BaseConfirmationDialog(
        title: l10n.ventilationDeleteModeTitle,
        content: l10n.ventilationDeleteModeContent,
        confirmText: l10n.confirm,
        cancelText: l10n.cancel,
        onConfirm: () => Navigator.of(ctx).pop(true),
        onCancel: () => Navigator.of(ctx).pop(false),
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _drafts.remove(draft);
      draft.name.dispose();
      _write();
    });
  }

  // Currently not in use.
  // ignore: unused_element
  Future<void> _applyDevicePreset() async {
    final l10n = AppLocalizations.of(context)!;
    final preset = await showDialog<VentilationDevicePreset>(
      context: context,
      builder: (ctx) => BaseDialog(
        title: l10n.ventilationDevicePresetTitle,
        onClose: () => Navigator.of(ctx).pop(),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.ventilationDevicePresetInfo,
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
            ),
            const SizedBox(height: 8),
            ...kVentilationDevicePresets.map((preset) => ListTile(
                  leading: const Icon(Icons.air, color: Colors.blueGrey),
                  title: Text(preset.name),
                  subtitle: Text(preset.modes.map((m) => m.name).join(', ')),
                  onTap: () => Navigator.of(ctx).pop(preset),
                )),
          ],
        ),
      ),
    );
    if (preset == null || !mounted) return;

    setState(() {
      for (final mode in preset.modes) {
        final exists = _drafts.any((d) =>
            normalizeVentilationModeName(d.name.text) == normalizeVentilationModeName(mode.name));
        if (!exists) {
          _drafts.add(_ModeDraft(mode.name, mode.parameters));
        }
      }
      _write();
    });
  }

  // Unknown parameters are shown at the end.
  Widget _buildModeCard(_ModeDraft draft, List<VentilationMode> allModes) {
    final l10n = AppLocalizations.of(context)!;
    final issues = ventilationModeIssues(draft.toMode(), allModes);

    String? nameError;
    if (issues.contains(VentilationModeIssue.emptyName)) {
      nameError = l10n.ventilationModeEmptyNameError;
    } else if (issues.contains(VentilationModeIssue.duplicateName)) {
      nameError = l10n.ventilationModeDuplicateNameError;
    }

    String? parameterError;
    if (issues.contains(VentilationModeIssue.noParameters)) {
      parameterError = l10n.ventilationModeNoParametersError;
    } else if (issues.contains(VentilationModeIssue.unknownParameter) ||
        issues.contains(VentilationModeIssue.duplicateParameter) ||
        issues.contains(VentilationModeIssue.pinspConflict)) {
      parameterError = l10n.ventilationModeInvalidParametersError;
    }

    final unknownKeys = draft.parameters.where((k) => !kVentilationParametersByKey.containsKey(k)).toList();
    final groups = <(String?, List<String>)>[
      for (final group in kVentilationParameterGroups.entries) (_parameterGroupLabel(l10n, group.key), group.value),
      if (unknownKeys.isNotEmpty) (null, unknownKeys),
    ];
    final groupStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Colors.blueGrey,
          fontWeight: FontWeight.w600,
        );

    Widget chip(String key) {
      final selected = draft.parameters.contains(key);
      final blocked = !selected &&
          kVentilationExclusiveParameters.contains(key) &&
          draft.parameters.any((p) => p != key && kVentilationExclusiveParameters.contains(p));
      return FilterChip(
        label: Text(_parameterLabel(l10n, key)),
        selected: selected,
        onSelected: blocked ? null : (value) => _toggleParameter(draft, key, value),
      );
    }

    return Card(
      key: ObjectKey(draft),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: draft.name,
                    decoration: InputDecoration(
                      labelText: l10n.ventilationModeName,
                      border: const OutlineInputBorder(),
                      errorText: nameError,
                    ),
                    onChanged: (_) => setState(_write),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
                  onPressed: () => _deleteMode(draft),
                ),
              ],
            ),
            for (final (title, keys) in groups) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: title == null ? null : Text(title, style: groupStyle),
              ),
              Wrap(spacing: 6, runSpacing: 6, children: keys.map(chip).toList()),
            ],
            if (parameterError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(parameterError, style: const TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final infoStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Colors.blueGrey,
          fontStyle: FontStyle.italic,
        );
    final allModes = _drafts.map((d) => d.toMode()).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.protocolTemplateFieldVentilationInfo, style: infoStyle, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(l10n.ventilationPinspHint, style: infoStyle, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ..._drafts.map((d) => _buildModeCard(d, allModes)),
        if (_drafts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              l10n.ventilationNoModesError,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: Text(l10n.ventilationAddMode),
              onPressed: _addMode,
            ),
          ],
        ),
      ],
    );
  }
}

class VentilationFieldFillable extends FillableFieldWidget {
  final List<String> options;
  List<String> value;

  VentilationFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
    required this.options,
    required this.value,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Value': value,
      'DeactivateMandatory': deactivateMandatory,
    };
  }

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    return VentilationFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class VentilationFieldFillableWidget extends StatefulWidget {
  final VentilationFieldFillable parent;
  final Function(String) onValueChange;

  const VentilationFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<VentilationFieldFillableWidget> createState() => _VentilationFieldFillableWidgetState();
}

class _VentilationFieldFillableWidgetState extends State<VentilationFieldFillableWidget> {
  static const String _delimiter = "\u241EDELIM\u241E";
  late List<VentilationEntry> _entries;
  late final List<VentilationMode> _modes;
  Map<String, VentilationParameterRule> _rules = {};

  @override
  void initState() {
    super.initState();
    _modes = parseVentilationModes(widget.parent.options);
    _entries = _parseEntries(widget.parent.value);
    _sortByTimestamp(_entries);
    _loadRules();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(widget.parent.value.join(_delimiter));
    });
  }

  Future<void> _loadRules() async {
    final stored = await RegexLoader().getAllRegexData();
    if (!mounted) return;
    setState(() => _rules = resolveVentilationRules(stored));
  }

  void _updateParentFromEntries() {
    _sortByTimestamp(_entries);
    widget.parent.value
      ..clear()
      ..addAll(_entries.map((e) => e.toJsonString()));
    widget.onValueChange(widget.parent.value.join(_delimiter));
    setState(() {});
  }

  Future<void> _openEditDialog(BuildContext context, {int? index}) async {
    final isEdit = index != null && index >= 0 && index < _entries.length;

    final result = await showDialog<VentilationEntry>(
      context: context,
      builder: (_) => _VentilationEntryDialog(
        initial: isEdit ? _entries[index] : null,
        lastEntry: !isEdit && _entries.isNotEmpty ? _entries.last : null,
        modes: _modes,
        rules: _rules,
      ),
    );

    if (result == null) return;
    if (isEdit) {
      _entries[index] = result;
    } else {
      _entries.add(result);
    }
    _updateParentFromEntries();
  }

  Future<void> _confirmDelete(BuildContext context, int index) async {
    await showDialog(
      context: context,
      builder: (ctx) {
        return BaseConfirmationDialog(
          title: AppLocalizations.of(context)!.deleteFieldTitle,
          content: AppLocalizations.of(context)!.deleteFieldContent,
          confirmText: AppLocalizations.of(context)!.confirm,
          cancelText: AppLocalizations.of(context)!.cancel,
          onConfirm: () {
            if (index >= 0 && index < _entries.length) {
              _entries.removeAt(index);
            }
            _updateParentFromEntries();
            Navigator.of(ctx).pop();
          },
          onCancel: () => Navigator.of(ctx).pop(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final List<Widget> children = [];

    for (var i = 0; i < _entries.length; i++) {
      final entry = _entries[i];
      final isValid = entry.isValidFor(_modes);
      children.add(
        Card(
          color: isValid ? Colors.blue.shade100 : Colors.red.shade50,
          child: ListTile(
            textColor: Colors.black,
            title: Text(ventilationEntrySummary(entry)),
            subtitle: isValid ? null : Text(l10n.ventilationInvalidEntry),
            onTap: () async {
              await _openEditDialog(context, index: i);
            },
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
              onPressed: () async {
                await _confirmDelete(context, i);
              },
            ),
          ),
        ),
      );
    }

    final addButton = Tooltip(
      message: l10n.ventilationAddSetting,
      child: InkWell(
        onTap: () async {
          await _openEditDialog(context);
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.blueGrey.shade200),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Icon(Icons.add, size: 36, color: Colors.blueGrey),
          ),
        ),
      ),
    );

    children.add(const SizedBox(height: 8));
    children.add(addButton);

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );

    return widget.parent.buildBaseFieldWidget(context, fieldContent);
  }
}

class _VentilationEntryDialog extends StatefulWidget {
  final VentilationEntry? initial;
  final VentilationEntry? lastEntry;
  final List<VentilationMode> modes;
  final Map<String, VentilationParameterRule> rules;

  const _VentilationEntryDialog({
    required this.initial,
    required this.lastEntry,
    required this.modes,
    required this.rules,
  });

  @override
  State<_VentilationEntryDialog> createState() => _VentilationEntryDialogState();
}

class _VentilationEntryDialogState extends State<_VentilationEntryDialog> {
  late DateTime _timestamp;
  VentilationMode? _mode;
  String? _missingModeName;
  final Map<String, TextEditingController> _controllers = {
    for (final p in kVentilationParameters) p.key: TextEditingController(),
  };
  final Set<String> _invalidKeys = {};
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _timestamp = initial?.dateTime ?? DateTime.now();
    if (initial != null) {
      _applyEntry(initial);
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> get _visibleParameters {
    final mode = _mode;
    if (mode == null) return const [];
    return sortVentilationParameters(mode.parameters.where(kVentilationParametersByKey.containsKey).toSet());
  }

  void _applyEntry(VentilationEntry entry) {
    _mode = findVentilationMode(widget.modes, entry.mode);
    _missingModeName = _mode == null && entry.mode.trim().isNotEmpty ? entry.mode : null;
    for (final c in _controllers.entries) {
      c.value.text = entry.values[c.key] ?? '';
    }
    _invalidKeys.clear();
    _errorMessage = null;
    final mode = _mode;
    if (mode != null) {
      _discardParametersOutside(mode);
      _invalidKeys.addAll(_visibleParameters.where((key) => !_isValidValue(key, _controllers[key]!.text)));
    }
  }

  void _discardParametersOutside(VentilationMode mode) {
    for (final c in _controllers.entries) {
      if (!mode.parameters.contains(c.key)) {
        c.value.clear();
        _invalidKeys.remove(c.key);
      }
    }
  }

  void _selectMode(VentilationMode mode) {
    setState(() {
      _mode = mode;
      _missingModeName = null;
      _errorMessage = null;
      _discardParametersOutside(mode);
    });
  }

  bool _isValidValue(String key, String text) {
    final value = text.trim();
    if (value.isEmpty) return true;
    final rule = widget.rules[key];
    return rule == null || rule.matches(value);
  }

  Future<void> _pickTimestamp() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _timestamp,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (d == null || !mounted) return;
    final t = await showAppTimePicker(
      context,
      initialTime: TimeOfDay.fromDateTime(_timestamp),
    );
    if (t == null) return;
    setState(() {
      _timestamp = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    });
  }

  // Asks the user to confirm very small volumes, which may be entered in liters.
  Future<bool> _confirmSmallVt(String value) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => BaseConfirmationDialog(
        title: l10n.ventilationVtConfirmTitle,
        content: l10n.ventilationVtConfirmContent(value),
        confirmText: l10n.ventilationVtConfirmKeep,
        cancelText: l10n.ventilationVtConfirmCorrect,
        onConfirm: () => Navigator.of(ctx).pop(true),
        onCancel: () => Navigator.of(ctx).pop(false),
      ),
    );
    return confirmed == true;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final mode = _mode;

    if (mode == null) {
      setState(() => _errorMessage = l10n.ventilationModeRequiredError);
      return;
    }

    final visible = _visibleParameters;
    _invalidKeys
      ..clear()
      ..addAll(visible.where((key) => !_isValidValue(key, _controllers[key]!.text)));
    if (_invalidKeys.isNotEmpty) {
      setState(() => _errorMessage = l10n.ventilationInvalidValuesError);
      return;
    }

    final vtText = _controllers['vt']!.text.trim();
    final vt = parseVentilationNumber(vtText);
    if (visible.contains('vt') && vt != null && vt < 1) {
      final keep = await _confirmSmallVt(vtText);
      if (!keep || !mounted) return;
    }

    Navigator.pop(
      context,
      VentilationEntry(
        timestamp: LocalDateTimeCodec.encodeDateTimeSeconds(_timestamp),
        mode: mode.name,
        values: {
          for (final key in visible)
            if (_controllers[key]!.text.trim().isNotEmpty) key: _controllers[key]!.text.trim(),
        },
      ),
    );
  }

  Widget _buildParameterInput(AppLocalizations l10n, String key) {
    final unit = widget.rules[key]?.unit ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: _controllers[key],
        keyboardType: _keyboardFor(key),
        decoration: InputDecoration(
          labelText: _parameterLabel(l10n, key),
          suffixText: unit.isEmpty ? null : unit,
          helperText: key == 'ie' ? l10n.ventilationIeFormatHint : null,
          errorText: _invalidKeys.contains(key) ? l10n.protocolRegexNotMatchedError : null,
          border: const OutlineInputBorder(),
        ),
        onChanged: (value) => setState(() {
          _isValidValue(key, value) ? _invalidKeys.remove(key) : _invalidKeys.add(key);
          _errorMessage = null;
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final titleStyle = Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold);
    final hintStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Colors.blueGrey,
          fontStyle: FontStyle.italic,
        );
    final lastEntry = widget.lastEntry;

    return BaseDialog(
      title: l10n.ventilationSettingDialogTitle,
      saveButtonText: l10n.ventilationApply,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (lastEntry != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.content_copy),
                label: Text(l10n.ventilationUseLastSetting),
                onPressed: () => setState(() => _applyEntry(lastEntry)),
              ),
            ),
          Text(l10n.ventilationTimestamp, style: Theme.of(context).textTheme.bodySmall),
          Row(
            children: [
              Expanded(
                child: Text(
                  LocalDateTimeCodec.formatDateTime(_timestamp),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_calendar),
                onPressed: _pickTimestamp,
              ),
            ],
          ),
          const Divider(),
          Text(l10n.ventilationMode, style: titleStyle),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: widget.modes.map((mode) {
              return ChoiceChip(
                label: Text(mode.name),
                selected: identical(mode, _mode),
                onSelected: (_) => _selectMode(mode),
              );
            }).toList(),
          ),
          if (_missingModeName != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.ventilationModeMissingFromTemplate(_missingModeName!),
                style: TextStyle(color: Colors.orange.shade800),
              ),
            ),
          const Divider(),
          if (_mode == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l10n.ventilationSelectModeHint, style: hintStyle),
            )
          else ...[
            const SizedBox(height: 4),
            ..._visibleParameters.map((key) => _buildParameterInput(l10n, key)),
          ],
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 8),
        ],
      ),
      onClose: () => Navigator.of(context).pop(),
      onSave: _submit,
    );
  }
}

class VentilationFieldReadable extends ReadableFieldWidget {
  final List<String> value;

  VentilationFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required this.value,
  });

  @override
  Widget buildFieldWidget(BuildContext context) {
    final entries = _parseEntries(value);
    _sortByTimestamp(entries);

    if (entries.isEmpty) {
      return buildBaseFieldWidget(
        context,
        Text(
          AppLocalizations.of(context)!.ventilationNoSettings,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
        ),
      );
    }

    final cards = entries.map((entry) {
      return Card(
        color: Colors.blueGrey.shade100,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            ventilationEntrySummary(entry),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black),
          ),
        ),
      );
    }).toList();

    return buildBaseFieldWidget(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: cards,
      ),
    );
  }
}
