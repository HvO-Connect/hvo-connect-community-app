import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:app/components/app_time_picker.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/blood_gas_catalog_loader.dart';
import 'package:app/components/category_handler/blood_gas.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/fields/handler/blood_gas_labels.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';

bool _isOffered(AppLocalizations l10n, String labelKey, bool deprecated) {
  return !deprecated && bloodGasLabel(l10n, labelKey) != null;
}

// Label of a parameter. Unknown keys are shown as they are.
String _parameterLabel(AppLocalizations l10n, BloodGasCatalog? catalog, String key) {
  return bloodGasLabel(l10n, catalog?.findParameter(key)?.labelKey) ?? key;
}

String _optionLabel(AppLocalizations l10n, BloodGasOption? option, String key) {
  return bloodGasLabel(l10n, option?.labelKey) ?? key;
}

String _groupLabel(AppLocalizations l10n, BloodGasCatalog? catalog, String key) {
  return bloodGasLabel(l10n, catalog?.findGroup(key)?.labelKey) ?? key;
}

String _valueWithUnit(AppLocalizations l10n, BloodGasCatalog? catalog, BloodGasSample sample, String key) {
  final value = sample.values[key] ?? '';
  final parameter = catalog?.findParameter(key);
  final unit = sample.unitFor(key) ??
      (parameter != null && parameter.units.length == 1 ? parameter.units.first.unit : '');
  var text = unit.isEmpty ? value : '$value $unit';
  if (parameter?.key == kBloodGasTemperatureKey && sample.temperatureCorrected) {
    text = '$text ${l10n.bloodGasCorrectedShort}';
  }
  return text;
}

String bloodGasSampleTitle(AppLocalizations l10n, BloodGasCatalog? catalog, BloodGasSample sample) {
  final ts = sample.dateTime;
  final parts = <String>[
    ts != null ? LocalDateTimeCodec.formatDateTime(ts) : sample.timestamp,
    _optionLabel(l10n, catalog?.findSampleType(sample.sampleType), sample.sampleType),
    if (sample.oxygenDelivery.isNotEmpty)
      '${l10n.bloodGasColumnOxygenDelivery}: '
          '${_optionLabel(l10n, catalog?.findOxygenDelivery(sample.oxygenDelivery), sample.oxygenDelivery)}',
  ];
  return parts.where((p) => p.isNotEmpty).join(' · ');
}

// One line per group in catalog order, unknown parameters at the end.
List<String> bloodGasSampleLines(AppLocalizations l10n, BloodGasCatalog? catalog, BloodGasSample sample) {
  final byGroup = <String, List<String>>{};
  final unknown = <String>[];

  final keys = sample.values.keys.toList();
  if (catalog != null) {
    int index(String key) {
      final i = catalog.parameters.indexWhere((p) => p.key.toLowerCase() == key.toLowerCase());
      return i == -1 ? catalog.parameters.length : i;
    }

    keys.sort((a, b) => index(a).compareTo(index(b)));
  }

  for (final key in keys) {
    final text = '${_parameterLabel(l10n, catalog, key)} ${_valueWithUnit(l10n, catalog, sample, key)}';
    final group = catalog?.findParameter(key)?.group;
    if (group == null) {
      unknown.add(text);
    } else {
      byGroup.putIfAbsent(group, () => []).add(text);
    }
  }

  final groupOrder = [
    ...?catalog?.groups.map((g) => g.key),
    ...byGroup.keys.where((k) => catalog?.findGroup(k) == null),
  ];
  return [
    for (final group in groupOrder)
      if (byGroup[group] != null) '${_groupLabel(l10n, catalog, group)}: ${byGroup[group]!.join(' · ')}',
    if (unknown.isNotEmpty) unknown.join(' · '),
  ];
}

class _BloodGasSampleCard extends StatelessWidget {
  final BloodGasSample sample;
  final BloodGasCatalog? catalog;
  final bool isValid;
  final Color defaultColor;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const _BloodGasSampleCard({
    required this.sample,
    required this.catalog,
    required this.isValid,
    required this.defaultColor,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lines = bloodGasSampleLines(l10n, catalog, sample);

    return Card(
      color: isValid ? defaultColor : Colors.orange.shade100,
      child: ListTile(
        textColor: Colors.black,
        leading: Icon(Icons.bloodtype, color: Colors.red.shade700),
        title: Text(bloodGasSampleTitle(l10n, catalog, sample)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...lines.map(Text.new),
            if (!isValid)
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange.shade900),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(l10n.bloodGasInvalidEntry, style: TextStyle(color: Colors.red.shade800)),
                  ),
                ],
              ),
          ],
        ),
        onTap: onTap,
        trailing: onDelete == null
            ? null
            : IconButton(
                icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
                onPressed: onDelete,
              ),
      ),
    );
  }
}

