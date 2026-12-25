import 'dart:io' show Platform;
import 'dart:convert';
import 'package:app/components/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/regex_loader.dart';
import 'package:app/components/regex_selector.dart';
import 'package:app/components/upper_case_text_formatter.dart';

import '../../measurements_ml_pipeline.dart';

class MeasurementFieldTemplate extends TemplateField {
  List<String> options;

  MeasurementFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
  }) : super(type: 'Measurement');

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
      "Heartrate": AppLocalizations.of(context)!.measurementFieldHeartRate,
      "Puls": AppLocalizations.of(context)!.measurementFieldPulse,
      "SPO2": AppLocalizations.of(context)!.measurementFieldSpo2,
      "Temperature": AppLocalizations.of(context)!.measurementFieldTemperature,
      "NIBP": AppLocalizations.of(context)!.measurementFieldNIBP,
      "IBP": AppLocalizations.of(context)!.measurementFieldIBP,
      "SPCO": AppLocalizations.of(context)!.measurementFieldSPCO,
      "etCO2": AppLocalizations.of(context)!.measurementFieldETCO2,
      "BZ": AppLocalizations.of(context)!.measurementFieldBZ,
      "AF": AppLocalizations.of(context)!.measurementFieldAF,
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
              AppLocalizations.of(context)!.protocolTemplateFieldMeasurementsInfo,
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
                                child: Text(localizedFields[field]!),
                              );
                            }).toList(),
                            onChanged: (newValue) {
                              if (newValue != null) {
                                setState(() {
                                  tempFields[index]['Type'] = newValue;
                                  tempFields[index]['Name'] =
                                      localizedFields[newValue] ?? '';
                                  controller.text =
                                      localizedFields[newValue] ?? '';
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

class MeasurementFieldFillable extends FillableFieldWidget {
  List<String> options;
  List<String> value;
  bool isLoading = true;
  Map<String, String> regexMap = {};

  MeasurementFieldFillable({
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
    return MeasurementFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class MeasurementFieldFillableWidget extends StatefulWidget {
  final MeasurementFieldFillable parent;
  final Function(String) onValueChange;

  const MeasurementFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<MeasurementFieldFillableWidget> createState() =>
      _MeasurementFieldFillableWidgetState();
}

class _MeasurementFieldFillableWidgetState
    extends State<MeasurementFieldFillableWidget> {
  late List<Map<String, String>> _parsedOptions;

  final Map<int, TextEditingController> _controllers = {};
  final Map<int, FocusNode> _focusNodes = {};
  final Map<int, String?> _errorMessages = {};
  bool _isLoading = true;
  bool _scanning = false;
  Map<String, String> _regexMap = {};

  @override
  void initState() {
    super.initState();
    _initializeValueFromOptions();
    _buildParsedOptionsFromParentValue();
    _loadRegexes();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(widget.parent.value.join("\u241EDELIM\u241E"));
    });
  }

  void _initializeValueFromOptions() {
    final Map<String, Map<String, dynamic>> existingByType = {
      for (var entry in widget.parent.value)
        if (entry.trim().isNotEmpty)
          json.decode(entry)['Type']: json.decode(entry),
    };

    final updatedList = <String>[];

    for (final optionJson in widget.parent.options) {
      final option = json.decode(optionJson);
      final String type = option['Type'];
      final String name = option['Name'];

      final existing = existingByType[type];

      if (existing == null || (existing['Value'] == null || existing['Value'].toString().trim().isEmpty)) {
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

  void _buildParsedOptionsFromParentValue() {
    _parsedOptions = widget.parent.value.map<Map<String, String>>((entry) {
      try {
        final decoded = json.decode(entry) as Map<String, dynamic>;
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      } catch (_) {
        return <String, String>{};
      }
    }).toList();
  }


  Future<void> _loadRegexes() async {
    final loader = RegexLoader();
    _regexMap = await loader.getAllRegexes();
    _regexMap.forEach((key, value) {
      AppLogger.d('Loaded regex for type $key: $value');
    });
    setState(() {
      _isLoading = false;
    });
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

  String? _validateRegex(String inputValue, String fieldType) {
    if (inputValue.isEmpty){
      return null;
    }

    final regexString = _regexMap[fieldType] ?? '';
    if (regexString.isNotEmpty) {
      final regExp = RegExp(regexString);
      if (!regExp.hasMatch(inputValue)) {
        return AppLocalizations.of(context)!.protocolRegexNotMatchedError;
      }
    }
    return null;
  }

  Future<void> _handlePipelineResult(String type, List<String> values, String displayName,) async {
    if (values.length == 1) {
      _updateValue(type, values.first);
    } else {
      String selected = values.first;

      final chosen = await showDialog<String>(
        context: context,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: Text(AppLocalizations.of(context)!.pickVitalString),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        displayName,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 18,
                          color: Colors.blueGrey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...values.map((value) {
                        return RadioListTile<String>(
                          title: Text(value),
                          value: value,
                          // ignore: deprecated_member_use
                          groupValue: selected,
                          // ignore: deprecated_member_use
                          onChanged: (val) => setState(() => selected = val!),
                        );
                      }),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(AppLocalizations.of(context)!.cancel),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(selected),
                    child: Text(AppLocalizations.of(context)!.pickString),
                  ),
                ],
              );
            },
          );
        },
      );

      if (chosen != null) {
        _updateValue(type, chosen);
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final fieldContent = Card(
        margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 0.0),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          children: _parsedOptions.asMap().entries.map((entry) {
        if (_isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        final index = entry.key;
        final field = entry.value;

        final fieldType = field['Type'] ?? '';
        final fieldName = field['Name'] ?? '';
        final rawValue = field['Value'] ?? '';

        final controller = _controllers.putIfAbsent(index, () {
          return TextEditingController(text: rawValue);
        });
        if (!controller.selection.isValid && controller.text != rawValue) {
          controller.text = rawValue;
        }

        final focusNode = _focusNodes.putIfAbsent(index, () {
          final fn = FocusNode();
          fn.addListener(() {
            if (!fn.hasFocus) {
              final error = _validateRegex(controller.text, fieldType);
              _errorMessages[index] = error;
              if (error == null) {
                _updateValue(fieldType, controller.text.trim());
              }
              setState(() {});
            }
          });
          return fn;
        });

        final bool isTemperature = (fieldType == 'BZ');

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 0.0),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          child:  Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    fieldName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (isTemperature) ...[
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      foregroundColor: Color(0xff00e9ff),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      controller.text = 'LOW';
                      _updateValue(fieldType, 'LOW');
                      setState(() {});
                    },
                    child: const Text('LO', style: TextStyle(fontSize: 20)),
                  ),
                  const SizedBox(width: 4),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      foregroundColor: Colors.red,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      controller.text = 'HIGH';
                      _updateValue(fieldType, 'HIGH');
                      setState(() {});
                    },
                    child: const Text('HI', style: TextStyle(fontSize: 20)),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: TextFormField(
                    controller: controller,
                    focusNode: focusNode,
                    keyboardType: RegexSelector.keyboardTypeForRegex(_regexMap[fieldType] ?? ''),
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: const [UpperCaseTextFormatter()],
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      hintText: AppLocalizations.of(context)!.protocolFillableFieldInput,
                      errorText: _errorMessages[index],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),

    ),
    );

    return widget.parent.buildBaseFieldWidget(
      context,
      fieldContent,
      action: !kIsWeb && Platform.isAndroid
          ? FieldHeaderAction(
              label: AppLocalizations.of(context)!.measurementsMlPipeline,
              icon: Icons.camera_alt,
              onPressed: _scan,
              busy: _scanning,
            )
          : null,
    );
  }

  Future<void> _scan() async {
    const pipeline = MeasurementsMlPipeline();
    final source = await pipeline.askImageSource(context);
    if (source == null || !mounted) return;
    setState(() => _scanning = true);
    final results = await pipeline.run(context, source);
    if (!mounted) return;
    setState(() => _scanning = false);
    results?.forEach((key, values) {
      final matchingField = _parsedOptions.firstWhere(
        (e) => (e['Type'] ?? '').toLowerCase() == key.toLowerCase(),
        orElse: () => <String, String>{},
      );
      final visibleName = matchingField['Name'] ?? key;
      _handlePipelineResult(key, values, visibleName);
    });
  }
}

