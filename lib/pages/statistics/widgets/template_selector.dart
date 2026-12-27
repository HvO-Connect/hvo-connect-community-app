import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/base_dialog.dart';

// Selection of template and date range.
class TemplateAndDateSelector extends StatelessWidget {
  final List<Map<String, dynamic>> templates;
  final List<Map<String, dynamic>> groupList;
  final String? selectedTemplateId;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool onlyOwnGroups;
  final Function(String?) onTemplateSelected;
  final Function(DateTime) onStartDateSelected;
  final Function(DateTime) onEndDateSelected;
  final Function(bool)? onOnlyOwnChanged;

  const TemplateAndDateSelector({
    super.key,
    required this.templates,
    required this.groupList,
    required this.selectedTemplateId,
    required this.startDate,
    required this.endDate,
    this.onlyOwnGroups = false,
    required this.onTemplateSelected,
    required this.onStartDateSelected,
    required this.onEndDateSelected,
    this.onOnlyOwnChanged,
  });

  void _showTemplateSelectionDialog(BuildContext context) async {
    await showUnfocusingDialog(
      context: context,
      builder: (context) {
        return BaseDialog(
          title: AppLocalizations.of(context)!.selectTemplate,
          enableSearch: true,
          content: templates.map((template) {
            final id = template['id'].toString();
            final name = template['templateModel']?['Name'].toString();

            final ownerGroups = (template['ownerGroups'] as List<dynamic>?) ?? [];
            final groupNames = ownerGroups
                .where((g) => g is Map && (g['name'] ?? '') != '')
                .map((g) => (g as Map)['name'].toString())
                .toList();
            final ownerGroupName = groupNames.isNotEmpty ? groupNames.join(', ') : '';

            final displayText = ownerGroupName.isNotEmpty ? '$name ($ownerGroupName)' : name;

            return RadioListTile<String>(
              value: id,
              // ignore: deprecated_member_use
              groupValue: selectedTemplateId,
              title: Text(displayText ?? ''),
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

// Selection of a time period.
class PeriodSelector extends StatelessWidget {
  final String title;
  final int periodNumber;
  final DateTime? startDate;
  final DateTime? endDate;
  final Function(DateTime, bool isStart) onDateSelected;

  const PeriodSelector({
    super.key,
    required this.title,
    required this.periodNumber,
    required this.startDate,
    required this.endDate,
    required this.onDateSelected,
  });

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
        onDateSelected(pickedDate, true);
      } else {
        onDateSelected(DateTime(pickedDate.year, pickedDate.month, pickedDate.day, 23, 59, 59, 999), false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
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

