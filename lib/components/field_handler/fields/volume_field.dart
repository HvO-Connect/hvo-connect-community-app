import 'package:flutter/material.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/app_time_picker.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/field_handler/fields/volume_entry.dart';
import 'package:app/components/notification_bar.dart';

String volumeEntryTypeLabel(BuildContext context, String? entryType) {
  final l10n = AppLocalizations.of(context)!;

  switch (entryType) {
    case 'OralIntake':
      return l10n.volumeEntryTypeOralIntake;
    case 'Infusion':
      return l10n.volumeEntryTypeInfusion;
    case 'Perfusor':
      return l10n.volumeEntryTypePerfusor;
    case 'Bolus':
      return l10n.volumeEntryTypeBolus;
    case 'Injection':
      return l10n.volumeEntryTypeInjection;
    case 'Transfusion':
      return l10n.volumeEntryTypeTransfusion;
    case 'Flush':
      return l10n.volumeEntryTypeFlush;
    case 'Urine':
      return l10n.volumeEntryTypeUrine;
    case 'BloodLoss':
      return l10n.volumeEntryTypeBloodLoss;
    case 'Vomiting':
      return l10n.volumeEntryTypeVomiting;
    case 'Drainage':
      return l10n.volumeEntryTypeDrainage;
    case 'Stool':
      return l10n.volumeEntryTypeStool;
    case 'Other':
      return l10n.volumeEntryTypeOther;
    default:
      return entryType ?? '';
  }
}

abstract class VolumeFieldTemplate extends TemplateField {
  VolumeFieldTemplate({
    required super.name,
    required super.id,
    required super.type,
    super.mandatory,
    super.ableToDeactivateMandatory,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Name': name,
      'Type': type,
      'Mandatory': mandatory,
      'AbleToDeactivateMandatory': ableToDeactivateMandatory,
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    final infoText = type == 'VolumeOut'
        ? AppLocalizations.of(context)!.protocolTemplateFieldVolumeOutInfo
        : AppLocalizations.of(context)!.protocolTemplateFieldVolumeInInfo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          infoText,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.blueGrey,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class VolumeInFieldTemplate extends VolumeFieldTemplate {
  VolumeInFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
  }) : super(
    type: 'VolumeIn',
  );
}

class VolumeOutFieldTemplate extends VolumeFieldTemplate {
  VolumeOutFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
  }) : super(
    type: 'VolumeOut',
  );
}

abstract class VolumeFieldFillable extends FillableFieldWidget {
  List<String> value;
  String volumeType;

  VolumeFieldFillable({
    required this.volumeType,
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
    return VolumeFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange ?? (_) {},
    );
  }

  List<String> getAvailableEntryTypes();
}

class VolumeInFieldFillable extends VolumeFieldFillable {
  VolumeInFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
    required super.value,
  }) : super(volumeType: 'VolumeIn');

  @override
  List<String> getAvailableEntryTypes() => volumeInEntryTypes;
}

class VolumeOutFieldFillable extends VolumeFieldFillable {
  VolumeOutFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
    required super.value,
  }) : super(volumeType: 'VolumeOut');

  @override
  List<String> getAvailableEntryTypes() => volumeOutEntryTypes;
}

class VolumeFieldFillableWidget extends StatefulWidget {
  final VolumeFieldFillable parent;
  final Function(String) onValueChange;

  const VolumeFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<VolumeFieldFillableWidget> createState() => _VolumeFieldFillableWidgetState();
}

class _VolumeFieldFillableWidgetState extends State<VolumeFieldFillableWidget> {
  late List<VolumeEntry> _entries;

