import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/duration_statistic_selection.dart';
import 'package:app/components/field_handler/fields/status_times_field.dart';
import 'package:app/components/orange_info_banner.dart';
import 'template_selector.dart';
import 'statistics_tab_header.dart';
import 'field_selector.dart';
import 'statistics_info_card.dart';

// Tab for the duration export.
class DurationTab extends StatelessWidget {
  final List<Map<String, dynamic>> templates;
  final List<Map<String, dynamic>> groupList;
  final String? selectedTemplateId;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isDownloadingCsv;
  final List<Map<String, dynamic>> fields;
  final bool isLoadingFields;
  final bool onlyOwnGroups;
  final DurationStatisticSelection selection;
  final Function(String?) onTemplateSelected;
  final Function(DateTime) onStartDateSelected;
  final Function(DateTime) onEndDateSelected;
  final Function(bool) onOnlyOwnChanged;
  final Function(DurationPoint, String?) onTimeFieldSelected;
  final Function(DurationPoint, String?) onTimeStatusSelected;
  final Function(DurationPoint, String?) onDateFieldSelected;
  final VoidCallback onDownloadCsv;

  const DurationTab({
    super.key,
    required this.templates,
    required this.groupList,
    required this.selectedTemplateId,
    required this.startDate,
    required this.endDate,
    required this.isDownloadingCsv,
    required this.fields,
    required this.isLoadingFields,
    required this.onlyOwnGroups,
    required this.selection,
    required this.onTemplateSelected,
    required this.onStartDateSelected,
    required this.onEndDateSelected,
    required this.onOnlyOwnChanged,
    required this.onTimeFieldSelected,
    required this.onTimeStatusSelected,
    required this.onDateFieldSelected,
    required this.onDownloadCsv,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canDownload = selectedTemplateId != null &&
        selection.isComplete &&
        startDate != null &&
        endDate != null &&
        !isDownloadingCsv;

    final sortedFields = _sortedFields();
    final timeFields = sortedFields.where(isDurationTimeField).toList();
    final dateFields = sortedFields.where(isDurationDateField).toList();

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
              title: l10n.durationCsvExportTab,
              subtitle: l10n.durationCsvExportInfo,
              infoParagraphs: [
                l10n.durationInfo,
                l10n.durationMidnightInfo,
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
              if (isLoadingFields)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                )
              else if (timeFields.isEmpty)
                StatisticsInfoCard(text: l10n.durationNoTimeFields)
              else ...[
                _buildPointCard(context, DurationPoint.begin, timeFields, dateFields),
                const SizedBox(height: 12),
                _buildPointCard(context, DurationPoint.end, timeFields, dateFields),
                if (selection.usesDifferentDateFields) ...[
                  const SizedBox(height: 12),
                  OrangeInfoBanner(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 20, color: Colors.orange.shade700),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.durationDifferentDateFieldsHint,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.orange.shade800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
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

  // Current fields first, then by name.
  List<Map<String, dynamic>> _sortedFields() {
    final sorted = [...fields];
    sorted.sort((a, b) {
      final aActive = a['activeInCurrentVersion'] as bool? ?? true;
      final bActive = b['activeInCurrentVersion'] as bool? ?? true;
      if (aActive != bActive) return aActive ? -1 : 1;
      return (a['name'] as String? ?? '').compareTo(b['name'] as String? ?? '');
    });
    return sorted;
  }

  Widget _buildCard(BuildContext context, {required String title, required List<Widget> children}) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPointCard(
    BuildContext context,
    DurationPoint point,
    List<Map<String, dynamic>> timeFields,
    List<Map<String, dynamic>> dateFields,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final current = selection.point(point);
    final timeField = timeFields.where((f) => f['id'] == current.timeFieldId).firstOrNull;

    return _buildCard(
      context,
      title: point == DurationPoint.begin ? l10n.durationBeginTitle : l10n.durationEndTitle,
      children: [
        _buildFieldDropdown(
          context,
          key: ValueKey('${point.name}-time-${current.timeFieldId}'),
          label: l10n.durationTimeFromLabel,
          fields: timeFields,
          value: current.timeFieldId,
          labelFor: (field) => field['name'] as String? ?? '',
          onChanged: (id) => onTimeFieldSelected(point, id),
        ),
        if (current.needsStatus && timeField != null) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey('${point.name}-status-${current.timeFieldId}-${current.timeStatus}'),
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.durationStatusLabel,
              border: const OutlineInputBorder(),
            ),
            initialValue: current.timeStatus,
            hint: Text(l10n.durationSelectStatusHint),
            items: durationStatusTypesOf(timeField)
                .map((status) => DropdownMenuItem(value: status, child: Text(_statusLabel(l10n, timeField, status))))
                .toList(),
            onChanged: (status) => onTimeStatusSelected(point, status),
          ),
        ],
        const SizedBox(height: 12),
        _buildFieldDropdown(
          context,
          key: ValueKey('${point.name}-date-${current.dateFieldId}'),
          label: l10n.durationDateFromLabel,
          fields: dateFields,
          value: current.dateFieldId,
          labelFor: (field) => _dateFieldLabel(l10n, field),
          onChanged: (id) => onDateFieldSelected(point, id),
        ),
      ],
    );
  }

  Widget _buildFieldDropdown(
    BuildContext context, {
    required Key key,
    required String label,
    required List<Map<String, dynamic>> fields,
    required String? value,
    required String Function(Map<String, dynamic>) labelFor,
    required ValueChanged<String?> onChanged,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final hasValue = value != null && fields.any((f) => f['id'] == value);

    return DropdownButtonFormField<String>(
      key: key,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      initialValue: hasValue ? value : null,
      hint: Text(l10n.durationSelectFieldHint),
      items: fields.map((field) {
        final isActive = field['activeInCurrentVersion'] as bool? ?? true;
        return DropdownMenuItem<String>(
          value: field['id'] as String,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  labelFor(field),
                  overflow: TextOverflow.ellipsis,
                  style: isActive ? null : const TextStyle(color: Colors.grey),
                ),
              ),
              const SizedBox(width: 8),
              FieldVersionChip(field: field),
            ],
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  // Label of a status, including custom names.
  String _statusLabel(AppLocalizations l10n, Map<String, dynamic> field, String status) {
    if (kStatusTimesFixedTypes.contains(status)) return statusTimesFixedLabel(l10n, status);
    final customName = statusTimesExtrasOf(field)[status] ?? '';
    return customName.isNotEmpty ? customName : statusTimesExtraDefaultLabel(l10n, status);
  }

  String _dateFieldLabel(AppLocalizations l10n, Map<String, dynamic> field) {
    final name = field['name'] as String? ?? '';
    switch (normalizeDurationFieldType(field['type'] as String?)) {
      case 'statustimes':
        return l10n.durationDateOfStatusTimes(name);
      case 'alarmautofill':
        return l10n.durationDateOfAlarm(name);
      default:
        return name;
    }
  }
}
