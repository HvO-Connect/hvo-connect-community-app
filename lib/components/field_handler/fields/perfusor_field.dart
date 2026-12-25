import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';

class PerfusorFieldTemplate extends TemplateField {
  List<String> options;

  PerfusorFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
  }) : super(type: 'Perfusor');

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
    final Map<String, String> localizedFields = {
      "Drug": AppLocalizations.of(context)!.perfusorFieldDrug,
      "Rate": AppLocalizations.of(context)!.perfusorFieldRate,
      "RateUnit": AppLocalizations.of(context)!.perfusorFieldRateUnit,
      "Concentration": AppLocalizations.of(context)!.perfusorFieldConcentration,
      "ConcentrationUnit": AppLocalizations.of(context)!.perfusorFieldConcentrationUnit,
      "Volume": AppLocalizations.of(context)!.perfusorFieldVolume,
      "Start": AppLocalizations.of(context)!.perfusorFieldStart,
      "Stop": AppLocalizations.of(context)!.perfusorFieldStop,
    };
    final availableFields = localizedFields.keys.toList();

    return StatefulBuilder(
      builder: (context, setState) {
        final List<Map<String, String>> tempFields = options.isNotEmpty
            ? options.map((option) {
          return Map<String, String>.from(json.decode(option));
        }).toList()
            : availableFields.map((fieldKey) {
          return {
            'Type': fieldKey,
            'Name': localizedFields[fieldKey] ?? fieldKey,
          };
        }).toList();

        void updateSelectedFields() {
          options = tempFields.map((field) => json.encode(field)).toList();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldPerfusorInfo,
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
            ...tempFields.asMap().entries.map((entry) {
              final index = entry.key;
              final value = entry.value;
              final type = value['Type'] ?? '';

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizedFields[type] ?? type,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                      TextFormField(
                        key: ValueKey(type),
                        initialValue: value['Name'] ?? '',
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.protocolTemplateIndividualNameField,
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
          ],
        );
      },
    );
  }
}
