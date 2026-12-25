import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/base_dialog.dart';
import 'template_selector.dart';
import 'statistics_cards.dart';
import 'statistics_charts.dart';
import 'statistics_tab_header.dart';

// Tab for the comparison of two time periods.
class ComparisonTab extends StatelessWidget {
  final List<Map<String, dynamic>> templates;
  final List<Map<String, dynamic>> groupList;
  final String? selectedTemplateId;
  final DateTime? period1Start;
  final DateTime? period1End;
  final DateTime? period2Start;
  final DateTime? period2End;
  final bool onlyOwnGroups;
  final bool isLoadingStats;
  final Map<String, dynamic>? comparisonData;
  final Function(String?) onTemplateSelected;
  final Function(DateTime, bool isStart) onPeriod1DateSelected;
  final Function(DateTime, bool isStart) onPeriod2DateSelected;
  final Function(bool) onOnlyOwnChanged;
  final VoidCallback onCompare;

  const ComparisonTab({
    super.key,
    required this.templates,
    required this.groupList,
    required this.selectedTemplateId,
    required this.period1Start,
    required this.period1End,
    required this.period2Start,
    required this.period2End,
    required this.isLoadingStats,
    required this.comparisonData,
    required this.onlyOwnGroups,
    required this.onTemplateSelected,
    required this.onPeriod1DateSelected,
    required this.onPeriod2DateSelected,
    required this.onOnlyOwnChanged,
    required this.onCompare,
  });

  void _showTemplateSelectionDialog(BuildContext context) async {
    await showUnfocusingDialog(
      context: context,
      builder: (context) {
        return BaseDialog(
          title: AppLocalizations.of(context)!.selectTemplate,
          enableSearch: true,
          content: templates.map((template) {
            final id = template['id'];
            final name = template['templateModel']['Name'] ?? 'Unnamed';
            final groupIds = template['templateModel']['GroupIds'] as List<dynamic>? ?? [];

            String groupLabel = '';
            if (groupIds.isNotEmpty) {
              final match = groupList.firstWhere(
                (g) => g['id'] == groupIds.first,
                orElse: () => {},
              );
              groupLabel = match['name'] ?? '';
            }

            final displayText = groupLabel.isNotEmpty ? "$name ($groupLabel)" : name;

            return RadioListTile<String>(
              value: id,
              // ignore: deprecated_member_use
              groupValue: selectedTemplateId,
              title: Text(displayText),
              // ignore: deprecated_member_use
              onChanged: (value) {
                onTemplateSelected(value);
                Navigator.pop(context, value);
              },
            );
          }).toList(),
          searchCriteria: (widget, query) {
            if (widget is RadioListTile<String>) {
              final title = widget.title as Text?;
              final text = title?.data ?? '';
              return text.toLowerCase().contains(query.toLowerCase());
            }
            return false;
          },
          onClose: () => Navigator.pop(context),
        );
      },
    );
  }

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
              title: AppLocalizations.of(context)!.statsCompareTimePeriods,
              subtitle: AppLocalizations.of(context)!.statsComparisonSubtitle,
              csvComingSoon: true,
              infoParagraphs: [
                AppLocalizations.of(context)!.statsComparisonInfo,
                AppLocalizations.of(context)!.statisticsCsvExtendedComingSoon,
                AppLocalizations.of(context)!.statisticsInfoDialog,
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.protocolTemplateStatsInfo,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.normal),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.search),
                        label: Text(AppLocalizations.of(context)!.selectTemplate),
                        onPressed: () => _showTemplateSelectionDialog(context),
                      ),
                      const SizedBox(height: 16),
                      if (selectedTemplateId != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.description, color: Colors.blueGrey),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    templates.firstWhere((t) => t['id'] == selectedTemplateId)['templateModel']['Name'],
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(AppLocalizations.of(context)!.onlyShowOwnGroups),
                              value: onlyOwnGroups,
                              onChanged: (v) => onOnlyOwnChanged(v ?? false),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            PeriodSelector(
              title: AppLocalizations.of(context)!.statsPeriod1,
              periodNumber: 1,
              startDate: period1Start,
              endDate: period1End,
              onDateSelected: onPeriod1DateSelected,
            ),
            const SizedBox(height: 12),
            PeriodSelector(
              title: AppLocalizations.of(context)!.statsPeriod2,
              periodNumber: 2,
              startDate: period2Start,
              endDate: period2End,
              onDateSelected: onPeriod2DateSelected,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              label: Text(AppLocalizations.of(context)!.statsCompareTimePeriods),
              icon: const Icon(Icons.compare_arrows),
              onPressed: (selectedTemplateId != null &&
                         period1Start != null && period1End != null &&
                         period2Start != null && period2End != null && !isLoadingStats)
                  ? onCompare
                  : null,
            ),
            if (isLoadingStats)
              const Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            if (comparisonData != null && !isLoadingStats) ...[
              const SizedBox(height: 12),
              ComparisonCard(data: comparisonData!),
              const SizedBox(height: 12),
              ComparisonChart(data: comparisonData!),
            ],
          ],
        ),
      ),
    );
  }
}
