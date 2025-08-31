import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
class RegexSelector {
  static Map<String, String> getPredefinedRegexes(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    String onlyLetters = localizations.regexOnlyLetters;
    String onlyNumbers = localizations.regexOnlyNumbers;
    String onlyLettersAndNumbers = localizations.regexLettersAndNumbers;
    return {
      onlyLetters: r'^[a-zA-Z]+$',
      onlyNumbers: r'^[0-9]+$',
      onlyLettersAndNumbers: r'^[a-zA-Z0-9]+$',
    };
  }

  static Widget regexDropdown({
    required BuildContext context,
    required String selectedLabel,
    required TextEditingController customRegexController,
    required Function(String) onRegexSelected,
    required Function(String) onLabelChange,
    required Function() updateFields,
  }) {
    final predefinedRegexes = getPredefinedRegexes(context);
    final customOptionLabel = AppLocalizations.of(context)!.regexCustomLabel;

    return Column(
      children: [
        DropdownButtonFormField<String>(
          value: selectedLabel,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context)!.protocolTemplateFieldRegexLable,
            border: const OutlineInputBorder(),
          ),
          items: [
            ...predefinedRegexes.keys.map(
                  (key) => DropdownMenuItem(
                value: key,
                child: Text(key),
              ),
            ),
            DropdownMenuItem(
              value: customOptionLabel,
              child: Text(customOptionLabel),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              if (value == customOptionLabel) {
                onRegexSelected(customRegexController.text);
              } else {
                final regex = predefinedRegexes[value]!;
                customRegexController.text = regex;
                onRegexSelected(regex);
              }
              onLabelChange(value);
              updateFields();
            }
          },
        ),
        if (selectedLabel == customOptionLabel)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: TextField(
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.regexCustomLabel,
                border: const OutlineInputBorder(),
              ),
              controller: customRegexController,
              onChanged: (value) {
                onRegexSelected(value);
                updateFields();
              },
            ),
          ),
      ],
    );
  }
}
