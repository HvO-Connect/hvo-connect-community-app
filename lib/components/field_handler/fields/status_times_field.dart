import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';
import 'package:app/components/field_handler/widgets/status_time_grid_tile.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/l10n/gen/app_localizations.dart';

const List<String> kStatusTimesFixedTypes = [
  'Status3',
  'Status4',
  'Status7',
  'Status8',
  'Einsatzende',
];

const List<String> kStatusTimesExtraTypes = ['Alarmzeit', 'Datum'];

const List<String> _kStatusTimesTimeTypes = [
  'Alarmzeit',
  'Status3',
  'Status4',
  'Status7',
  'Status8',
  'Einsatzende',
];

// Finds times entered more than once. This is only a hint, not a validation.
Set<String> statusTimesDuplicateValueTypes(Map<String, String> valuesByType) {
  final byValue = <String, List<String>>{};
  for (final type in _kStatusTimesTimeTypes) {
    final value = valuesByType[type] ?? '';
    if (value.isEmpty) continue;
    byValue.putIfAbsent(value, () => []).add(type);
  }

  final duplicates = <String>{};
  for (final types in byValue.values) {
    if (types.length > 1) duplicates.addAll(types);
  }
  return duplicates;
}

String statusTimesFixedLabel(AppLocalizations loc, String type) {
  switch (type) {
    case 'Status3':
      return loc.statusTimesLabelStatus3;
    case 'Status4':
      return loc.statusTimesLabelStatus4;
    case 'Status7':
      return loc.statusTimesLabelStatus7;
    case 'Status8':
      return loc.statusTimesLabelStatus8;
    case 'Einsatzende':
      return loc.statusTimesLabelEinsatzende;
    default:
      return type;
  }
}

String statusTimesExtraDefaultLabel(AppLocalizations loc, String type) {
  switch (type) {
    case 'Alarmzeit':
      return loc.statusTimesOptionAlarmzeit;
    case 'Datum':
      return loc.statusTimesOptionDatum;
    default:
      return type;
  }
}

List<String> statusTimesOrderedTypes(List<String> options) {
  final extraTypes = <String>[];
  for (final optionJson in options) {
    try {
      final decoded = json.decode(optionJson);
      final type = decoded['Type']?.toString() ?? '';
      if (kStatusTimesExtraTypes.contains(type) && !extraTypes.contains(type)) {
        extraTypes.add(type);
      }
    } catch (_) {}
  }
  return [...extraTypes, ...kStatusTimesFixedTypes];
}

class StatusTimesFieldTemplate extends TemplateField {
  List<String> options;

  StatusTimesFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
  }) : super(type: 'StatusTimes');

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
    final loc = AppLocalizations.of(context)!;
    final fixedLabels =
        kStatusTimesFixedTypes.map((t) => statusTimesFixedLabel(loc, t)).join(', ');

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
              loc.protocolTemplateFieldStatusTimesInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.start,
            ),
            const SizedBox(height: 4),
            Text(
              fixedLabels,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.start,
            ),
            const SizedBox(height: 8),
            Text(
              loc.statusTimesExtraStaysMandatoryNotice,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.red,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.start,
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
                                  '${loc.protocolTemplateFieldsOption} ${index + 1}',
                              border: const OutlineInputBorder(),
                            ),
                            items: kStatusTimesExtraTypes
                                .where((field) => !tempFields
                                        .map((e) => e['Type'])
                                        .contains(field) ||
                                    field == value['Type'])
                                .map((field) {
                              return DropdownMenuItem(
                                value: field,
                                child: Text(statusTimesExtraDefaultLabel(loc, field)),
                              );
                            }).toList(),
                            onChanged: (newValue) {
                              if (newValue != null) {
                                setState(() {
                                  tempFields[index]['Type'] = newValue;
                                  tempFields[index]['Name'] =
                                      statusTimesExtraDefaultLabel(loc, newValue);
                                  controller.text =
                                      statusTimesExtraDefaultLabel(loc, newValue);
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
                          labelText: loc.protocolTemplateIndividualNameField,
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
                if (tempFields.length < kStatusTimesExtraTypes.length) {
                  setState(() {
                    tempFields.add({'Name': '', 'Type': ''});
                    updateSelectedFields();
                  });
                }
              },
              child: Text(loc.protocolTemplateFieldsAddOptions),
            ),
          ],
        );
      },
    );
  }
}

class StatusTimesFieldFillable extends FillableFieldWidget {
  List<String> options;
  List<String> value;

