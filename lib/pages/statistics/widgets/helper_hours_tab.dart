import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'template_selector.dart';
import 'field_selector.dart';
import 'statistics_tab_header.dart';
import 'statistics_info_card.dart';

class HelperHoursTab extends StatelessWidget {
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

  const HelperHoursTab({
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
    final l10n = AppLocalizations.of(context)!;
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
              title: l10n.helperHoursCsvExportTab,
              subtitle: l10n.helperHoursCsvExportInfo,
              infoParagraphs: [
                l10n.helperHoursInfo,
                l10n.statisticsCsvGermanOnly,
                l10n.statisticsInfoDialog,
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
              _buildFieldSection(context, l10n),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  label: isDownloadingCsv
                      ? Text(l10n.csvIsBeingGenerated)
                      : Text(l10n.downloadCsvButton),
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

  Widget _buildFieldSection(BuildContext context, AppLocalizations l10n) {
    if (isLoadingFields) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (fields.isEmpty) {
      return StatisticsInfoCard(text: l10n.helperHoursNoField);
    }

    if (fields.length > 1) {
      return FieldSelectorCard(
        title: l10n.statsFieldCardTitle,
        fields: fields,
        selectedFieldId: selectedFieldId,
        selectedFieldName: selectedFieldName,
        isLoadingFields: isLoadingFields,
        onFieldSelected: onFieldSelected,
      );
    }

    final field = fields.first;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.timer_outlined),
        title: Text(field['name']?.toString() ?? ''),
        subtitle: Text(l10n.helperHoursFieldLabel),
        trailing: FieldVersionChip(field: field),
      ),
    );
  }
}
