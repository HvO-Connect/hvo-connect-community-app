import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:intl/intl.dart';

import '../widgets/readable_field_widget.dart';

class PersonalDataFieldTemplate extends TemplateField {
  List<String> options;

  PersonalDataFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [
      "{\"Name\":\"\",\"Type\":\"Firstname\"}",
      "{\"Name\":\"\",\"Type\":\"Lastname\"}",
      "{\"Name\":\"\",\"Type\":\"Birthday\"}"
    ],
  }) : super(
    type: 'Personaldata',
  );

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
    return StatefulBuilder(
      builder: (context, setState) {
        options = options.map((option) {
          Map<String, String> optionMap = Map<String, String>.from(json.decode(option));
          switch (optionMap['Type']) {
            case 'Firstname':
              optionMap['Name'] = (optionMap['Name']?.isEmpty ?? true
                  ? AppLocalizations.of(context)!.protocolTemplateFieldsFirstname
                  : optionMap['Name'])!;
              break;
            case 'Lastname':
              optionMap['Name'] = (optionMap['Name']?.isEmpty ?? true
                  ? AppLocalizations.of(context)!.protocolTemplateFieldsLastname
                  : optionMap['Name'])!;
              break;
            case 'Birthday':
              optionMap['Name'] = (optionMap['Name']?.isEmpty ?? true
                  ? AppLocalizations.of(context)!.protocolTemplateFieldsBirthday
                  : optionMap['Name'])!;
              break;
            default:
              break;
          }
          return json.encode(optionMap);
        }).toList();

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
              AppLocalizations.of(context)!.protocolTemplateFieldsPersonalData,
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
            ..._buildPersonalDataFields(context, tempFields, setState, updateSelectedFields),
          ],
        );
      },
    );
  }


  List<Widget> _buildPersonalDataFields(
      BuildContext context,
      List<Map<String, String>> tempFields,
      StateSetter setState,
      VoidCallback updateSelectedFields) {
    return tempFields.asMap().entries.map((entry) {
      final index = entry.key;
      final value = entry.value;

      String fieldLabel;
      switch (value['Type']) {
        case 'Firstname':
          fieldLabel = AppLocalizations.of(context)!.protocolTemplateFieldsFirstname;
          break;
        case 'Lastname':
          fieldLabel = AppLocalizations.of(context)!.protocolTemplateFieldsLastname;
          break;
        case 'Birthday':
          fieldLabel = AppLocalizations.of(context)!.protocolTemplateFieldsBirthday;
          break;
        default:
          fieldLabel = value['Type'] ?? '';
      }

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              fieldLabel,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            TextFormField(
              initialValue: value['Name'],
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.protocolTemplateIndividualNameField,
                border: const OutlineInputBorder(),
              ),
              onChanged: (newName) {
                tempFields[index]['Name'] = newName.isNotEmpty ? newName : fieldLabel;
                  updateSelectedFields();
              },
            ),
          ],
        ),
      );
    }).toList();
  }
}

class PersonalDataFieldFillable extends FillableFieldWidget {
  final List<String> options;
  List<String> value;

  PersonalDataFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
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
    return PersonalDataFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class PersonalDataFieldFillableWidget extends StatefulWidget {
  final PersonalDataFieldFillable parent;
  final Function(String) onValueChange;

  const PersonalDataFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<PersonalDataFieldFillableWidget> createState() => _PersonalDataFieldFillableWidgetState();
}

class _PersonalDataFieldFillableWidgetState extends State<PersonalDataFieldFillableWidget> {
  static const String safeDelimiter = "\u241EDELIM\u241E";
  late List<Map<String, String>> parsedOptions;
  late Map<String, TextEditingController> controllers;
  final DateFormat readableDateFormat = DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();
    _initializeValueFromOptions();
    _parseOptions();
    _initializeControllers();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(widget.parent.value.join(safeDelimiter));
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

      // Nur hinzufügen oder überschreiben, wenn leer oder gar nicht vorhanden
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

  void _parseOptions() {
    parsedOptions = widget.parent.options.map((option) {
      final Map<String, String> decoded = Map<String, String>.from(json.decode(option));

      final matchingValue = widget.parent.value.firstWhere(
            (v) {
          if (v.trim().isEmpty) return false;
          try {
            final parsed = json.decode(v);
            return parsed['Type'] == decoded['Type'];
          } catch (_) {
            return false;
          }
        },
        orElse: () => "",
      );

      if (matchingValue.isNotEmpty) {
        try {
          decoded['Value'] = json.decode(matchingValue)['Value'] ?? '';
        } catch (_) {
          decoded['Value'] = '';
        }
      } else if (!decoded.containsKey('Value')) {
        decoded['Value'] = '';
      }

      return decoded;
    }).toList();
  }

  void _initializeControllers() {
    controllers = {
      for (var option in parsedOptions)
        option['Type']!: TextEditingController(text: option['Value'] ?? ''),
    };
  }

