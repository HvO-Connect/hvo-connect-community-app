import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/base_dialog.dart';
import 'statistics_tab_header.dart';

// Selection of group and date range.
class GroupAndDateSelector extends StatelessWidget {
  final List<Map<String, dynamic>> groupList;
  final String? selectedGroupId;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool onlyOwnGroups;
  final Function(String?) onGroupSelected;
  final Function(DateTime) onStartDateSelected;
  final Function(DateTime) onEndDateSelected;
  final Function(bool)? onOnlyOwnChanged;

  const GroupAndDateSelector({
    super.key,
    required this.groupList,
    required this.selectedGroupId,
    required this.startDate,
    required this.endDate,
    this.onlyOwnGroups = false,
    required this.onGroupSelected,
    required this.onStartDateSelected,
    required this.onEndDateSelected,
    this.onOnlyOwnChanged,
  });

  void _showGroupSelectionDialog(BuildContext context) async {
    await showUnfocusingDialog(
      context: context,
      builder: (context) {
        return BaseDialog(
          title: AppLocalizations.of(context)!.selectGroupButton,
          enableSearch: true,
          content: groupList.map((group) {
            final id = group['id'].toString();
            final name = group['name']?.toString() ?? '';

            return RadioListTile<String>(
              value: id,
              // ignore: deprecated_member_use
              groupValue: selectedGroupId,
              title: Text(name),
              // ignore: deprecated_member_use
              onChanged: (value) {
                onGroupSelected(value);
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

  Future<void> _pickDate(BuildContext context, {required bool isStart}) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: now,
    );

    if (pickedDate != null) {
      if (isStart) {
        onStartDateSelected(pickedDate);
      } else {
        onEndDateSelected(DateTime(pickedDate.year, pickedDate.month, pickedDate.day, 23, 59, 59, 999));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedGroupName = selectedGroupId == null
        ? null
        : groupList
            .firstWhere(
              (g) => g['id'] == selectedGroupId,
              orElse: () => {'name': ''},
            )['name']
            ?.toString();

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
                AppLocalizations.of(context)!.vehicleTripSelectGroupInfo,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.normal),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.search),
                label: Text(AppLocalizations.of(context)!.selectGroupButton),
                onPressed: () => _showGroupSelectionDialog(context),
              ),
              const SizedBox(height: 16),
              if (selectedGroupId != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.groups, color: Colors.blueGrey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            selectedGroupName ?? '',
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
                      onChanged: onOnlyOwnChanged == null ? null : (bool? v) => onOnlyOwnChanged!(v ?? false),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ],
                )
              else
                Text(AppLocalizations.of(context)!.protocolFillableMultiSelectPlaceholder),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context)!.selectStartDate,
                            style: Theme.of(context).textTheme.titleSmall),
                        TextButton.icon(
                          icon: const Icon(Icons.date_range),
                          label: Text(
                            startDate != null
                                ? LocalDateTimeCodec.formatDate(startDate!)
                                : AppLocalizations.of(context)!.protocolFillableFieldDateSetButton,
                          ),
                          onPressed: () => _pickDate(context, isStart: true),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context)!.selectEndDate,
                            style: Theme.of(context).textTheme.titleSmall),
                        TextButton.icon(
                          icon: const Icon(Icons.date_range),
                          label: Text(
                            endDate != null
                                ? LocalDateTimeCodec.formatDate(endDate!)
                                : AppLocalizations.of(context)!.protocolFillableFieldDateSetButton,
                          ),
                          onPressed: () => _pickDate(context, isStart: false),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Tab for the vehicle trip export.
class VehicleTripExportTab extends StatelessWidget {
  final List<Map<String, dynamic>> groupList;
  final String? selectedGroupId;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool onlyOwnGroups;
  final bool isDownloadingCsv;
  final Function(String?) onGroupSelected;
  final Function(DateTime) onStartDateSelected;
  final Function(DateTime) onEndDateSelected;
  final Function(bool) onOnlyOwnChanged;
  final VoidCallback onDownloadCsv;

  const VehicleTripExportTab({
    super.key,
    required this.groupList,
    required this.selectedGroupId,
    required this.startDate,
    required this.endDate,
    required this.onlyOwnGroups,
    required this.isDownloadingCsv,
    required this.onGroupSelected,
    required this.onStartDateSelected,
    required this.onEndDateSelected,
    required this.onOnlyOwnChanged,
    required this.onDownloadCsv,
  });

  @override
  Widget build(BuildContext context) {
    final canDownload = selectedGroupId != null &&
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
              title: AppLocalizations.of(context)!.vehicleTripCsvExportTab,
              subtitle: AppLocalizations.of(context)!.vehicleTripCsvExportInfo,
              infoParagraphs: [
                AppLocalizations.of(context)!.vehicleTripCsvExportDialogInfo,
                AppLocalizations.of(context)!.statisticsCsvGermanOnly,
              ],
            ),
            const SizedBox(height: 16),
            GroupAndDateSelector(
              groupList: groupList,
              selectedGroupId: selectedGroupId,
              startDate: startDate,
              endDate: endDate,
              onlyOwnGroups: onlyOwnGroups,
              onGroupSelected: onGroupSelected,
              onStartDateSelected: onStartDateSelected,
              onEndDateSelected: onEndDateSelected,
              onOnlyOwnChanged: onOnlyOwnChanged,
            ),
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