  StatusTimesFieldFillable({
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
  String? deactivatedMandatoryNoticeOverride(BuildContext context) {
    return AppLocalizations.of(context)!.statusTimesReducedMandatoryNotice;
  }

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    return StatusTimesFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}

class StatusTimesFieldFillableWidget extends StatefulWidget {
  final StatusTimesFieldFillable parent;
  final Function(String) onValueChange;

  const StatusTimesFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<StatusTimesFieldFillableWidget> createState() =>
      _StatusTimesFieldFillableWidgetState();
}

class _StatusTimesFieldFillableWidgetState
    extends State<StatusTimesFieldFillableWidget> {
  late List<String> _orderedTypes;
  late Map<String, String> _values;

  @override
  void initState() {
    super.initState();
    _orderedTypes = statusTimesOrderedTypes(widget.parent.options);
    _initializeValues();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(widget.parent.value.join("\u241EDELIM\u241E"));
    });
  }

  void _initializeValues() {
    final Map<String, String> existing = {};
    for (final entry in widget.parent.value) {
      try {
        final decoded = json.decode(entry);
        if (decoded is Map<String, dynamic>) {
          final type = decoded['Type']?.toString() ?? '';
          final val = decoded['Value']?.toString() ?? '';
          if (type.isNotEmpty) {
            existing[type] = val;
          }
        }
      } catch (_) {}
    }

    _values = {for (final t in _orderedTypes) t: existing[t] ?? ''};
    widget.parent.value = _encodeValue();
  }

  List<String> _encodeValue() {
    return _orderedTypes
        .map((t) => json.encode({'Type': t, 'Value': _values[t] ?? ''}))
        .toList();
  }

  void _updateValue(String type, String newValue) {
    setState(() {
      _values[type] = newValue;
    });
    widget.parent.value = _encodeValue();
    widget.onValueChange(widget.parent.value.join("\u241EDELIM\u241E"));
  }

  String _customOptionName(String type) {
    for (final optionJson in widget.parent.options) {
      try {
        final decoded = json.decode(optionJson);
        if (decoded is Map<String, dynamic> && decoded['Type'] == type) {
          return decoded['Name']?.toString() ?? '';
        }
      } catch (_) {}
    }
    return '';
  }

  String _labelFor(AppLocalizations loc, String type) {
    if (kStatusTimesFixedTypes.contains(type)) {
      return statusTimesFixedLabel(loc, type);
    }
    final custom = _customOptionName(type);
    return custom.isNotEmpty ? custom : statusTimesExtraDefaultLabel(loc, type);
  }

  void _quickSet(String type, bool isDate) {
    if (isDate) {
      _updateValue(type, LocalDateTimeCodec.encodeDate(DateTime.now()));
      return;
    }
    final now = TimeOfDay.now();
    _updateValue(type, LocalDateTimeCodec.encodeTimeShort(now.hour, now.minute));
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final duplicates = statusTimesDuplicateValueTypes(_values);

    final tiles = _orderedTypes.map((type) {
      final isDate = type == 'Datum';
      return StatusTimeGridTile(
        key: ValueKey(type),
        label: _labelFor(loc, type),
        rawValue: _values[type] ?? '',
        isDate: isDate,
        hasDuplicateValue: duplicates.contains(type),
        onQuickSet: () => _quickSet(type, isDate),
        onManualSet: (raw) => _updateValue(type, raw),
        onClear: () => _updateValue(type, ''),
      );
    }).toList();

    return widget.parent.buildBaseFieldWidget(
      context,
      buildStatusTimesGrid(tiles),
    );
  }
}

class StatusTimesFieldReadable extends ReadableFieldWidget {
  final List<String> options;
  final List<String> value;

  StatusTimesFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required this.options,
    required this.value,
  });

  String _customOptionName(String type) {
    for (final optionJson in options) {
      try {
        final decoded = json.decode(optionJson);
        if (decoded is Map<String, dynamic> && decoded['Type'] == type) {
          return decoded['Name']?.toString() ?? '';
        }
      } catch (_) {}
    }
    return '';
  }

  String _labelFor(AppLocalizations loc, String type) {
    if (kStatusTimesFixedTypes.contains(type)) {
      return statusTimesFixedLabel(loc, type);
    }
    final custom = _customOptionName(type);
    return custom.isNotEmpty ? custom : statusTimesExtraDefaultLabel(loc, type);
  }

  @override
  Widget buildFieldWidget(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    final Map<String, String> valuesByType = {};
    for (final entry in value) {
      try {
        final decoded = json.decode(entry);
        if (decoded is Map<String, dynamic>) {
          final type = decoded['Type']?.toString() ?? '';
          final val = decoded['Value']?.toString() ?? '';
          if (type.isNotEmpty) {
            valuesByType[type] = val;
          }
        }
      } catch (_) {}
    }

    final orderedTypes = statusTimesOrderedTypes(options);
    final duplicates = statusTimesDuplicateValueTypes(valuesByType);

    final tiles = orderedTypes.map((type) {
      return StatusTimeGridTile(
        key: ValueKey(type),
        label: _labelFor(loc, type),
        rawValue: valuesByType[type] ?? '',
        isDate: type == 'Datum',
        hasDuplicateValue: duplicates.contains(type),
      );
    }).toList();

    return buildBaseFieldWidget(context, buildStatusTimesGrid(tiles));
  }
}
