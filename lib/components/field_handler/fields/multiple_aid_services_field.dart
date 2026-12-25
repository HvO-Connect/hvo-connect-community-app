import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app/components/app_time_picker.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';

class MultipleAidServicesFieldTemplate extends TemplateField {
  List<String> options;

  MultipleAidServicesFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
  }) : super(type: 'MultipleAidServices');

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Name': name,
      'Type': type,
      'Mandatory': mandatory,
      'AbleToDeactivateMandatory': ableToDeactivateMandatory,
      'Options': options,
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    final Map<String, String> localizedFields = {
      "PatientName": AppLocalizations.of(context)!.aidServicesFieldPatientName,
      "Time": AppLocalizations.of(context)!.aidServicesFieldTime,
      "AidDescription": AppLocalizations.of(context)!.aidServicesFieldAidDescription,
    };
    final availableFields = localizedFields.keys.toList();

    return StatefulBuilder(
      builder: (context, setState) {
        final List<Map<String, String>> tempFields = options.isNotEmpty
            ? options.map((option) {
                return Map<String, String>.from(json.decode(option));
              }).toList()
            : availableFields.map((fieldKey) {
                return {
                  'Type': fieldKey,
                  'Name': localizedFields[fieldKey] ?? fieldKey,
                };
              }).toList();

        void updateSelectedFields() {
          options = tempFields.map((field) => json.encode(field)).toList();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldAidServicesInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldExtraInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.red,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ...tempFields.asMap().entries.map((entry) {
              final index = entry.key;
              final value = entry.value;
              final type = value['Type'] ?? '';

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizedFields[type] ?? type,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: ValueKey(type),
                      initialValue: value['Name'] ?? '',
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.protocolTemplateIndividualNameField,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (newName) {
                        tempFields[index]['Name'] = newName;
                        updateSelectedFields();
                      },
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class MultipleAidServicesFieldFillable extends FillableFieldWidget {
  List<String> options;
  List<String> value;

  MultipleAidServicesFieldFillable({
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
    return MultipleAidServicesFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class MultipleAidServicesFieldFillableWidget extends StatefulWidget {
  final MultipleAidServicesFieldFillable parent;
  final Function(String) onValueChange;

  const MultipleAidServicesFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<MultipleAidServicesFieldFillableWidget> createState() => _MultipleAidServicesFieldFillableWidgetState();
}

class _MultipleAidServicesFieldFillableWidgetState extends State<MultipleAidServicesFieldFillableWidget> {
  late List<Map<String, String>> _parsedEntries;

  @override
  void initState() {
    super.initState();
    _buildParsedEntriesFromParentValue();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(widget.parent.value.join("\u241EDELIM\u241E"));
    });
  }

  void _buildParsedEntriesFromParentValue() {
    _parsedEntries = widget.parent.value.map<Map<String, String>>((entry) {
      try {
        final decoded = json.decode(entry) as Map<String, dynamic>;
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      } catch (_) {
        return <String, String>{};
      }
    }).toList();
  }

  void _updateParentFromParsed() {
    widget.parent.value.clear();
    widget.parent.value.addAll(_parsedEntries.map((e) => json.encode(e)).toList());
    widget.onValueChange(widget.parent.value.join("\u241EDELIM\u241E"));
    setState(() {});
  }

  Future<void> _openEditDialog(BuildContext context, {int? index}) async {
    String initialPatient = '';
    String initialTime = '';
    String initialDesc = '';

    if (index != null && index >= 0 && index < _parsedEntries.length) {
      final decoded = _parsedEntries[index];
      initialPatient = decoded['PatientName'] ?? '';
      initialTime = decoded['Time'] ?? '';
      initialDesc = decoded['AidDescription'] ?? '';
    }

    final TextEditingController nameController = TextEditingController(text: initialPatient);
    final TextEditingController timeController = TextEditingController(text: initialTime);
    final TextEditingController descController = TextEditingController(text: initialDesc);

    TimeOfDay? initialTimeOfDay = LocalDateTimeCodec.decodeTime(initialTime);

    await showDialog(
      context: context,
      builder: (ctx) {
        return BaseDialog(
          title: AppLocalizations.of(context)!.aidServicesFieldAidDescription,
          content: StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              Future<void> pickTime() async {
                final picked = await showAppTimePicker(
                  dialogContext,
                  initialTime: initialTimeOfDay ?? TimeOfDay.now(),
                );
                if (picked != null) {
                  initialTimeOfDay = picked;
                  timeController.text = LocalDateTimeCodec.encodeTimeShort(picked.hour, picked.minute);
                  setDialogState(() {});
                }
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.aidServicesFieldPatientName,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          timeController.text.isEmpty
                              ? AppLocalizations.of(context)!.protocolFillableFieldTimeNoSelection
                              : LocalDateTimeCodec.displayTime(timeController.text),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () async {
                          await pickTime();
                        },
                        child: Text(AppLocalizations.of(context)!.protocolFillableFieldTimeSetButton),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.aidServicesFieldAidDescription,
                      border: const OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                ],
              );
            },
          ),
          onClose: () {
            Navigator.of(ctx).pop();
          },
          onSave: () {
            final newMap = {
              'PatientName': nameController.text.trim(),
              'Time': timeController.text.trim(),
              'AidDescription': descController.text,
            };

            if (index != null && index >= 0 && index < _parsedEntries.length) {
              _parsedEntries[index] = newMap.map((k, v) => MapEntry(k, v));
            } else {
              _parsedEntries.add(newMap.map((k, v) => MapEntry(k, v)));
            }

            _updateParentFromParsed();
            Navigator.of(context).pop();
          },
        );
      },
    );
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
            if (index >= 0 && index < _parsedEntries.length) {
              _parsedEntries.removeAt(index);
            }
            _updateParentFromParsed();
            Navigator.of(ctx).pop();
          },
          onCancel: () {
            Navigator.of(ctx).pop();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [];

    for (var i = 0; i < _parsedEntries.length; i++) {
      final entry = _parsedEntries[i];
      final patient = entry['PatientName'] ?? '';
      final time = entry['Time'] ?? '';
      final desc = entry['AidDescription'] ?? '';
      final bool incomplete = widget.parent.mandatory && (patient.isEmpty || time.isEmpty || desc.isEmpty);
      final textColor = Colors.black;

      children.add(
        Card(
          color: incomplete && !widget.parent.deactivateMandatory ? Colors.red.shade50 : Colors.blue.shade100,
          child: ListTile(
            title: Text(LocalDateTimeCodec.displayTime(time), style: TextStyle(color: textColor)),
            subtitle: Text(patient.isNotEmpty ? patient : '', style: TextStyle(color: textColor)),
            onTap: () async {
              await _openEditDialog(context, index: i);
            },
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.deepOrangeAccent),
              onPressed: () async {
                await _confirmDelete(context, i);
              },
            ),
          ),
        ),
      );
    }

    Widget addButton = InkWell(
      onTap: () async {
        await _openEditDialog(context);
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.blueGrey.shade200),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Icon(Icons.add, size: 36, color: Colors.blueGrey),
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

class MultipleAidServicesFieldReadable extends ReadableFieldWidget {
  final List<String> options;
  final List<String> value;

  MultipleAidServicesFieldReadable({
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
    final cards = value.map((raw) {
      String patient = '';
      String time = '';
      String desc = '';
      try {
        final decoded = json.decode(raw);
        if (decoded is Map<String, dynamic>) {
          patient = (decoded['PatientName'] ?? '').toString().trim();
          time = (decoded['Time'] ?? '').toString().trim();
          desc = (decoded['AidDescription'] ?? '').toString().trim();
        }
      } catch (_) {}

      final bool incomplete = (patient.isEmpty || time.isEmpty || desc.isEmpty);
      if (value.isEmpty || incomplete) {
        return const SizedBox.shrink();
      }
      final textColor = Colors.black;

      return Card(
        color: Colors.blueGrey.shade100,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (time.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  LocalDateTimeCodec.displayTime(time),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: textColor,
                  ),
                ),
              ],
              if (patient.isNotEmpty)
                Text(
                  patient,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: textColor,
                  ),
                ),
              if (desc.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  desc,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: textColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }).toList();

    final Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: cards,
    );

    return buildBaseFieldWidget(context, content);
  }
}
