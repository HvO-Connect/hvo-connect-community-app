import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app/components/app_time_picker.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';


class GlasgowComaScaleEntry {
  String timestamp;
  String eye;
  String verbal;
  String motor;

  GlasgowComaScaleEntry({
    this.timestamp = '',
    this.eye = '',
    this.verbal = '',
    this.motor = '',
  });

  bool get isEmpty => timestamp.isEmpty && eye.isEmpty && verbal.isEmpty && motor.isEmpty;
  bool get isValid => glasgowComaScaleEntryValid(toJsonString());

  DateTime? get dateTime => LocalDateTimeCodec.decodeDateTime(timestamp);

  String get componentsLabel => 'E$eye V$verbal M$motor';
  String get sumLabel => glasgowComaScaleSumLabel(eye, verbal, motor);

  factory GlasgowComaScaleEntry.fromJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return GlasgowComaScaleEntry(
          timestamp: (decoded['timestamp'] ?? '').toString().trim(),
          eye: (decoded['eye'] ?? '').toString().trim().toUpperCase(),
          verbal: (decoded['verbal'] ?? '').toString().trim().toUpperCase(),
          motor: (decoded['motor'] ?? '').toString().trim().toUpperCase(),
        );
      }
    } catch (_) {}
    return GlasgowComaScaleEntry();
  }

  String toJsonString() {
    return jsonEncode({
      'timestamp': timestamp,
      'eye': eye,
      'verbal': verbal,
      'motor': motor,
    });
  }
}

String glasgowComaScaleSumLabel(String? eye, String? verbal, String? motor) {
  var sum = 0;
  for (final v in [eye, verbal, motor]) {
    sum += int.tryParse(v ?? '') ?? 0;
  }
  final suffix = (eye == kGcsEyeClosed ? kGcsEyeClosed : '') +
      (verbal == kGcsVerbalTube ? kGcsVerbalTube : '');
  return '$sum$suffix';
}

enum _GcsComponent { eye, verbal, motor }

String _gcsDescription(
    AppLocalizations l10n, _GcsComponent component, String value, bool pediatric) {
  switch (component) {
    case _GcsComponent.eye:
      switch (value) {
        case '4':
          return l10n.gcsEye4;
        case '3':
          return pediatric ? l10n.gcsPedEye3 : l10n.gcsEye3;
        case '2':
          return l10n.gcsEye2;
        case '1':
          return pediatric ? l10n.gcsPedEye1 : l10n.gcsEye1;
        case kGcsEyeClosed:
          return l10n.gcsEyeC;
      }
    case _GcsComponent.verbal:
      switch (value) {
        case '5':
          return pediatric ? l10n.gcsPedVerbal5 : l10n.gcsVerbal5;
        case '4':
          return pediatric ? l10n.gcsPedVerbal4 : l10n.gcsVerbal4;
        case '3':
          return pediatric ? l10n.gcsPedVerbal3 : l10n.gcsVerbal3;
        case '2':
          return pediatric ? l10n.gcsPedVerbal2 : l10n.gcsVerbal2;
        case '1':
          return pediatric ? l10n.gcsPedVerbal1 : l10n.gcsVerbal1;
        case kGcsVerbalTube:
          return l10n.gcsVerbalT;
      }
    case _GcsComponent.motor:
      switch (value) {
        case '6':
          return pediatric ? l10n.gcsPedMotor6 : l10n.gcsMotor6;
        case '5':
          return l10n.gcsMotor5;
        case '4':
          return l10n.gcsMotor4;
        case '3':
          return l10n.gcsMotor3;
        case '2':
          return l10n.gcsMotor2;
        case '1':
          return l10n.gcsMotor1;
      }
  }
  return '';
}

String _gcsEntryLabel(GlasgowComaScaleEntry entry) {
  final ts = entry.dateTime;
  final time = ts != null ? LocalDateTimeCodec.formatDateTime(ts) : entry.timestamp;
  return '$time – ${entry.componentsLabel} = ${entry.sumLabel}';
}

List<GlasgowComaScaleEntry> _parseEntries(List<String> values) {
  return values
      .map(GlasgowComaScaleEntry.fromJsonString)
      .where((e) => !e.isEmpty)
      .toList();
}

void _sortByTimestamp(List<GlasgowComaScaleEntry> entries) {
  entries.sort((a, b) {
    final ta = a.dateTime;
    final tb = b.dateTime;
    if (ta == null || tb == null) return ta == null ? (tb == null ? 0 : 1) : -1;
    return ta.compareTo(tb);
  });
}

