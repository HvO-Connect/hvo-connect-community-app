import 'dart:convert';
import 'package:app/components/address_book/address_take_over_button.dart';
import 'package:app/components/app_logger.dart';
import 'package:app/components/app_time_picker.dart';
import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/src/secure_store.dart';
import 'package:app/components/divera_api.dart';
import 'package:provider/provider.dart';
import '../../notification_bar.dart';
import '../../notifier/online_status_notifier.dart';

class AlarmAutofillFieldTemplate extends TemplateField {
  List<String> options;

  AlarmAutofillFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
  }) : super(type: 'AlarmAutofill');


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
      'ID': AppLocalizations.of(context)!.alarmAutofillOptionId,
      'Meldetext': AppLocalizations.of(context)!.alarmAutofillOptionMessageText,
      'Stichwort': AppLocalizations.of(context)!.alarmAutofillOptionKeyword,
      'Alarmzeit': AppLocalizations.of(context)!.alarmAutofillOptionAlarmTime,
      'Adresse': AppLocalizations.of(context)!.alarmAutofillOptionAddress,
      'Patientenname': AppLocalizations.of(context)!.alarmAutofillOptionPatientName,
      'Fahrzeuge': AppLocalizations.of(context)!.alarmAutofillOptionVehicles,
    };

    final availableFields = localizedFields.keys.toList();

    return StatefulBuilder(
      builder: (context, setState) {
        List<Map<String, String>> tempFields = options.map((option) {
          return Map<String, String>.from(json.decode(option));
        }).toList();

        void updateSelectedFields() {
          options = tempFields.map((field) => json.encode(field)).toList();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldAlarmAutofillInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.start,
            ),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldExtraInfoAlarmAutofill,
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
              final controller = TextEditingController(text: value['Name'] ?? '');

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: value['Type']?.isEmpty ?? true ? null : value['Type'],
                            decoration: InputDecoration(
                              labelText:
                                  '${AppLocalizations.of(context)!.protocolTemplateFieldsOption} ${index + 1}',
                              border: const OutlineInputBorder(),
                            ),
                            items: availableFields
                                .where((field) => !tempFields
                                    .map((e) => e['Type'])
                                    .contains(field) ||
                                    field == value['Type'])
                                .map((field) {
                              return DropdownMenuItem(
                                value: field,
                                child: Text(localizedFields[field] ?? field),
                              );
                            }).toList(),
                            onChanged: (newValue) {
                              if (newValue != null) {
                                setState(() {
                                  tempFields[index]['Type'] = newValue;
                                  tempFields[index]['Name'] =
                                      localizedFields[newValue] ?? newValue;
                                  controller.text =
                                      localizedFields[newValue] ?? newValue;
                                  updateSelectedFields();
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            setState(() {
                              tempFields.removeAt(index);
                              updateSelectedFields();
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (value['Type']?.isNotEmpty ?? false)
                      TextFormField(
                        controller: controller,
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
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                if (tempFields.length < availableFields.length) {
                  setState(() {
                    tempFields.add({'Name': '', 'Type': ''});
                    updateSelectedFields();
                  });
                }
              },
              child: Text(AppLocalizations.of(context)!.protocolTemplateFieldsAddOptions),
            ),
          ],
        );
      },
    );
  }
}

class AlarmAutofillFieldFillable extends FillableFieldWidget {
  List<String> options;
  List<String> value;

  AlarmAutofillFieldFillable({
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
    return AlarmAutofillFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class AlarmAutofillFieldFillableWidget extends StatefulWidget {
  final AlarmAutofillFieldFillable parent;
  final Function(String) onValueChange;

  const AlarmAutofillFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<AlarmAutofillFieldFillableWidget> createState() =>
      _AlarmAutofillFieldFillableWidgetState();
}

class _AlarmAutofillFieldFillableWidgetState
    extends State<AlarmAutofillFieldFillableWidget> {
  late List<Map<String, String>> _parsedOptions;
  final Map<int, TextEditingController> _controllers = {};
  bool _showDiveraImport = false;
  bool _isImportingFromDivera = false;
  String _diveraAccessKey = '';

  DateTime? _parseAlarmTime(String value) {
    final parsed = LocalDateTimeCodec.decodeDateTime(value);
    if (parsed == null && value.trim().isNotEmpty) {
      AppLogger.w('Alarmzeit konnte nicht geparst werden: "$value"');
      AppLogger.w('Alarmzeit codeUnits: ${value.codeUnits}');
    }
    return parsed;
  }

  String _formatAlarmTime(DateTime value) => LocalDateTimeCodec.formatDateTime(value);

  void _setAlarmTimeValue(String fieldType, DateTime newValue) {
    _updateValue(fieldType, LocalDateTimeCodec.encodeDateTime(newValue));
  }

  @override
  void initState() {
    super.initState();
    initializeValueFromOptions();
    buildParsedOptionsFromParentValue();
    checkDiveraKeyAvailability();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(widget.parent.value.join("\u241EDELIM\u241E"));
    });
  }

  Future<void> checkDiveraKeyAvailability() async {
    try {
      final isOnline = context.read<OnlineStatusNotifier>().isOnline;

      final diveraKey = await SecureStore.read(key: 'diveraKey');
      if (diveraKey != null && diveraKey.trim().isNotEmpty) {
        setState(() {
          _diveraAccessKey = diveraKey;
          _showDiveraImport = isOnline;
        });
      }
    } catch (e) {
      AppLogger.e('Fehler beim Prüfen des Divera-Keys: $e');
    }
  }

  void initializeValueFromOptions() {
    final Map<String, Map<String, dynamic>> existingByType = {
      for (var entry in widget.parent.value)
        if (entry
            .trim()
            .isNotEmpty)
          json.decode(entry)['Type']: json.decode(entry),
    };

    final updatedList = <String>[];

    for (final optionJson in widget.parent.options) {
      final option = json.decode(optionJson);
      final String type = option['Type'];
      final String name = option['Name'];

      final existing = existingByType[type];

      if (existing == null ||
          (existing['Value'] == null ||
              existing['Value']
                  .toString()
                  .trim()
                  .isEmpty)) {
        updatedList.add(json.encode({
          'Name': name,
          'Type': type,
          'Value': '',
        }));
      } else {
        updatedList.add(json.encode(existing));
      }
    }

    widget.parent.value = updatedList;
  }

  void buildParsedOptionsFromParentValue() {
    _parsedOptions = widget.parent.value.map<Map<String, String>>((entry) {
      try {
        final decoded = json.decode(entry) as Map<String, dynamic>;
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      } catch (_) {
        return <String, String>{};
      }
    }).toList();
  }

  void _updateValue(String fieldType, String newValue) {
    for (var option in _parsedOptions) {
      if (option['Type'] == fieldType) {
        option['Value'] = newValue;
      }
    }
    widget.parent.value.clear();
    widget.parent.value
        .addAll(_parsedOptions.map((opt) => json.encode(opt)).toList());

    widget.onValueChange(widget.parent.value.join("\u241EDELIM\u241E"));

    setState(() {});
  }

  String getCurrentAlarmId() {
    for (var option in _parsedOptions) {
      if (option['Type'] == 'ID') {
        return option['Value']?.trim() ?? '';
      }
    }
    return '';
  }

  Future<void> importFromDivera() async {
    final alarmId = getCurrentAlarmId();
    if (alarmId.isEmpty) {
      ErrorNotification(
        AppLocalizations.of(context)!.diveraImportNoIdError,
        Icons.error_outline,
      ).show(context);
      return;
    }

    setState(() {
      _isImportingFromDivera = true;
    });

    try {
      final diveraApi = DiveraApi();
      final alarmData = await diveraApi.fetchAlarmDetails(
        context: context,
        alarmId: alarmId,
        accessKey: _diveraAccessKey,
      );

      if (alarmData == null) {
        if (!mounted) return;
        ErrorNotification(
          AppLocalizations.of(context)!.diveraImportError,
          Icons.error_outline,
        ).show(context);
        return;
      }

      final parsedData = diveraApi.parseAlarmData(alarmData);

      for (var option in _parsedOptions) {
        final fieldType = option['Type'];
        if (fieldType != null && parsedData.containsKey(fieldType)) {
          var newValue = parsedData[fieldType] ?? '';

          if (newValue.isNotEmpty) {
            option['Value'] = newValue;

            final index = _parsedOptions.indexOf(option);
            if (_controllers.containsKey(index)) {
              _controllers[index]!.text = newValue;
            }
          }
        }
      }

      widget.parent.value.clear();
      widget.parent.value.addAll(_parsedOptions.map((opt) => json.encode(opt)).toList());
      widget.onValueChange(widget.parent.value.join("\u241EDELIM\u241E"));

      if (!mounted) return;
      setState(() {});
      SuccessNotification(
        AppLocalizations.of(context)!.diveraImportSuccess,
      ).show(context);
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(
        AppLocalizations.of(context)!.diveraImportError,
        Icons.error_outline,
      ).show(context);
    } finally {
      if (mounted) {
        setState(() => _isImportingFromDivera = false);
      }
    }
  }

  // Index of the address part, null when the template has none.
  int? get _addressOptionIndex {
    final index = _parsedOptions.indexWhere((option) => option['Type'] == 'Adresse');
    return index < 0 ? null : index;
  }

  void _setAddress(int index, String line) {
    _controllers[index]?.text = line;
    _updateValue('Adresse', line);
  }

  // Compact text buttons for the header.
  // Divera is only offered when the template has an alarm ID.
  Widget? _textActions(BuildContext context) {
    final addressIndex = _addressOptionIndex;
    final showDivera = _showDiveraImport && _parsedOptions.any((option) => option['Type'] == 'ID');
    if (addressIndex == null && !showDivera) return null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (addressIndex != null)
          AddressTakeOverButton(
            fieldId: widget.parent.id,
            onPicked: (address) => _setAddress(addressIndex, address.oneLine),
          ),
        if (showDivera)
          TextButton.icon(
            onPressed: _isImportingFromDivera ? null : importFromDivera,
            icon: _isImportingFromDivera
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.cloud_download),
            label: Text(AppLocalizations.of(context)!.diveraImportButton),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final fieldContent = Column(
      children: [
        ..._parsedOptions
          .asMap()
          .entries
          .map((entry) {
        final index = entry.key;
        final field = entry.value;

        final fieldType = field['Type'] ?? '';
        final fieldName = field['Name'] ?? '';
        final rawValue = field['Value'] ?? '';

        if (fieldType == 'Alarmzeit') {
          final parsed = _parseAlarmTime(rawValue);

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 0.0),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          fieldName.isNotEmpty ? fieldName : fieldType,
                          style: Theme
                              .of(context)
                              .textTheme
                              .titleMedium,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          parsed == null
                              ? AppLocalizations.of(context)!
                              .protocolFillableFieldDatePlaceholder
                              : _formatAlarmTime(parsed),
                          style: Theme
                              .of(context)
                              .textTheme
                              .bodyLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          final selectedDate = await showDatePicker(
                            context: context,
                            initialDate: parsed ?? DateTime.now(),
                            firstDate: DateTime(1900),
                            lastDate: DateTime(2100),
                          );

                          if (selectedDate != null) {
                            final time = parsed != null
                                ? TimeOfDay.fromDateTime(parsed)
                                : TimeOfDay.now();
                            final combined = DateTime(
                              selectedDate.year,
                              selectedDate.month,
                              selectedDate.day,
                              time.hour,
                              time.minute,
                            );
                            _setAlarmTimeValue(fieldType, combined);
                            setState(() {});
                          }
                        },
                        child: Text(AppLocalizations.of(context)!
                            .protocolFillableFieldDateSetButton),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        onPressed: () async {
                          final timeOfDay = await showAppTimePicker(
                            context,
                            initialTime: parsed != null
                                ? TimeOfDay.fromDateTime(parsed)
                                : TimeOfDay.now(),
                          );

                          if (timeOfDay != null) {
                            final baseDate = parsed ?? DateTime.now();
                            final combined = DateTime(
                              baseDate.year,
                              baseDate.month,
                              baseDate.day,
                              timeOfDay.hour,
                              timeOfDay.minute,
                            );
                            _setAlarmTimeValue(fieldType, combined);
                            setState(() {});
                          }
                        },
                        child: Text(AppLocalizations.of(context)!
                            .protocolFillableFieldTimeSetButton),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        if (fieldType == 'Fahrzeuge') {
          final vehicles = rawValue.isEmpty
              ? <String>[]
              : rawValue.split(', ')
                  .map((v) => v.trim())
                  .where((v) => v.isNotEmpty)
                  .toList();
          final vehicleController = TextEditingController();

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 0.0),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fieldName.isNotEmpty ? fieldName : fieldType,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    vehicles.isEmpty
                        ? AppLocalizations.of(context)!.protocolFillableMultiSelectPlaceholder
                        : vehicles.join(', '),
                    style: Theme.of(context).textTheme.bodyLarge,
                    softWrap: true,
                    overflow: TextOverflow.visible,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: vehicleController,
                          decoration: InputDecoration(
                            border: const OutlineInputBorder(),
                            hintText: AppLocalizations.of(context)!
                                .protocolFillableFieldInput,
                          ),
                          onFieldSubmitted: (value) {
                            final trimmed = value.trim();
                            if (trimmed.isNotEmpty) {
                              vehicles.add(trimmed);
                              _updateValue(fieldType, vehicles.join(', '));
                              vehicleController.clear();
                              setState(() {});
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          final trimmed = vehicleController.text.trim();
                          if (trimmed.isNotEmpty) {
                            vehicles.add(trimmed);
                            _updateValue(fieldType, vehicles.join(', '));
                            vehicleController.clear();
                            setState(() {});
                          }
                        },
                        child: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        final controller = _controllers.putIfAbsent(index, () {
          return TextEditingController(text: rawValue);
        });
        if (!controller.selection.isValid && controller.text != rawValue) {
          controller.text = rawValue;
        }

        final bool isMultiline = fieldType == 'Adresse' ||
            fieldType == 'Meldetext';

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 0.0),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fieldName.isNotEmpty ? fieldName : fieldType,
                  style: Theme
                      .of(context)
                      .textTheme
                      .titleMedium,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: controller,
                  maxLines: isMultiline ? null : 1,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    hintText: AppLocalizations.of(context)!
                        .protocolFillableFieldInput,
                  ),
                  onChanged: (value) => _updateValue(fieldType, value),
                ),
              ],
            ),
          ),
        );
      }),
      ],
    );

    return widget.parent.buildBaseFieldWidget(context, fieldContent, textAction: _textActions(context));
  }
}