bool _entryValid(String raw, BloodGasCatalog? catalog, List<BloodGasParameterOption> options) {
  return catalog != null ? bloodGasEntryValid(raw, catalog, options) : bloodGasEntryStructureValid(raw, options);
}

Widget bloodGasCatalogMissingHint(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      AppLocalizations.of(context)!.bloodGasCatalogMissing,
      style: TextStyle(color: Colors.orange.shade800, fontStyle: FontStyle.italic),
    ),
  );
}

Widget _groupTitle(BuildContext context, String text) {
  return Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.blueGrey, fontWeight: FontWeight.w600),
    ),
  );
}

Widget _correctedLegend(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      AppLocalizations.of(context)!.bloodGasLegendCorrected,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
    ),
  );
}

class BloodGasFieldTemplate extends TemplateField {
  List<String> options;

  BloodGasFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
  }) : super(type: 'BloodGas');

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
    return BloodGasParametersEditor(template: this);
  }
}

class BloodGasParametersEditor extends StatefulWidget {
  final BloodGasFieldTemplate template;

  // For tests only: use this catalog instead of loading one.
  final BloodGasCatalog? catalog;

  const BloodGasParametersEditor({super.key, required this.template, this.catalog});

  @override
  State<BloodGasParametersEditor> createState() => _BloodGasParametersEditorState();
}

class _BloodGasParametersEditorState extends State<BloodGasParametersEditor> {
  BloodGasCatalog? _catalog;
  bool _loading = true;

  // Selected parameters with their preselected unit (null = default).
  late final Map<String, String?> _selected;
  late bool _allParameters;

  @override
  void initState() {
    super.initState();
    _selected = {
      for (final option in parseBloodGasParameterOptions(widget.template.options)) option.name: option.unit,
    };
    _allParameters = _selected.isEmpty;
    if (widget.catalog != null) {
      _catalog = widget.catalog;
      _loading = false;
    } else {
      _loadCatalog();
    }
  }

  Future<void> _loadCatalog() async {
    final catalog = await BloodGasCatalogLoader().getCatalog();
    if (!mounted) return;
    setState(() {
      _catalog = catalog;
      _loading = false;
    });
  }

  String? _selectedKey(String key) {
    for (final k in _selected.keys) {
      if (k.toLowerCase() == key.toLowerCase()) return k;
    }
    return null;
  }

  void _toggle(BloodGasParameter parameter, bool selected) {
    setState(() {
      final existing = _selectedKey(parameter.key);
      if (selected && existing == null) {
        _selected[parameter.key] = null;
      } else if (!selected && existing != null) {
        _selected.remove(existing);
      }
      _writeOptions();
    });
  }

  void _removeUnknown(String key) {
    setState(() {
      _selected.remove(key);
      _writeOptions();
    });
  }

  void _setUnit(BloodGasParameter parameter, String? unit) {
    setState(() {
      _selected[_selectedKey(parameter.key) ?? parameter.key] = unit;
      _writeOptions();
    });
  }

  void _clear() {
    setState(() {
      _selected.clear();
      _writeOptions();
    });
  }

  void _setAllParameters(bool value) {
    setState(() {
      _allParameters = value;
      _writeOptions();
    });
  }

  void _writeOptions() {
    if (_allParameters) {
      widget.template.options = const [];
      return;
    }
    final catalog = _catalog!;
    final ordered = <BloodGasParameterOption>[
      for (final p in catalog.parameters)
        if (_selectedKey(p.key) case final key?) BloodGasParameterOption(name: p.key, unit: _selected[key]),
      for (final e in _selected.entries)
        if (catalog.findParameter(e.key) == null) BloodGasParameterOption(name: e.key, unit: e.value),
    ];
    widget.template.options = ordered.map((o) => o.toOption()).toList();
  }