class GlasgowComaScaleFieldTemplate extends TemplateField {
  GlasgowComaScaleFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
  }) : super(type: 'GlasgowComaScale');

  @override
  Map<String, dynamic> toJson() => {
        'ID': id,
        'Name': name,
        'Type': type,
        'Mandatory': mandatory,
        'AbleToDeactivateMandatory': ableToDeactivateMandatory,
      };

  @override
  Widget buildExtraFields(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        AppLocalizations.of(context)!.protocolTemplateFieldGlasgowComaScaleInfo,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.blueGrey,
              fontStyle: FontStyle.italic,
            ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class GlasgowComaScaleFieldFillable extends FillableFieldWidget {
  List<String> value;

  GlasgowComaScaleFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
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
    return GlasgowComaScaleFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class GlasgowComaScaleFieldFillableWidget extends StatefulWidget {
  final GlasgowComaScaleFieldFillable parent;
  final Function(String) onValueChange;

  const GlasgowComaScaleFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<GlasgowComaScaleFieldFillableWidget> createState() =>
      _GlasgowComaScaleFieldFillableWidgetState();
}

class _GlasgowComaScaleFieldFillableWidgetState
    extends State<GlasgowComaScaleFieldFillableWidget> {
  static const String _delimiter = "\u241EDELIM\u241E";
  late List<GlasgowComaScaleEntry> _entries;

  bool _showPediatric = false;

  @override
  void initState() {
    super.initState();
    _entries = _parseEntries(widget.parent.value);
    _sortByTimestamp(_entries);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(widget.parent.value.join(_delimiter));
    });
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

    final result = await showDialog<GlasgowComaScaleEntry>(
      context: context,
      builder: (_) => _GcsAssessmentDialog(
        initial: isEdit ? _entries[index] : null,
        showPediatric: _showPediatric,
        onPediatricChanged: (value) => _showPediatric = value,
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
      children.add(
        Card(
          color: entry.isValid ? Colors.blue.shade100 : Colors.red.shade50,
          child: ListTile(
            textColor: Colors.black,
            title: Text(_gcsEntryLabel(entry)),
            subtitle: entry.isValid ? null : Text(l10n.gcsInvalidEntry),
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
      message: l10n.gcsAddAssessment,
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

class _GcsAssessmentDialog extends StatefulWidget {
  final GlasgowComaScaleEntry? initial;
  final bool showPediatric;
  final ValueChanged<bool> onPediatricChanged;

  const _GcsAssessmentDialog({
    required this.initial,
    required this.showPediatric,
    required this.onPediatricChanged,
  });

  @override
  State<_GcsAssessmentDialog> createState() => _GcsAssessmentDialogState();
}

class _GcsAssessmentDialogState extends State<_GcsAssessmentDialog> {
  late DateTime _timestamp;
  String? _eye;
  String? _verbal;
  String? _motor;
  late bool _pediatric;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _timestamp = initial?.dateTime ?? DateTime.now();
    _eye = kGcsEyeValues.contains(initial?.eye) ? initial!.eye : null;
    _verbal = kGcsVerbalValues.contains(initial?.verbal) ? initial!.verbal : null;
    _motor = kGcsMotorValues.contains(initial?.motor) ? initial!.motor : null;
    _pediatric = widget.showPediatric;
  }

  bool get _isComplete => _eye != null && _verbal != null && _motor != null;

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

  void _submit() {
    Navigator.pop(
      context,
      GlasgowComaScaleEntry(
        timestamp: LocalDateTimeCodec.encodeDateTimeSeconds(_timestamp),
        eye: _eye!,
        verbal: _verbal!,
        motor: _motor!,
      ),
    );
  }

  Widget _buildGroup({
    required String title,
    required _GcsComponent component,
    required List<String> values,
    required String? selected,
    required ValueChanged<String> onSelected,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        ...values.map((value) {
          final isSelected = value == selected;
          return ListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            selected: isSelected,
            selectedTileColor: colorScheme.primary.withValues(alpha: 0.12),
            leading: CircleAvatar(
              radius: 16,
              backgroundColor:
                  isSelected ? colorScheme.primary : Colors.blueGrey.shade100,
              foregroundColor:
                  isSelected ? colorScheme.onPrimary : Colors.black87,
              child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            title: Text(_gcsDescription(l10n, component, value, _pediatric)),
            onTap: () => setState(() {
              onSelected(value);
              _errorMessage = null;
            }),
          );
        }),
      ],
    );
  }

  // Incomplete assessments are never saved.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final sumText =
        'E${_eye ?? '–'} V${_verbal ?? '–'} M${_motor ?? '–'} = ${glasgowComaScaleSumLabel(_eye, _verbal, _motor)}';

    return BaseDialog(
      title: l10n.gcsAssessmentDialogTitle,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.gcsTimestamp, style: Theme.of(context).textTheme.bodySmall),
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
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.gcsShowPediatric),
            subtitle: Text(l10n.gcsShowPediatricHint),
            value: _pediatric,
            onChanged: (value) {
              setState(() => _pediatric = value);
              widget.onPediatricChanged(value);
            },
          ),
          const Divider(),
          _buildGroup(
            title: _pediatric ? l10n.gcsEyeTitlePediatric : l10n.gcsEyeTitle,
            component: _GcsComponent.eye,
            values: kGcsEyeValues,
            selected: _eye,
            onSelected: (v) => _eye = v,
          ),
          const SizedBox(height: 12),
          _buildGroup(
            title: l10n.gcsVerbalTitle,
            component: _GcsComponent.verbal,
            values: kGcsVerbalValues,
            selected: _verbal,
            onSelected: (v) => _verbal = v,
          ),
          const SizedBox(height: 12),
          _buildGroup(
            title: l10n.gcsMotorTitle,
            component: _GcsComponent.motor,
            values: kGcsMotorValues,
            selected: _motor,
            onSelected: (v) => _motor = v,
          ),
          const Divider(),
          Text(
            '${l10n.gcsSum}: $sumText',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 8),
        ],
      ),
      onClose: () => Navigator.of(context).pop(),
      onSave: () {
        if (!_isComplete) {
          setState(() => _errorMessage = l10n.gcsIncompleteEntryError);
          return;
        }
        _submit();
      },
    );
  }
}

class GlasgowComaScaleFieldReadable extends ReadableFieldWidget {
  final List<String> value;

  GlasgowComaScaleFieldReadable({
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
          AppLocalizations.of(context)!.gcsNoAssessments,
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
            _gcsEntryLabel(entry),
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
