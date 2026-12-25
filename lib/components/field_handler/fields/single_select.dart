import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/toggle_button.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/options_list_editor.dart';

import '../widgets/readable_field_widget.dart';

class SingleSelectFieldTemplate extends TemplateField {
  List<String> options;
  bool ownText;

  SingleSelectFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
    this.ownText = false,
  }) : super(type: 'Singleselect');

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
    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldSingleSelectInfo,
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
            OptionsListEditor(
              options: options,
              onChanged: (updated) => options = updated,
            ),
          ],
        );
      },
    );
  }
}


class SingleSelectFieldFillable extends FillableFieldWidget {
  List<String> options;
  bool ownText;
  String value;
  final TextEditingController customTextController = TextEditingController();

  SingleSelectFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
    required this.options,
    required this.ownText,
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

  void combineOptionsWithValue() {
    final trimmed = value.trim();
    if (trimmed.isNotEmpty && !options.contains(trimmed)) {
      options.add(trimmed);
    }
  }

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    combineOptionsWithValue();
    final sortedOptions = [...options]
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    return StatefulBuilder(
      builder: (context, setState) {
        final fieldContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...sortedOptions.map(
                  (option) => RadioListTile<String>(
                value: option,
                    // ignore: deprecated_member_use
                groupValue: value,
                title: Text(option),
                    // ignore: deprecated_member_use
                onChanged: (selected) {
                  setState(() {
                    value = selected!;
                    customTextController.clear();
                    onValueChange!(value);
                  });
                },
              ),
            ),

            if (ownText)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  TextField(
                    controller: customTextController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!
                          .protocolFillableFieldSingleSelectCustomInput,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (text) {
                      final customValue = text.trim();
                      if (customValue.isNotEmpty &&
                          !options.contains(customValue)) {
                        setState(() {
                          options.add(customValue);
                          value = customValue;
                          onValueChange!(value);
                          customTextController.clear();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      final customValue = customTextController.text.trim();
                      if (customValue.isNotEmpty && !options.contains(customValue)) {
                        setState(() {
                          options.add(customValue);
                          value = customValue;
                          customTextController.clear();
                          onValueChange!(value);
                        });
                      }
                    },
                    child: Text(AppLocalizations.of(context)!.protocolFillableFieldMultiSelectAddCustom),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    value = "";
                    customTextController.clear();
                    onValueChange!(value);
                  });
                },
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                ),
                child: Text(AppLocalizations.of(context)!.protocolFillableFieldSingleSelectClearSelection),
              ),
          ],
        );

        return buildBaseFieldWidget(context, fieldContent);
      },
    );
  }
}

class SingleSelectFieldReadable extends ReadableFieldWidget {
  final String value;

  SingleSelectFieldReadable({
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
    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}