  Widget _parameterRow(AppLocalizations l10n, BloodGasCatalog catalog, BloodGasParameter parameter) {
    final key = _selectedKey(parameter.key);
    final selected = key != null;
    final unitKey = selected ? _selected[key] : null;
    final unit = parameter.findUnit(unitKey)?.unit;

    return Row(
      children: [
        Expanded(
          child: CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(_parameterLabel(l10n, catalog, parameter.key)),
            value: selected,
            onChanged: (value) => _toggle(parameter, value ?? false),
          ),
        ),
        if (selected && parameter.hasUnitChoice)
          DropdownButton<String?>(
            hint: Text(l10n.bloodGasUnitPreselection),
            value: unit,
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text('${l10n.bloodGasUnitDefault} (${parameter.defaultUnit.unit})'),
              ),
              for (final u in parameter.units) DropdownMenuItem<String?>(value: u.unit, child: Text(u.unit)),
            ],
            onChanged: (value) => _setUnit(parameter, value),
          ),
      ],
    );
  }

  // Deprecated parameters are only shown while they are selected.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final infoStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Colors.blueGrey,
          fontStyle: FontStyle.italic,
        );
    final catalog = _catalog;

    final children = <Widget>[
      Text(l10n.protocolTemplateFieldBloodGasInfo, style: infoStyle, textAlign: TextAlign.center),
      const SizedBox(height: 16),
    ];

    if (_loading) {
      children.add(const Center(child: CircularProgressIndicator()));
    } else if (catalog == null) {
      children.add(bloodGasCatalogMissingHint(context));
    } else {
      children.addAll([
        Text(l10n.bloodGasParametersTitle, style: Theme.of(context).textTheme.titleSmall),
        SwitchListTile(
          key: const ValueKey('bloodGasAllParameters'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.bloodGasAllowAllParameters),
          value: _allParameters,
          onChanged: _setAllParameters,
        ),
      ]);
    }

    if (catalog != null && !_allParameters) {
      children.add(Row(
        children: [
          Expanded(child: Text(l10n.bloodGasParametersHint, style: infoStyle)),
          if (_selected.isNotEmpty) TextButton(onPressed: _clear, child: Text(l10n.bloodGasClearSelection)),
        ],
      ));

      final shown = catalog.parameters
          .where((p) => _isOffered(l10n, p.labelKey, p.deprecated) || _selectedKey(p.key) != null)
          .toList();
      final groupKeys = [
        ...catalog.groups.map((g) => g.key),
        ...shown.map((p) => p.group).where((g) => catalog.findGroup(g) == null).toSet(),
      ];
      for (final group in groupKeys) {
        final parameters = shown.where((p) => p.group == group).toList();
        if (parameters.isEmpty) continue;
        children.add(_groupTitle(context, _groupLabel(l10n, catalog, group)));
        children.addAll(parameters.map((p) => _parameterRow(l10n, catalog, p)));
      }

      final unknown = _selected.keys.where((k) => catalog.findParameter(k) == null).toList();
      if (unknown.isNotEmpty) {
        children.add(_groupTitle(context, l10n.bloodGasUnknownParametersTitle));
        children.addAll(unknown.map((key) => CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(key, style: TextStyle(color: Colors.orange.shade800)),
              value: true,
              onChanged: (_) => _removeUnknown(key),
            )));
      }
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }
}

class BloodGasFieldFillable extends FillableFieldWidget {
  final List<String> options;
  List<String> value;

