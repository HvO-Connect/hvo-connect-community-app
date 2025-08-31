import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/regex_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';

class ProcessNumberFieldTemplate extends TemplateField {
  String regex;

  ProcessNumberFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.regex = '',
  }) : super(
    type: 'ProcessNumber',
  );

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Name': name,
      'Type': type,
      'Mandatory': mandatory,
      'AbleToDeactivateMandatory': ableToDeactivateMandatory,
      'Regex': regex,
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    final regexController = TextEditingController(text: regex);
    return StatefulBuilder(
      builder: (context, setState) {
        final predefinedRegexes = RegexSelector.getPredefinedRegexes(context);
        final customOptionLabel = AppLocalizations.of(context)!.regexCustomLabel;

        String selectedRegexLabel = predefinedRegexes.entries
            .firstWhere(
              (entry) => entry.value == regex,
          orElse: () => MapEntry(customOptionLabel, ''),
        )
            .key;

        void _updateFields(String updatedRegex) {
          setState(() {
            regex = updatedRegex;
            selectedRegexLabel = predefinedRegexes.entries
                .firstWhere(
                  (entry) => entry.value == updatedRegex,
              orElse: () => MapEntry(customOptionLabel, ''),
            )
                .key;
          });
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldProcessNumberInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: RegexSelector.regexDropdown(
                context: context,
                selectedLabel: selectedRegexLabel,
                customRegexController: regexController,
                onRegexSelected: _updateFields,
                onLabelChange: (label) {
                  setState(() {
                    selectedRegexLabel = label;
                  });
                },
                updateFields: () {},
              ),
            ),
          ],
        );
      },
    );
  }
}

class ProcessNumberFieldFillable extends FillableFieldWidget {
  final String regex;
  String value;
  late TextEditingController valueController;

  ProcessNumberFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    required this.regex,
    super.deactivateMandatory,
    required this.value,
  }) {
    valueController = TextEditingController(text: value);
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Value': value.isNotEmpty ? [value] : [],
      'DeactivateMandatory': deactivateMandatory,
    };
  }

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    final inputFormatter = regex.isNotEmpty
        ? FilteringTextInputFormatter.allow(RegExp(regex))
        : FilteringTextInputFormatter.singleLineFormatter;

    final TextInputType keyboardType = _getKeyboardType();

    final fieldContent = TextFormField(
      controller: valueController,
      keyboardType: keyboardType,
      inputFormatters: [inputFormatter],
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)!.protocolFillableFieldInput,
        border: const OutlineInputBorder(),
      ),
      onChanged: (newValue) {
        value = newValue.trim();
        onValueChange!(value);
      },
    );

    return buildBaseFieldWidget(context, fieldContent);
  }

  TextInputType _getKeyboardType() {
    if (regex == r'^[0-9]*$') {
      return TextInputType.number;
    }
    return TextInputType.text;
  }
}
