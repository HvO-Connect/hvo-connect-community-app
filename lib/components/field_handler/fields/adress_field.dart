import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'dart:convert';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:country_picker/country_picker.dart';

class AddressFieldTemplate extends TemplateField {
  List<String> options;

  AddressFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [
      "{\"Name\":\"\",\"Type\":\"Street\"}",
      "{\"Name\":\"\",\"Type\":\"house number\"}",
      "{\"Name\":\"\",\"Type\":\"City\"}",
      "{\"Name\":\"\",\"Type\":\"ZipCode\"}",
      "{\"Name\":\"\",\"Type\":\"Country\"}"
    ],
  }) : super(
    type: 'Address',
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
            case 'Street':
              optionMap['Name'] = (optionMap['Name']?.isEmpty ?? true
                  ? AppLocalizations.of(context)!.protocolTemplateFieldsStreet
                  : optionMap['Name'])!;
              break;
            case 'house number':
              optionMap['Name'] = (optionMap['Name']?.isEmpty ?? true
                  ? AppLocalizations.of(context)!.protocolTemplateFieldsNumber
                  : optionMap['Name'])!;
              break;
            case 'City':
              optionMap['Name'] = (optionMap['Name']?.isEmpty ?? true
                  ? AppLocalizations.of(context)!.protocolTemplateFieldsCity
                  : optionMap['Name'])!;
              break;
            case 'ZipCode':
              optionMap['Name'] = (optionMap['Name']?.isEmpty ?? true
                  ? AppLocalizations.of(context)!.protocolTemplateFieldsZipCode
                  : optionMap['Name'])!;
              break;
            case 'Country':
              optionMap['Name'] = (optionMap['Name']?.isEmpty ?? true
                  ? AppLocalizations.of(context)!.protocolTemplateFieldsCountry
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
              AppLocalizations.of(context)!.protocolTemplateFieldAdressInfo,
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
            ..._buildAddressFields(context, tempFields, setState, updateSelectedFields),
          ],
        );
      },
    );
  }

  List<Widget> _buildAddressFields(
      BuildContext context,
      List<Map<String, String>> tempFields,
      StateSetter setState,
      VoidCallback updateSelectedFields) {
    return tempFields.asMap().entries.map((entry) {
      final index = entry.key;
      final value = entry.value;

      String fieldLabel;
      switch (value['Type']) {
        case 'Street':
          fieldLabel = AppLocalizations.of(context)!.protocolTemplateFieldsStreet;
          break;
        case 'house number':
          fieldLabel = AppLocalizations.of(context)!.protocolTemplateFieldsNumber;
          break;
        case 'City':
          fieldLabel = AppLocalizations.of(context)!.protocolTemplateFieldsCity;
          break;
        case 'ZipCode':
          fieldLabel = AppLocalizations.of(context)!.protocolTemplateFieldsZipCode;
          break;
        case 'Country':
          fieldLabel = AppLocalizations.of(context)!.protocolTemplateFieldsCountry;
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

class AddressFieldFillable extends FillableFieldWidget {
  final List<String> options;
  List<String> value;

  AddressFieldFillable({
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
    return AddressFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class AddressFieldFillableWidget extends StatefulWidget {
  final AddressFieldFillable parent;
  final Function(String) onValueChange;

  const AddressFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<AddressFieldFillableWidget> createState() => _AddressFieldFillableWidgetState();
}

class _AddressFieldFillableWidgetState extends State<AddressFieldFillableWidget> {
  static const String safeDelimiter = "\u241EDELIM\u241E";
  late List<Map<String, String>> parsedOptions;
  late Map<String, TextEditingController> controllers;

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
            final decodedValue = json.decode(v);
            return decodedValue['Type'] == decoded['Type'];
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

        if (field['Type'] == 'Country') {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    field['Value']?.isEmpty ?? true
                        ? '${field['Name']} ${AppLocalizations.of(context)!.protocolFillableFieldCountryPlaceholder}'
                        : field['Value']!,
                    style: Theme.of(context).textTheme.bodyLarge,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    showCountryPicker(
                      context: context,
                      showPhoneCode: false,
                      onSelect: (Country country) {
                        setState(() {
                          updateValue(field['Type']!, country.name);
                        });
                      },
                    );
                  },
                  child: Text(AppLocalizations.of(context)!.protocolFillableFieldSetButton),
                ),
              ],
            ),
          );
        } else {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: controllers[field['Type']!],
                  decoration: InputDecoration(
                    labelText: field['Name'],
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (newValue) {
                    updateValue(field['Type']!, newValue.trim());
                  },
                ),
              ],
            ),
          );
        }
      }).toList(),
    );

    return widget.parent.buildBaseFieldWidget(context, fieldContent);
  }
}



/*
class AddressFieldFillable extends FillableFieldWidget {
  List<String> options;
  List<String> value;

  AddressFieldFillable({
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
  Widget buildFieldWidget(BuildContext context, Function(String) onValueChange) {
    const String safeDelimiter = "\u241EDELIM\u241E";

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

            if (field['Type'] == 'Country') {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        field['Value']?.isEmpty ?? true
                            ? '${field['Name']} ${AppLocalizations.of(context)!.protocolFillableFieldCountryPlaceholder}'
                            : field['Value']!,
                        style: Theme.of(context).textTheme.bodyLarge,
                        overflow: TextOverflow.ellipsis,
                        softWrap: true,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        showCountryPicker(
                          context: context,
                          showPhoneCode: false,
                          onSelect: (Country country) {
                            setState(() {
                              updateValue(field['Type']!, country.name);
                            });
                          },
                        );
                      },
                      child: Text(AppLocalizations.of(context)!.protocolFillableFieldSetButton),
                    ),
                  ],
                ),
              );
            } else {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: controllers[field['Type']!],
                      decoration: InputDecoration(
                        labelText: field['Name'],
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (newValue) {
                        updateValue(field['Type']!, newValue.trim());
                      },
                    ),
                  ],
                ),
              );
            }
          }).toList(),
        );

        return buildBaseFieldWidget(context, fieldContent);
      },
    );
  }
}

 */
