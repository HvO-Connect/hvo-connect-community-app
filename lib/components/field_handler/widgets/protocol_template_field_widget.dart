import 'package:app/components/category_handler/template_conditions.dart';
import 'package:app/components/toggle_button.dart';
import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';

abstract class TemplateField {
  final TextEditingController nameController;
  String id;
  String type;
  bool mandatory;
  bool ableToDeactivateMandatory;

  TemplateField({
    required String name,
    required this.id,
    required this.type,
    this.mandatory = false,
    this.ableToDeactivateMandatory = false,
  }) : nameController = TextEditingController(text: name);

  // Conditions of the field.
  VisibilityRule? visibility;
  ConditionGroup? mandatoryOffIf;

  // Called when "mandatory" is switched in the editor.
  VoidCallback? onMandatoryChanged;

  String get name => nameController.text;

  Map<String, dynamic> toJson();

  Map<String, dynamic> toTemplateJson() => {
        ...toJson(),
        if (visibility != null) 'Visibility': visibility!.toJson(),
        if (mandatoryOffIf != null) 'MandatoryOffIf': mandatoryOffIf!.toJson(),
      };
  Widget buildExtraFields(BuildContext context);

  void dispose() {
    nameController.dispose();
  }

  Widget buildFieldEditor(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldsBasic,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.protocolTemplateFieldWidgetName,
                border: const OutlineInputBorder(),
              ),
              controller: nameController,
              onChanged: (value) {
                setState(() {
                  nameController.text = value.trimLeft();
                  nameController.selection = TextSelection.collapsed(
                    offset: nameController.text.length,
                  );
                });
              },
            ),
            const SizedBox(height: 4),
            Column(
              children: [
                ToggleButton(
                  label: AppLocalizations.of(context)!.mandatory,
                  isActive: mandatory,
                  onPressed: () {
                    setState(() {
                      mandatory = !mandatory;
                      if (!mandatory) {
                        ableToDeactivateMandatory = false;
                      }
                    });
                    onMandatoryChanged?.call();
                  },
                ),
                const SizedBox(height: 4),
                if (mandatory)
                  ToggleButton(
                    label: AppLocalizations.of(context)!.ableToDeactivateMandatory,
                    isActive: ableToDeactivateMandatory,
                    onPressed: () {
                      setState(() {
                        ableToDeactivateMandatory = !ableToDeactivateMandatory;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldsAdvanced,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            buildExtraFields(context),
          ],
        );
      },
    );
  }
}