  @override
  void initState() {
    super.initState();
    _parseEntries();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(widget.parent.value.join("\u241EDELIM\u241E"));
    });
  }

  void _parseEntries() {
    _entries = widget.parent.value
        .where((raw) => raw.trim().isNotEmpty)
        .map((jsonString) => VolumeEntry.fromJsonString(jsonString))
        .where((entry) => !entry.isEmpty())
        .toList();

    widget.parent.value = _entries.map((e) => e.toJsonString()).toList();
  }

  void _updateParent() {
    widget.parent.value = _entries.map((e) => e.toJsonString()).toList();
    widget.onValueChange(widget.parent.value.join("\u241EDELIM\u241E"));
    setState(() {});
  }

  String _formatCardSubtitle(VolumeEntry entry) {
    final parts = <String>[];

    if (entry.volume != null && entry.volumeUnit != null) {
      parts.add('${entry.volume} ${entry.volumeUnit}');
    }
    if (entry.rate != null && entry.rateUnit != null) {
      parts.add('${entry.rate} ${entry.rateUnit}');
    }

    if (entry.time != null) {
      parts.add(LocalDateTimeCodec.formatTime(entry.time!));
    } else if (entry.start != null && entry.stop != null) {
      final startStr = LocalDateTimeCodec.formatTime(entry.start!);
      final stopStr = LocalDateTimeCodec.formatTime(entry.stop!);
      parts.add('$startStr - $stopStr');
    }

    return parts.join(' · ');
  }

  Future<void> _openEditDialog(BuildContext context, {int? index}) async {
    final entry = index != null && index >= 0 && index < _entries.length
        ? _entries[index]
        : VolumeEntry();

    final entryTypeController = TextEditingController(
        text: entry.entryType ?? '');
    final substanceController = TextEditingController(
        text: entry.substanceText ?? '');
    final volumeController = TextEditingController(
      text: entry.volume != null ? entry.volume.toString() : '',
    );
    final rateController = TextEditingController(
      text: entry.rate != null ? entry.rate.toString() : '',
    );
    final concentrationController = TextEditingController(
      text: entry.concentration != null ? entry.concentration.toString() : '',
    );
    final noteController = TextEditingController(text: entry.note ?? '');

    String? selectedVolumeUnit = entry.volumeUnit;
    String? selectedRateUnit = entry.rateUnit;
    String? selectedConcentrationUnit = entry.concentrationUnit;
    DateTime? selectedTime = entry.time;
    DateTime? selectedStart = entry.start;
    DateTime? selectedStop = entry.stop;

    await showDialog(
      context: context,
      builder: (ctx) {
        return BaseDialog(
          title:  AppLocalizations.of(context)!.editEntry,
          content: StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              final selectedType = entryTypeController.text;
              final color = volumeEntryTypeColors[selectedType] ?? Colors.grey;

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildEntryTypeDropdown(
                      context,
                      selectedType,
                          (newType) {
                        entryTypeController.text = newType;

                        selectedTime = null;
                        selectedStart = null;
                        selectedStop = null;

                        setDialogState(() {});
                      },
                      color,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      context,
                      substanceController,
                      AppLocalizations.of(context)!.substanceLabel,
                    ),
                    const SizedBox(height: 12),
                    _buildVolumeRow(
                      context,
                      volumeController,
                      selectedVolumeUnit,
                          (newUnit) {
                        setDialogState(() {
                          selectedVolumeUnit = newUnit;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildRateRow(
                      context,
                      rateController,
                      selectedRateUnit,
                          (newUnit) {
                        setDialogState(() {
                          selectedRateUnit = newUnit;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildConcentrationRow(
                      context,
                      concentrationController,
                      selectedConcentrationUnit,
                          (newUnit) {
                        setDialogState(() {
                          selectedConcentrationUnit = newUnit;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    if (isTimeBasedEntry(selectedType) ||
                        selectedType.isEmpty) ...[
                      _buildTimePickerRow(
                        context,
                        selectedTime,
                            (newTime) {
                          setDialogState(() {
                            selectedTime = newTime;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (isRangeBasedEntry(selectedType)) ...[
                      _buildDateTimePickerRow(
                        context,
                        'Start',
                        selectedStart,
                            (newDateTime) {
                          setDialogState(() {
                            selectedStart = newDateTime;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildDateTimePickerRow(
                        context,
                        'Stop',
                        selectedStop,
                            (newDateTime) {
                          setDialogState(() {
                            selectedStop = newDateTime;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    _buildTextField(
                      context,
                      noteController,
                      AppLocalizations.of(context)!.enterComment,
                      maxLines: 3,
                    ),
                  ],
                ),
              );
            },
          ),
          onClose: () => Navigator.of(ctx).pop(),
          onSave: () {
            if (!_validateEntry(
              entryTypeController.text,
              volumeController.text,
              selectedVolumeUnit,
              rateController.text,
              selectedRateUnit,
              concentrationController.text,
              selectedConcentrationUnit,
              selectedTime,
              selectedStart,
              selectedStop,
            )) {
              ErrorNotification(
                AppLocalizations.of(context)!.validationErrorMessage,
                Icons.error_outline,
              ).show(context);
              return;
            }

            final newEntry = VolumeEntry(
              entryType: entryTypeController.text.trim(),
              substanceText: substanceController.text.trim(),
              volume: _parseDouble(volumeController.text),
              volumeUnit: selectedVolumeUnit,
              rate: _parseDouble(rateController.text),
              rateUnit: selectedRateUnit,
              concentration: _parseDouble(concentrationController.text),
              concentrationUnit: selectedConcentrationUnit,
              time: selectedTime,
              start: selectedStart,
              stop: selectedStop,
              note: noteController.text
                  .trim()
                  .isEmpty ? null : noteController.text.trim(),
            );

            if (index != null && index >= 0 && index < _entries.length) {
              _entries[index] = newEntry;
            } else {
              _entries.add(newEntry);
            }

            _updateParent();
            Navigator.of(ctx).pop();
          },
        );
      },
    );
  }

  bool _validateEntry(String entryType,
      String volume,
      String? volumeUnit,
      String rate,
      String? rateUnit,
      String concentration,
      String? concentrationUnit,
      DateTime? time,
      DateTime? start,
      DateTime? stop,) {
    if (entryType.trim().isEmpty) return false;

    if (!widget.parent.getAvailableEntryTypes().contains(entryType)) {
      return false;
    }

    final parsedVolume = _parseDouble(volume);
    final parsedRate = _parseDouble(rate);
    final parsedConcentration = _parseDouble(concentration);

    if (volume.trim().isNotEmpty && parsedVolume == null) return false;
    if (rate.trim().isNotEmpty && parsedRate == null) return false;
    if (concentration.trim().isNotEmpty && parsedConcentration == null) return false;

    if (parsedVolume != null && parsedVolume < 0) return false;
    if (parsedRate != null && parsedRate < 0) return false;
    if (parsedConcentration != null && parsedConcentration < 0) return false;

    if (volume.trim().isNotEmpty && volumeUnit == null) return false;
    if (volume.trim().isEmpty && volumeUnit != null) return false;

    if (rate.trim().isNotEmpty && rateUnit == null) return false;
    if (rate.trim().isEmpty && rateUnit != null) return false;

    if (concentration.trim().isNotEmpty && concentrationUnit == null) return false;
    if (concentration.trim().isEmpty && concentrationUnit != null) return false;

    if (start != null && stop != null && stop.isBefore(start)) return false;

    if (isTimeBasedEntry(entryType) && time == null) {
      if (parsedVolume == null && parsedRate == null) return false;
    }

    if (isRangeBasedEntry(entryType) && (start == null || stop == null)) {
      if (parsedVolume == null && parsedRate == null) return false;
    }

    return parsedVolume != null || parsedRate != null;
  }

  double? _parseDouble(String value) {
    if (value
        .trim()
        .isEmpty) {
      return null;
    }
    try {
      return double.parse(value.replaceAll(',', '.'));
    } catch (_) {
      return null;
    }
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
            _updateParent();
            Navigator.of(ctx).pop();
          },
          onCancel: () {
            Navigator.of(ctx).pop();
          },
        );
      },
    );
  }

  Widget _buildEntryTypeDropdown(BuildContext context,
      String selectedValue,
      Function(String) onChanged,
      Color color,) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 2),
            borderRadius: BorderRadius.circular(4),
          ),
          child: DropdownButton<String>(
            value: selectedValue.isEmpty ? null : selectedValue,
            isExpanded: true,
            hint: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                AppLocalizations.of(context)!.entryType, style: TextStyle(fontWeight: FontWeight.normal),
              ),
            ),
            underline: const SizedBox(),
            items: widget.parent.getAvailableEntryTypes().map((type) {
              return DropdownMenuItem(
                value: type,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(volumeEntryTypeLabel(context, type)),
                ),
              );
            }).toList(),
            onChanged: (newValue) {
              if (newValue != null) {
                onChanged(newValue);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(BuildContext context,
      TextEditingController controller,
      String label, {
        int maxLines = 1,
      }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      maxLines: maxLines,
    );
  }

  Widget _buildVolumeRow(BuildContext context,
      TextEditingController controller,
      String? selectedUnit,
      Function(String?) onUnitChanged,) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.volumeLabel,
              border: const OutlineInputBorder(),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 1,
          child: DropdownButton<String>(
            value: selectedUnit,
            isExpanded: true,
            hint: Text(AppLocalizations.of(context)!.unitLabel),
            underline: const SizedBox(),
            items: volumeUnits.map((unit) {
              return DropdownMenuItem(value: unit, child: Text(unit));
            }).toList(),
            onChanged: onUnitChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildRateRow(BuildContext context,
      TextEditingController controller,
      String? selectedUnit,
      Function(String?) onUnitChanged,) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.rateLabel,
              border: const OutlineInputBorder(),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 1,
          child: DropdownButton<String>(
            value: selectedUnit,
            isExpanded: true,
            hint: Text(AppLocalizations.of(context)!.unitLabel),
            underline: const SizedBox(),
            items: rateUnits.map((unit) {
              return DropdownMenuItem(value: unit, child: Text(unit));
            }).toList(),
            onChanged: onUnitChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildConcentrationRow(BuildContext context,
      TextEditingController controller,
      String? selectedUnit,
      Function(String?) onUnitChanged,) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.concentrationLabel,
              border: const OutlineInputBorder(),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 1,
          child: DropdownButton<String>(
            value: selectedUnit,
            isExpanded: true,
            hint: Text(AppLocalizations.of(context)!.unitLabel),
            underline: const SizedBox(),
            items: concentrationUnits.map((unit) {
              return DropdownMenuItem(value: unit, child: Text(unit));
            }).toList(),
            onChanged: onUnitChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildTimePickerRow(BuildContext context,
      DateTime? selectedTime,
      Function(DateTime?) onTimeChanged,) {
    final displayText = selectedTime != null
        ? LocalDateTimeCodec.formatTime(selectedTime)
        : AppLocalizations.of(context)!.protocolFillableFieldTimeNoSelection;

    return Row(
      children: [
        Expanded(
          child: Text(displayText, style: Theme
              .of(context)
              .textTheme
              .bodyLarge),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () async {
            final selectedDate = await showDatePicker(
              context: context,
              initialDate: selectedTime ?? DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime(2100),
            );
            if (selectedDate == null) return;

            if (!context.mounted) return;
            final selectedTimeOfDay = await showAppTimePicker(
              context,
              initialTime: selectedTime != null
                  ? TimeOfDay.fromDateTime(selectedTime)
                  : TimeOfDay.now(),
            );
            if (selectedTimeOfDay == null) return;

            final combined = DateTime(
              selectedDate.year,
              selectedDate.month,
              selectedDate.day,
              selectedTimeOfDay.hour,
              selectedTimeOfDay.minute,
            );
            onTimeChanged(combined);
          },
          child: Text(
              AppLocalizations.of(context)!.protocolFillableFieldTimeSetButton),
        ),
      ],
    );
  }

  Widget _buildDateTimePickerRow(BuildContext context,
      String label,
      DateTime? selectedDateTime,
      Function(DateTime?) onDateTimeChanged,) {
    final displayText = selectedDateTime != null
        ? LocalDateTimeCodec.formatTime(selectedDateTime)
        : AppLocalizations.of(context)!.protocolFillableFieldTimeNoSelection;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme
                  .of(context)
                  .textTheme
                  .labelMedium),
              const SizedBox(height: 4),
              Text(displayText, style: Theme
                  .of(context)
                  .textTheme
                  .bodyLarge),
            ],
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () async {
            final selectedDate = await showDatePicker(
              context: context,
              initialDate: selectedDateTime ?? DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime(2100),
            );
            if (selectedDate == null) return;

            if (!context.mounted) return;
            final selectedTimeOfDay = await showAppTimePicker(
              context,
              initialTime: selectedDateTime != null
                  ? TimeOfDay.fromDateTime(selectedDateTime)
                  : TimeOfDay.now(),
            );
            if (selectedTimeOfDay == null) return;

            final combined = DateTime(
              selectedDate.year,
              selectedDate.month,
              selectedDate.day,
              selectedTimeOfDay.hour,
              selectedTimeOfDay.minute,
            );
            onDateTimeChanged(combined);
          },
          child: Text(
              AppLocalizations.of(context)!.protocolFillableFieldTimeSetButton),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = _entries.asMap().entries.map((entry) {
      final index = entry.key;
      final volumeEntry = entry.value;
      final color = volumeEntryTypeColors[volumeEntry.entryType] ?? Colors.grey;

      final localizedType = volumeEntryTypeLabel(context, volumeEntry.entryType);
      final substance = volumeEntry.substanceText ?? '';
      final title = localizedType.isEmpty
          ? substance
          : substance.isEmpty
          ? localizedType
          : '$localizedType: $substance';

      return Card(
        color: color.withValues(alpha: 0.1),
        child: ListTile(
          tileColor: Colors.transparent,
          title: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(_formatCardSubtitle(volumeEntry)),
          onTap: () async {
            await _openEditDialog(context, index: index);
          },
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
            onPressed: () async {
              await _confirmDelete(context, index);
            },
          ),
        ),
      );
    }).toList();

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cards.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              AppLocalizations.of(context)!.measurementTimeSeriesNoEntries,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          ...cards,
        const SizedBox(height: 8),
        InkWell(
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
              child: Icon(
                Icons.add,
                size: 36,
                color: Colors.blueGrey,
              ),
            ),
          ),
        ),
      ],
    );

    return widget.parent.buildBaseFieldWidget(context, fieldContent);
  }
}

abstract class VolumeFieldReadable extends ReadableFieldWidget {
  final List<String> value;
  final String volumeType;

  VolumeFieldReadable({
    required this.volumeType,
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required this.value,
  });

  List<String> getAvailableEntryTypes();

  List<VolumeEntry> _parseEntries() {
    return value
        .map((raw) => VolumeEntry.fromJsonString(raw))
        .where((entry) => !entry.isEmpty())
        .toList();
  }

  String _formatCardSubtitle(VolumeEntry entry) {
    final parts = <String>[];

    if (entry.volume != null && entry.volumeUnit != null) {
      parts.add('${entry.volume} ${entry.volumeUnit}');
    }

    if (entry.rate != null && entry.rateUnit != null) {
      parts.add('${entry.rate} ${entry.rateUnit}');
    }

    if (entry.concentration != null && entry.concentrationUnit != null) {
      parts.add('${entry.concentration} ${entry.concentrationUnit}');
    }

    if (entry.time != null) {
      parts.add(LocalDateTimeCodec.formatTime(entry.time!));
    } else if (entry.start != null && entry.stop != null) {
      parts.add('${LocalDateTimeCodec.formatTime(entry.start!)} - ${LocalDateTimeCodec.formatTime(entry.stop!)}');
    }

    if (entry.note != null && entry.note!.trim().isNotEmpty) {
      parts.add(entry.note!.trim());
    }

    return parts.join(' · ');
  }

  String _formatTitle(BuildContext context, VolumeEntry entry) {
    final entryType = volumeEntryTypeLabel(context, entry.entryType);
    final substance = entry.substanceText ?? '';

    if (entryType.isEmpty) {
      return substance;
    }

    if (substance.isEmpty) {
      return entryType;
    }

    return '$entryType: $substance';
  }

  @override
  Widget buildFieldWidget(BuildContext context) {
    final entries = _parseEntries();

    final cards = entries.map((entry) {
      final color = volumeEntryTypeColors[entry.entryType] ?? Colors.grey;

      return Card(
        color: color.withValues(alpha: 0.1),
        child: ListTile(
          title: Text(
              _formatTitle(context, entry),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(_formatCardSubtitle(entry)),
        ),
      );
    }).toList();

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: cards,
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}

class VolumeInFieldReadable extends VolumeFieldReadable {
  VolumeInFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required super.value,
  }) : super(volumeType: 'VolumeIn');

  @override
  List<String> getAvailableEntryTypes() => volumeInEntryTypes;
}

class VolumeOutFieldReadable extends VolumeFieldReadable {
  VolumeOutFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required super.value,
  }) : super(volumeType: 'VolumeOut');

  @override
  List<String> getAvailableEntryTypes() => volumeOutEntryTypes;
}