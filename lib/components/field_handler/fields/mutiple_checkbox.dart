import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/options_list_editor.dart';

import '../widgets/readable_field_widget.dart';

class MultipleCheckboxFieldTemplate extends TemplateField {
  List<String> options;

  MultipleCheckboxFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
  }) : super(type: 'MultipleCheckbox');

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
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.protocolTemplateFieldMultipleCheckboxInfo,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        OptionsListEditor(
          options: options,
          onChanged: (updated) => options = updated,
        ),
      ],
    );
  }
}

class MultipleCheckboxFieldFillable extends FillableFieldWidget {
  List<String> options;
  List<String> value;

  MultipleCheckboxFieldFillable({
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
  Widget buildFieldWidget(BuildContext context,
      [Function(String)? onValueChange]) {
    const String safeDelimiter = "\u241EDELIM\u241E";

    return StatefulBuilder(
      builder: (context, setState) {
        final fieldContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: options.map((option) {
            final isChecked = value.contains(option);
            return CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(
                option,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              value: isChecked,
              onChanged: (checked) {
                setState(() {
                  if (checked == true) {
                    value.add(option);
                  } else {
                    value.remove(option);
                  }
                  onValueChange!(value.join(safeDelimiter));
                });
              },
            );
          }).toList(),
        );

        return buildBaseFieldWidget(context, fieldContent);
      },
    );
  }
}

class MultipleCheckboxFieldReadable extends ReadableFieldWidget {
  final List<String> options;
  final List<String> value;

  MultipleCheckboxFieldReadable({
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
    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: options.map((option) {
        final isChecked = value.contains(option);
        return Row(
          children: [
            Icon(
              isChecked ? Icons.check_box : Icons.check_box_outline_blank,
              color: isChecked ? Colors.green : Colors.grey,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              option,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        );
      }).toList(),
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}