  @override
  void dispose() {
    for (var controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void updateValue(String key, String newValue) {
    for (var option in parsedOptions) {
      if (option['Type'] == key) {
        option['Value'] = newValue;
      }
    }
    setState(() {
      widget.parent.value = parsedOptions.map((option) => json.encode(option)).toList();
    });
    widget.onValueChange(widget.parent.value.join(safeDelimiter));
  }

  @override
  Widget build(BuildContext context) {
    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parsedOptions.asMap().entries.map((entry) {
        final field = entry.value;
        final fieldType = field['Type'] ?? '';
        final fieldName = field['Name'] ?? '';

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (fieldType == 'Birthday')
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        field['Value']?.isEmpty ?? true
                            ? '$fieldName ${AppLocalizations.of(context)!.protocolFillableFieldBirthdatePlaceholder}'
                            : readableDateFormat.format(DateTime.parse(field['Value']!)),
                        style: Theme.of(context).textTheme.bodyLarge,
                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        final selectedDate = await showDatePicker(
                          context: context,
                          initialDate: field['Value']?.isNotEmpty == true
                              ? DateTime.parse(field['Value']!)
                              : DateTime.now(),
                          firstDate: DateTime(1900),
                          lastDate: DateTime(2100),
                        );

                        if (selectedDate != null) {
                          updateValue(
                            fieldType,
                            selectedDate.toIso8601String().split('T').first,
                          );
                        }
                      },
                      child: Text(AppLocalizations.of(context)!.protocolFillableFieldSetButton),
                    ),
                  ],
                )
              else
                TextFormField(
                  controller: controllers[fieldType],
                  decoration: InputDecoration(
                    labelText: fieldName,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (newValue) {
                    updateValue(fieldType, newValue.trim());
                  },
                ),
            ],
          ),
        );
      }).toList(),
    );

    return widget.parent.buildBaseFieldWidget(context, fieldContent);
  }
}

class PersonalDataFieldReadable extends ReadableFieldWidget {
  final List<String> options;
  final List<String> value;

  PersonalDataFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required this.options,
    required this.value,
  });

  @override
  Widget buildFieldWidget(BuildContext context) {
    final DateFormat readableDateFormat = DateFormat('yyyy-MM-dd');

    if (value.isEmpty || (value.length == 1 && value.first.isEmpty)) {
      return buildBaseFieldWidget(
        context,
        Text(
          value[0],
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    final List<Map<String, String>> parsedOptions = value.map((v) {
      final Map<String, String> decoded = Map<String, String>.from(json.decode(v));
      return {
        'Name': decoded['Name'] ?? '',
        'Value': decoded['Type'] == 'Birthday' && (decoded['Value']?.isNotEmpty ?? false)
            ? readableDateFormat.format(DateTime.parse(decoded['Value']!))
            : decoded['Value'] ?? '',
      };
    }).toList();

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parsedOptions.map((field) {
        final fieldName = field['Name']!;
        final fieldValue = field['Value']!;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  fieldName,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  fieldValue,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: fieldValue.isEmpty ? Colors.grey[600] : null,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );

    return buildBaseFieldWidget(context, fieldContent);
  }

}


/*
class PersonalDataFieldFillable extends FillableFieldWidget {
  List<String> options;
  List<String> value;

  PersonalDataFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    required this.options,
    required this.value,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Value': value.isNotEmpty ? [value] : [],
      'DeactivateMandatory': deactivateMandatory,
    };
  }

  @override
  Widget buildFieldWidget(BuildContext context, Function(String) onValueChange) {
    const String safeDelimiter = "\u241EDELIM\u241E";
    final DateFormat readableDateFormat = DateFormat('yyyy-MM-dd');

    List<Map<String, String>> parsedOptions = options.map((option) {
      final Map<String, String> decoded = Map<String, String>.from(json.decode(option));

      final matchingValue = value.firstWhere(
            (v) => json.decode(v)['Type'] == decoded['Type'],
        orElse: () => "",
      );

      if (matchingValue != "") {
        decoded['Value'] = json.decode(matchingValue)['Value'] ?? '';
      } else if (!decoded.containsKey('Value')) {
        decoded['Value'] = '';
      }

      return decoded;
    }).toList();

    final Map<String, TextEditingController> controllers = {
      for (var option in parsedOptions)
        option['Type']!: TextEditingController(text: option['Value'] ?? ''),
    };

    return StatefulBuilder(
      builder: (context, setState) {
        void updateValue(String key, String newValue) {
            for (var option in parsedOptions) {
              if (option['Type'] == key) {
                option['Value'] = newValue;
              }
            }
            value = parsedOptions.map((option) => json.encode(option)).toList();
            onValueChange(value.join(safeDelimiter));
        }

        final fieldContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: parsedOptions.asMap().entries.map((entry) {
            final field = entry.value;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (field['Type'] == 'Birthday')
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            field['Value']?.isEmpty ?? true
                                ? '${field['Name']!} ${AppLocalizations.of(context)!.protocolFillableFieldBirthdatePlaceholder}'
                                : readableDateFormat
                                    .format(DateTime.parse(field['Value']!)),
                            style: Theme.of(context).textTheme.bodyLarge,
                            softWrap: true,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            final selectedDate = await showDatePicker(
                              context: context,
                              initialDate: field['Value']?.isNotEmpty ?? false
                                  ? DateTime.parse(field['Value']!)
                                  : DateTime.now(),
                              firstDate: DateTime(1900),
                              lastDate: DateTime(2100),
                            );

                            if (selectedDate != null) {
                              setState(() {
                                updateValue(
                                    field['Type']!,
                                    selectedDate
                                        .toIso8601String()
                                        .split('T')
                                        .first);
                              });
                            }
                          },
                          child: Text(AppLocalizations.of(context)!
                              .protocolFillableFieldSetButton),
                        ),
                      ],
                    ),
                  if (field['Type'] != 'Birthday')
                    TextFormField(
                      controller: controllers[field['Type']!],
                      decoration: InputDecoration(
                        labelText: field['Name'] ?? '',
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (newValue) {
                        updateValue(field['Type']!, newValue.trim());
                      },
                    ),
                ],
              ),
            );
          }).toList(),
        );

        return buildBaseFieldWidget(context, fieldContent);
      },
    );
  }
}
*/