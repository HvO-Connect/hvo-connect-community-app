import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'template_selector.dart';
import 'field_selector.dart';
import 'statistics_tab_header.dart';

// Tab for the field sum export.
class FieldSumTab extends StatelessWidget {
  final List<Map<String, dynamic>> templates;
  final List<Map<String, dynamic>> groupList;
  final String? selectedTemplateId;
  final String? selectedFieldId;
  final String? selectedFieldName;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isDownloadingCsv;
  final List<Map<String, dynamic>> fields;
  final bool isLoadingFields;
  final bool onlyOwnGroups;
  final Function(String?) onTemplateSelected;
  final Function(DateTime) onStartDateSelected;
  final Function(DateTime) onEndDateSelected;
  final Function(String?, String?) onFieldSelected;
  final Function(bool) onOnlyOwnChanged;
  final VoidCallback onDownloadCsv;

  const FieldSumTab({
    super.key,
    required this.templates,
    required this.groupList,
    required this.selectedTemplateId,
    required this.selectedFieldId,
    required this.selectedFieldName,
    required this.startDate,
    required this.endDate,
    required this.isDownloadingCsv,
    required this.fields,
    required this.isLoadingFields,
    required this.onlyOwnGroups,
    required this.onTemplateSelected,
    required this.onStartDateSelected,
    required this.onEndDateSelected,
    required this.onFieldSelected,
    required this.onOnlyOwnChanged,
    required this.onDownloadCsv,
  });

  @override
  Widget build(BuildContext context) {
    final canDownload = selectedTemplateId != null &&
        selectedFieldId != null &&
        startDate != null &&
        endDate != null &&
        !isDownloadingCsv;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.of(context).viewPadding.bottom + 110,
        ),
        child: Column(
          children: [
            StatisticsTabHeader(
              title: AppLocalizations.of(context)!.fieldSumCsvExportTab,
              subtitle: AppLocalizations.of(context)!.fieldSumCsvExportInfo,
              infoParagraphs: [
                AppLocalizations.of(context)!.fieldSumInfo,
                AppLocalizations.of(context)!.statisticsCsvGermanOnly,
                AppLocalizations.of(context)!.statisticsInfoDialog,
              ],
            ),
            const SizedBox(height: 16),
            TemplateAndDateSelector(
              templates: templates,
              groupList: groupList,
              selectedTemplateId: selectedTemplateId,
              startDate: startDate,
              endDate: endDate,
              onTemplateSelected: onTemplateSelected,
              onStartDateSelected: onStartDateSelected,
              onEndDateSelected: onEndDateSelected,
              onlyOwnGroups: onlyOwnGroups,
              onOnlyOwnChanged: onOnlyOwnChanged,
            ),
            if (selectedTemplateId != null) ...[
              const SizedBox(height: 12),
              FieldSelectorCard(
                title: AppLocalizations.of(context)!.statsFieldCardTitle,
                fields: fields,
                selectedFieldId: selectedFieldId,
                selectedFieldName: selectedFieldName,
                isLoadingFields: isLoadingFields,
                onFieldSelected: onFieldSelected,
                hint: AppLocalizations.of(context)!.fieldSumFieldHint,
                emptyText: AppLocalizations.of(context)!.fieldSumNoFields,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  label: isDownloadingCsv
                      ? Text(AppLocalizations.of(context)!.csvIsBeingGenerated)
                      : Text(AppLocalizations.of(context)!.downloadCsvButton),
                  icon: isDownloadingCsv
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download),
                  onPressed: canDownload ? onDownloadCsv : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