  BloodGasFieldFillable({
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
    return BloodGasFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class BloodGasFieldFillableWidget extends StatefulWidget {
  final BloodGasFieldFillable parent;
  final Function(String) onValueChange;

  const BloodGasFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<BloodGasFieldFillableWidget> createState() => _BloodGasFieldFillableWidgetState();
}

class _BloodGasFieldFillableWidgetState extends State<BloodGasFieldFillableWidget> {
  static const String _delimiter = "␞DELIM␞";

  late List<String> _values;
  late final List<BloodGasParameterOption> _options;
  BloodGasCatalog? _catalog;
  bool _catalogLoaded = false;
  List<BloodGasSample> _samples = [];
  List<bool> _valid = [];

  @override
  void initState() {
    super.initState();
    _values = widget.parent.value.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    sortBloodGasSamples(_values);
    _options = parseBloodGasParameterOptions(widget.parent.options);
    _recompute();
    _loadCatalog();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(widget.parent.value.join(_delimiter));
    });
  }

  Future<void> _loadCatalog() async {
    final catalog = await BloodGasCatalogLoader().getCatalog();
    if (!mounted) return;
    setState(() {
      _catalog = catalog;
      _catalogLoaded = true;
      _recompute();
    });
  }

  void _recompute() {
    _samples = _values.map(BloodGasSample.fromJsonString).toList();
    _valid = _values.map((raw) => _entryValid(raw, _catalog, _options)).toList();
  }

  void _updateParent() {
    sortBloodGasSamples(_values);
    widget.parent.value
      ..clear()
      ..addAll(_values);
    widget.onValueChange(widget.parent.value.join(_delimiter));
    setState(_recompute);
  }

  Future<void> _openEditDialog(BuildContext context, {int? index}) async {
    final catalog = _catalog;
    if (catalog == null) return;
    final isEdit = index != null && index >= 0 && index < _samples.length;

    final result = await showDialog<BloodGasSample>(
      context: context,
      builder: (_) => BloodGasSampleDialog(
        catalog: catalog,
        options: _options,
        initial: isEdit ? _samples[index] : null,
      ),
    );

    if (result == null) return;
    if (isEdit) {
      _values[index] = result.toJsonString();
    } else {
      _values.add(result.toJsonString());
    }
    _updateParent();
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
            if (index >= 0 && index < _values.length) {
              _values.removeAt(index);
            }
            _updateParent();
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
    final canEdit = _catalog != null;
    final List<Widget> children = [];

    if (_catalogLoaded && _catalog == null) {
      children.add(bloodGasCatalogMissingHint(context));
    }

    for (var i = 0; i < _samples.length; i++) {
      children.add(_BloodGasSampleCard(
        sample: _samples[i],
        catalog: _catalog,
        isValid: _valid[i],
        defaultColor: Colors.blue.shade100,
        onTap: canEdit ? () => _openEditDialog(context, index: i) : null,
        onDelete: () => _confirmDelete(context, i),
      ));
    }
    if (_samples.any((s) => s.temperatureCorrected)) children.add(_correctedLegend(context));

    final addButton = Tooltip(
      message: l10n.bloodGasAdd,
      child: InkWell(
        onTap: canEdit ? () => _openEditDialog(context) : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.blueGrey.shade200),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Icon(Icons.add, size: 36, color: canEdit ? Colors.blueGrey : Colors.grey.shade400),
          ),
        ),
      ),
    );

    children.add(const SizedBox(height: 8));
    children.add(addButton);

    return widget.parent.buildBaseFieldWidget(
      context,
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

class BloodGasSampleDialog extends StatefulWidget {
  final BloodGasCatalog catalog;
  final List<BloodGasParameterOption> options;
  final BloodGasSample? initial;

  const BloodGasSampleDialog({
    super.key,
    required this.catalog,
    required this.options,
    this.initial,
  });

  @override
  State<BloodGasSampleDialog> createState() => _BloodGasSampleDialogState();
}

class _BloodGasSampleDialogState extends State<BloodGasSampleDialog> {
  late DateTime _timestamp;
  String _sampleType = '';
  String _oxygenDelivery = '';
  // After a selection only the chosen option is shown until the list is opened again.
  bool _showAllSampleTypes = false;
  bool _showAllOxygenDeliveries = false;
  bool _temperatureCorrected = false;

  // Shown parameters in catalog order.
  late final List<BloodGasParameter> _parameters;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String> _comparators = {};
  final Map<String, BloodGasUnit> _units = {};

  // Values with unknown keys are kept unchanged.
  final Map<String, String> _unknownValues = {};
  final Map<String, String> _unknownUnits = {};
  String? _errorMessage;

  BloodGasCatalog get _catalog => widget.catalog;

  // Stored values that are no longer offered are still shown.
  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _timestamp = initial?.dateTime ?? DateTime.now();
    _sampleType = initial?.sampleType ?? '';
    _oxygenDelivery = initial?.oxygenDelivery ?? '';
    _temperatureCorrected = initial?.temperatureCorrected ?? false;

    final offered = bloodGasOfferedParameters(_catalog, widget.options);
    _parameters = _catalog.parameters
        .where((p) => offered.contains(p) || (initial?.valueFor(p.key) ?? '').isNotEmpty)
        .toList();

    for (final p in _parameters) {
      final stored = initial?.valueFor(p.key) ?? '';
      final (comparator, number) = p.allowsComparator ? splitBloodGasComparator(stored) : ('', stored);
      _controllers[p.key] = TextEditingController(text: number);
      _comparators[p.key] = comparator;
      _units[p.key] = p.findUnit(initial?.unitFor(p.key)) ?? bloodGasPreselectedUnit(p, widget.options);
    }

    if (initial != null) {
      for (final e in initial.values.entries) {
        if (_catalog.findParameter(e.key) == null) _unknownValues[e.key] = e.value;
      }
      for (final e in initial.units.entries) {
        if (_catalog.findParameter(e.key) == null) _unknownUnits[e.key] = e.value;
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _hasTemperature => (_controllers[kBloodGasTemperatureKey]?.text.trim() ?? '').isNotEmpty;

  String _composedValue(BloodGasParameter p) {
    final text = _controllers[p.key]!.text;
    return p.allowsComparator ? composeBloodGasValue(_comparators[p.key] ?? '', text) : normalizeBloodGasValue(text);
  }

  bool _isInvalid(BloodGasParameter p) {
    final value = _composedValue(p);
    return value.isNotEmpty && !bloodGasMatches(_units[p.key]!.regex, value);
  }

  BloodGasSample _buildSample() {
    final values = <String, String>{};
    final units = <String, String>{};
    for (final p in _parameters) {
      final value = _composedValue(p);
      if (value.isEmpty) continue;
      values[p.key] = value;
      final unit = _units[p.key]!.unit;
      if (unit.isNotEmpty) units[p.key] = unit;
    }
    values.addAll(_unknownValues);
    units.addAll(_unknownUnits);

    return BloodGasSample(
      timestamp: LocalDateTimeCodec.encodeDateTimeSeconds(_timestamp),
      sampleType: _sampleType,
      oxygenDelivery: _oxygenDelivery,
      temperatureCorrected: _temperatureCorrected && _hasTemperature,
      values: values,
      units: units,
    );
  }

  void _submit() {
    final l10n = AppLocalizations.of(context)!;
    if (_sampleType.isEmpty) {
      setState(() => _errorMessage = l10n.bloodGasSampleTypeRequired);
      return;
    }
    if (_parameters.any(_isInvalid)) {
      setState(() => _errorMessage = l10n.bloodGasInvalidValues);
      return;
    }
    final sample = _buildSample();
    if (bloodGasSampleIssues(sample, _catalog, widget.options).contains(BloodGasSampleIssue.noMeasuredValue)) {
      setState(() => _errorMessage = l10n.bloodGasMeasuredValueRequired);
      return;
    }
    Navigator.pop(context, sample);
  }

  Future<void> _pickTimestamp() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _timestamp,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (d == null || !mounted) return;
    final t = await showAppTimePicker(context, initialTime: TimeOfDay.fromDateTime(_timestamp));
    if (t == null || !mounted) return;
    setState(() => _timestamp = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  TextInputType _keyboardFor(BloodGasParameter p) {
    if (kIsWeb) return TextInputType.text;
    return TextInputType.numberWithOptions(decimal: true, signed: p.allowsSign);
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
    );
  }

  // Chips of a catalog list. Once something is selected, only that chip is shown.
  Widget _optionChips({
    required AppLocalizations l10n,
    required List<BloodGasOption> options,
    required String current,
    required bool allowDeselect,
    required bool expanded,
    required VoidCallback onExpand,
    required ValueChanged<String> onChanged,
  }) {
    bool isCurrent(String key) => key.toLowerCase() == current.toLowerCase();
    final offered = options.where((o) => _isOffered(l10n, o.labelKey, o.deprecated)).map((o) => o.key).toList();
    final keys = [
      if (current.isNotEmpty && !offered.any(isCurrent)) current,
      ...offered,
    ];
    final collapsed = current.isNotEmpty && !expanded && keys.length > 1;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final key in collapsed ? keys.where(isCurrent) : keys)
          ChoiceChip(
            label: Text(_optionLabel(
              l10n,
              options.where((o) => o.key.toLowerCase() == key.toLowerCase()).firstOrNull,
              key,
            )),
            selected: isCurrent(key),
            onSelected: (selected) {
              if (collapsed) return onExpand();
              onChanged(selected ? key : (allowDeselect ? '' : current));
            },
          ),
        if (collapsed)
          TextButton.icon(
            icon: const Icon(Icons.edit, size: 18),
            label: Text(l10n.bloodGasChange),
            onPressed: onExpand,
          ),
      ],
    );
  }

  // The sign changes from "=" to "<" to ">" and back.
  Widget _comparatorToggle(AppLocalizations l10n, BloodGasParameter p) {
    final current = _comparators[p.key] ?? '';
    const next = {'': kBloodGasComparatorLess, kBloodGasComparatorLess: kBloodGasComparatorGreater};
    return Tooltip(
      message: l10n.bloodGasComparatorTooltip,
      child: TextButton(
        key: ValueKey('bloodGasComparator_${p.key}'),
        style: TextButton.styleFrom(minimumSize: const Size(40, 40), padding: EdgeInsets.zero),
        onPressed: () => setState(() {
          _comparators[p.key] = next[_comparators[p.key] ?? ''] ?? '';
          _errorMessage = null;
        }),
        child: Text(
          current.isEmpty ? '=' : current,
          style: TextStyle(
            fontSize: 18,
            fontWeight: current.isEmpty ? FontWeight.normal : FontWeight.bold,
            color: current.isEmpty ? Colors.blueGrey : Colors.orange.shade800,
          ),
        ),
      ),
    );
  }

  // Changing the unit does not convert the value.
  Widget _unitMenu(AppLocalizations l10n, BloodGasParameter p) {
    final unit = _units[p.key]!;
    return PopupMenuButton<BloodGasUnit>(
      key: ValueKey('bloodGasUnit_${p.key}'),
      tooltip: l10n.bloodGasUnitTooltip,
      initialValue: unit,
      onSelected: (u) => setState(() {
        _units[p.key] = u;
        _errorMessage = null;
      }),
      itemBuilder: (_) => [for (final u in p.units) PopupMenuItem(value: u, child: Text(u.unit))],
      child: Padding(
        padding: const EdgeInsets.only(left: 8, right: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [Text(unit.unit), const Icon(Icons.arrow_drop_down)],
        ),
      ),
    );
  }

  Widget _parameterInput(AppLocalizations l10n, BloodGasParameter p) {
    final unit = _units[p.key]!;
    final orange = Colors.orange.shade800;
    final invalid = _isInvalid(p);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        key: ValueKey('bloodGasValue_${p.key}'),
        controller: _controllers[p.key],
        keyboardType: _keyboardFor(p),
        decoration: InputDecoration(
          labelText: _parameterLabel(l10n, _catalog, p.key),
          prefixIcon: p.allowsComparator ? _comparatorToggle(l10n, p) : null,
          suffixIcon: p.hasUnitChoice ? _unitMenu(l10n, p) : null,
          suffixText: !p.hasUnitChoice && unit.unit.isNotEmpty ? unit.unit : null,
          errorText: invalid ? l10n.protocolRegexNotMatchedError : null,
          errorStyle: TextStyle(color: orange),
          errorBorder: OutlineInputBorder(borderSide: BorderSide(color: orange)),
          focusedErrorBorder: OutlineInputBorder(borderSide: BorderSide(color: orange, width: 2)),
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() {
          if (p.key == kBloodGasTemperatureKey && !_hasTemperature) _temperatureCorrected = false;
          _errorMessage = null;
        }),
      ),
    );
  }

  Widget _temperatureCorrectedSwitch(AppLocalizations l10n) {
    final enabled = _hasTemperature;
    return CheckboxListTile(
      key: const ValueKey('bloodGasTemperatureCorrected'),
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(l10n.bloodGasTemperatureCorrected),
      subtitle: enabled ? null : Text(l10n.bloodGasTemperatureCorrectedHint),
      value: _temperatureCorrected && enabled,
      onChanged: enabled ? (value) => setState(() => _temperatureCorrected = value ?? false) : null,
    );
  }

  List<Widget> _buildParameterGroups(AppLocalizations l10n) {
    final groupKeys = [
      ..._catalog.groups.map((g) => g.key),
      ..._parameters.map((p) => p.group).where((g) => _catalog.findGroup(g) == null).toSet(),
    ];
    final widgets = <Widget>[];
    for (final group in groupKeys) {
      final parameters = _parameters.where((p) => p.group == group).toList();
      if (parameters.isEmpty) continue;
      widgets.add(_title(_groupLabel(l10n, _catalog, group)));
      for (final p in parameters) {
        widgets.add(_parameterInput(l10n, p));
        if (p.key == kBloodGasTemperatureKey) widgets.add(_temperatureCorrectedSwitch(l10n));
      }
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BaseDialog(
      title: l10n.bloodGasDialogTitle,
      saveButtonText: l10n.bloodGasApply,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(l10n.bloodGasColumnTime),
          Row(
            children: [
              Expanded(child: Text(LocalDateTimeCodec.formatDateTime(_timestamp))),
              TextButton(
                onPressed: () => setState(() => _timestamp = DateTime.now()),
                child: Text(l10n.bloodGasNow),
              ),
              IconButton(icon: const Icon(Icons.edit_calendar), onPressed: _pickTimestamp),
            ],
          ),
          _title(l10n.bloodGasColumnSampleType),
          _optionChips(
            l10n: l10n,
            options: _catalog.sampleTypes,
            current: _sampleType,
            allowDeselect: false,
            expanded: _showAllSampleTypes,
            onExpand: () => setState(() => _showAllSampleTypes = true),
            onChanged: (key) => setState(() {
              _sampleType = key;
              _showAllSampleTypes = false;
              _errorMessage = null;
            }),
          ),
          _title(l10n.bloodGasColumnOxygenDelivery),
          _optionChips(
            l10n: l10n,
            options: _catalog.oxygenDeliveries,
            current: _oxygenDelivery,
            allowDeselect: true,
            expanded: _showAllOxygenDeliveries,
            onExpand: () => setState(() => _showAllOxygenDeliveries = true),
            onChanged: (key) => setState(() {
              _oxygenDelivery = key;
              _showAllOxygenDeliveries = false;
            }),
          ),
          ..._buildParameterGroups(l10n),
          if (_unknownValues.isNotEmpty) ...[
            _title(l10n.bloodGasUnknownValuesHint),
            for (final e in _unknownValues.entries)
              Text(
                '${e.key}: ${e.value}${(_unknownUnits[e.key] ?? '').isEmpty ? '' : ' ${_unknownUnits[e.key]}'}',
                style: TextStyle(color: Colors.orange.shade800),
              ),
          ],
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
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

class BloodGasFieldReadable extends ReadableFieldWidget {
  final List<String> options;
  final List<String> value;

  BloodGasFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required this.options,
    required this.value,
  });

  @override
  Widget buildFieldWidget(BuildContext context) {
    final values = value.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    sortBloodGasSamples(values);
    return buildBaseFieldWidget(
      context,
      _BloodGasReadableList(values: values, options: parseBloodGasParameterOptions(options)),
    );
  }
}

class _BloodGasReadableList extends StatefulWidget {
  final List<String> values;
  final List<BloodGasParameterOption> options;

  const _BloodGasReadableList({required this.values, required this.options});

  @override
  State<_BloodGasReadableList> createState() => _BloodGasReadableListState();
}

class _BloodGasReadableListState extends State<_BloodGasReadableList> {
  BloodGasCatalog? _catalog;
  bool _catalogLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    final catalog = await BloodGasCatalogLoader().getCatalog();
    if (!mounted) return;
    setState(() {
      _catalog = catalog;
      _catalogLoaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.values.isEmpty) {
      return Text(
        AppLocalizations.of(context)!.bloodGasNone,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.blueGrey,
              fontStyle: FontStyle.italic,
            ),
      );
    }

    final samples = widget.values.map(BloodGasSample.fromJsonString).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_catalogLoaded && _catalog == null) bloodGasCatalogMissingHint(context),
        for (var i = 0; i < samples.length; i++)
          _BloodGasSampleCard(
            sample: samples[i],
            catalog: _catalog,
            isValid: _entryValid(widget.values[i], _catalog, widget.options),
            defaultColor: Colors.blueGrey.shade100,
          ),
        if (samples.any((s) => s.temperatureCorrected)) _correctedLegend(context),
      ],
    );
  }
}
