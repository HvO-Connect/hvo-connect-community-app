import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/toggle_button.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';

import '../../base_dialog.dart';
import '../widgets/readable_field_widget.dart';

class MultipleSelectFieldTemplate extends TemplateField {
  List<String> options;
  bool ownText;

  MultipleSelectFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
    this.ownText = false,
  }) : super(type: 'Multiselect');

  @override
  Map<String, dynamic> toJson() {
    final cleanedOptions = options
        .map((o) => o.trim())
        .where((o) => o.isNotEmpty)
        .toList();

    return {
      'ID': id,
      'Name': name,
      'Type': type,
      'Mandatory': mandatory,
      'AbleToDeactivateMandatory': ableToDeactivateMandatory,
      'Options': cleanedOptions,
      'OwnText': ownText,
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    final controllers = options.map((option) => TextEditingController(text: option)).toList();
    return StatefulBuilder(
      builder: (context, setState) {

        void updateOptions() {
          options = controllers.map((controller) => controller.text).toList();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldMultipleSelectInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ToggleButton(
              label: AppLocalizations.of(context)!.protocolTemplateFieldOwnText,
              isActive: ownText,
              onPressed: () {
                setState(() {
                  ownText = !ownText;
                });
              },
            ),
            Text(AppLocalizations.of(context)!.protocolTemplateFieldsOptions),
            const SizedBox(height: 4),
            ...controllers.asMap().entries.map((entry) {
              final index = entry.key;
              final controller = entry.value;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          labelText: '${AppLocalizations.of(context)!.protocolTemplateFieldsOption} ${index + 1}',
                          border: const OutlineInputBorder(),
                        ),
                        controller: controller,
                        onChanged: (value) {
                          setState(updateOptions);
                        },
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() {
                          controllers.removeAt(index);
                          updateOptions();
                        });
                      },
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 4),
            ElevatedButton(
              onPressed: () => setState(() {
                controllers.add(TextEditingController());
                updateOptions();
              }),
              child: Text(AppLocalizations.of(context)!.protocolTemplateFieldsAddOptions),
            ),
          ],
        );
      },
    );
  }
}


class MultiSelectFieldFillable extends FillableFieldWidget {
  List<String> options;
  bool ownText;
  List<String> value;
  final TextEditingController customTextController = TextEditingController();

  MultiSelectFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    required this.options,
    required this.ownText,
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

  void combineOptionsWithValue() {
    for (final v in value) {
      final trimmed = v.trim();
      if (trimmed.isNotEmpty && !options.contains(trimmed)) {
        options.add(trimmed);
      }
    }
  }
  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    const String safeDelimiter = "\u241EDELIM\u241E";

    combineOptionsWithValue();

    final useDropdown = options.length > 5;

    return StatefulBuilder(
      builder: (context, setState) {
        final fieldContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            useDropdown
                ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value.isEmpty
                      ? AppLocalizations.of(context)!.protocolFillableMultiSelectPlaceholder
                      : value.join(', '),
                  style: Theme.of(context).textTheme.bodyLarge,
                  softWrap: true,
                  overflow: TextOverflow.visible,
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () async {
                    final tempSelection = List<String>.from(value);

                    await showDialog(
                      context: context,
                      builder: (BuildContext dialogContext) {
                        return StatefulBuilder(
                          builder: (dialogContext, setDialogState) {
                            return BaseDialog(
                              title: name,
                              content: options.map((option) {
                                final isSelected = tempSelection.contains(option);
                                return ListTile(
                                  leading: Icon(
                                    isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                                    color: isSelected ? Colors.blueGrey : null,
                                  ),
                                  title: Text(option),
                                  onTap: () {
                                    setDialogState(() {
                                      if (isSelected) {
                                        tempSelection.remove(option);
                                      } else {
                                        tempSelection.add(option);
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                              onClose: () => Navigator.of(dialogContext).pop(),
                              onSave: () {
                                setState(() {
                                  value
                                    ..clear()
                                    ..addAll(tempSelection);
                                  onValueChange?.call(value.join(safeDelimiter));
                                });
                                Navigator.of(dialogContext).pop();
                              },
                              enableSearch: true,
                              searchCriteria: (widget, query) {
                                if (widget is ListTile && widget.title != null) {
                                  final label = (widget.title as Text).data ?? '';
                                  return label.toLowerCase().contains(query.toLowerCase());
                                }
                                return false;
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                  child: Text(AppLocalizations.of(context)!.protocolFillableMultiSelectButton),
                ),
              ],
            ) :Wrap(
              spacing: 8,
              runSpacing: 4,
              children: options.map((option) {
                final isSelected = value.contains(option);
                return FilterChip(
                  label: Text(option),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        value.add(option);
                      } else {
                        value.remove(option);
                      }
                      onValueChange!(value.join(safeDelimiter));
                    });
                  },
                );
              }).toList(),
            ),
            if (ownText)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  TextField(
                    controller: customTextController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.protocolFillableFieldSingleSelectCustomInput,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (text) {
                      final customText = text.trim();
                      if (customText.isNotEmpty &&
                          !options.contains(customText)) {
                        setState(() {
                          options.add(customText);
                          value.add(customText);
                          onValueChange!(value.join(safeDelimiter));
                          customTextController.clear();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      final customText = customTextController.text.trim();
                      if (customText.isNotEmpty && !options.contains(customText)) {
                        setState(() {
                          options.add(customText);
                          value.add(customText);
                          onValueChange!(value.join(safeDelimiter));
                          customTextController.clear();
                        });
                      }
                    },
                    child: Text(AppLocalizations.of(context)!.protocolFillableFieldMultiSelectAddCustom),
                  ),
                ],
              ),
          ],
        );

        return buildBaseFieldWidget(context, fieldContent);
      },
    );
  }
}


class MultiSelectFieldReadable extends ReadableFieldWidget {
  final List<String> value;

  MultiSelectFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required this.value,
  });

  @override
  Widget buildFieldWidget(BuildContext context) {
    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: value.map((option) {
            return Text(
              option,
              style: Theme.of(context).textTheme.bodyMedium,
            );
          }).toList(),
        ),
      ],
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}
