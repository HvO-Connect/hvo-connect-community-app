import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'template_selector.dart';
import 'field_selector.dart';
import 'statistics_cards.dart';
import 'statistics_charts.dart';
import 'statistics_tab_header.dart';

// Tab for the field analysis.
class FieldAnalysisTab extends StatelessWidget {
  final List<Map<String, dynamic>> templates;
  final List<Map<String, dynamic>> groupList;
  final String? selectedTemplateId;
  final String? selectedFieldId;
  final String? selectedFieldName;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isLoadingStats;
  final bool isDownloadingCsv;
  final Map<String, dynamic>? fieldStatistics;
  final List<Map<String, dynamic>> fields;
  final bool isLoadingFields;
  final bool onlyOwnGroups;
  final Function(String?) onTemplateSelected;
  final Function(DateTime) onStartDateSelected;
  final Function(DateTime) onEndDateSelected;
  final Function(String?, String?) onFieldSelected;
  final Function(bool) onOnlyOwnChanged;
  final VoidCallback onExecute;
  final VoidCallback onDownloadCsv;

  const FieldAnalysisTab({
    super.key,
    required this.templates,
    required this.groupList,
    required this.selectedTemplateId,
    required this.selectedFieldId,
    required this.selectedFieldName,
    required this.startDate,
    required this.endDate,
    required this.isLoadingStats,
    required this.isDownloadingCsv,
    required this.fieldStatistics,
    required this.fields,
    required this.isLoadingFields,
    required this.onlyOwnGroups,
    required this.onTemplateSelected,
    required this.onStartDateSelected,
    required this.onEndDateSelected,
    required this.onFieldSelected,
    required this.onOnlyOwnChanged,
    required this.onExecute,
    required this.onDownloadCsv,
  });

  @override
  Widget build(BuildContext context) {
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
              title: AppLocalizations.of(context)!.statsFieldAnalysis,
              subtitle: AppLocalizations.of(context)!.statsFieldAnalysisSubtitle,
              infoParagraphs: [
                AppLocalizations.of(context)!.statsFieldAnalysisInfo,
                AppLocalizations.of(context)!.statisticsCsvSimplifiedHint,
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
                emptyText: AppLocalizations.of(context)!.fieldAnalysisNoFields,
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  label: Text(
                    AppLocalizations.of(context)!.statsExecute,
                  ),
                  icon: const Icon(Icons.analytics),
                  onPressed: selectedTemplateId != null &&
                      selectedFieldId != null &&
                      startDate != null &&
                      endDate != null &&
                      !isLoadingStats &&
                      !isDownloadingCsv
                      ? onExecute
                      : null,
                ),
                ElevatedButton.icon(
                  label: isDownloadingCsv
                      ? Text(
                    AppLocalizations.of(context)!
                        .csvIsBeingGenerated,
                  )
                      : Text(
                    AppLocalizations.of(context)!
                        .downloadCsvButton,
                  ),
                  icon: isDownloadingCsv
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.download),
                  onPressed: selectedTemplateId != null &&
                      selectedFieldId != null &&
                      startDate != null &&
                      endDate != null &&
                      !isLoadingStats &&
                      !isDownloadingCsv
                      ? onDownloadCsv
                      : null,
                ),
              ],
            ),
            if (isLoadingStats)
              const Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            if (fieldStatistics != null && !isLoadingStats) ...[
              const SizedBox(height: 12),
              FieldStatisticsCard(stats: fieldStatistics!),
              const SizedBox(height: 12),
              ValueDistributionChart(stats: fieldStatistics!),
              const SizedBox(height: 12),
              MonthlyDistributionChart(stats: fieldStatistics!),
            ],
          ],
        ),
      ),
    );
  }
}

