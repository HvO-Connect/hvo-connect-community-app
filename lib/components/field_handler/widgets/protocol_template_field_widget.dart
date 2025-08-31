import 'package:app/components/toggle_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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

  String get name => nameController.text;

  Map<String, dynamic> toJson();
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
