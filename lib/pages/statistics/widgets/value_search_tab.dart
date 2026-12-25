import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/base_dialog.dart';
import 'statistics_cards.dart';
import 'statistics_tab_header.dart';
import 'statistics_info_card.dart';

// Tab for the value search.
class ValueSearchTab extends StatelessWidget {
  final List<Map<String, dynamic>> templates;
  final List<Map<String, dynamic>> groupList;
  final String? valueSearchTemplateId;
  final String? valueSearchFieldId;
  final String? valueSearchFieldName;
  final String? valueSearchFieldType;
  final Map<String, dynamic>? valueSearchFieldData;
  final String? valueSearchValue;
  final DateTime? valueSearchStartDate;
  final DateTime? valueSearchEndDate;
  final bool isLoadingStats;
  final Map<String, dynamic>? valueSearchResults;
  final List<Map<String, dynamic>> searchableFields;
  final bool isLoadingFields;
  final bool onlyOwnGroups;
  final Function(String?) onTemplateSelected;
  final Function(String?, String?, String?, Map<String, dynamic>?) onFieldSelected;
  final Function(String?) onValueSelected;
  final Function(DateTime) onStartDateSelected;
  final Function(DateTime) onEndDateSelected;
  final Function(bool) onOnlyOwnChanged;
  final VoidCallback onSearch;
  final VoidCallback onLoadMore;
  final String kEmptyValueSentinel = '__EMPTY__';

  const ValueSearchTab({
    super.key,
    required this.templates,
    required this.groupList,
    required this.valueSearchTemplateId,
    required this.valueSearchFieldId,
    required this.valueSearchFieldName,
    required this.valueSearchFieldType,
    required this.valueSearchFieldData,
    required this.valueSearchValue,
    required this.valueSearchStartDate,
    required this.valueSearchEndDate,
    required this.isLoadingStats,
    required this.valueSearchResults,
    required this.searchableFields,
    required this.isLoadingFields,
    required this.onlyOwnGroups,
    required this.onTemplateSelected,
    required this.onFieldSelected,
    required this.onValueSelected,
    required this.onStartDateSelected,
    required this.onEndDateSelected,
    required this.onOnlyOwnChanged,
    required this.onSearch,
    required this.onLoadMore,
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
              groupValue: valueSearchTemplateId,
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

  List<Map<String, dynamic>> _sortedSearchableFields() {
    final sorted = [...searchableFields];
    sorted.sort((a, b) {
      final aActive = a['activeInCurrentVersion'] as bool? ?? true;
      final bActive = b['activeInCurrentVersion'] as bool? ?? true;
      if (aActive != bActive) return aActive ? -1 : 1;
      return (a['name'] as String? ?? '').compareTo(b['name'] as String? ?? '');
    });
    return sorted;
  }

  void _showFieldSelectionDialog(BuildContext context) async {
    await showUnfocusingDialog(
      context: context,
      builder: (context) {
        return BaseDialog(
          title: AppLocalizations.of(context)!.statsSelectField,
          enableSearch: true,
          content: _sortedSearchableFields().map((field) {
            final isActive = field['activeInCurrentVersion'] as bool? ?? true;
            final lastSeenVersion = field['lastSeenVersion'];
            final tagLabel = isActive
                ? AppLocalizations.of(context)!.statsFieldActiveTag
                : '${AppLocalizations.of(context)!.statsFieldHistoricalTag}'
                    '${lastSeenVersion != null ? ' v$lastSeenVersion' : ''}';

            return RadioListTile<String>(
              value: field['id'],
              // ignore: deprecated_member_use
              groupValue: valueSearchFieldId,
              title: Text(
                field['name'],
                style: isActive ? null : const TextStyle(color: Colors.grey),
              ),
              subtitle: Text(field['type'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
              secondary: Chip(
                label: Text(tagLabel, style: const TextStyle(fontSize: 11)),
                backgroundColor: isActive ? Colors.green.shade100 : Colors.orange.shade100,
                labelStyle: TextStyle(color: isActive ? Colors.green.shade900 : Colors.orange.shade900),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              // ignore: deprecated_member_use
              onChanged: (value) {
                onFieldSelected(value, field['name'], field['type'], field);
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

  void _showValuePickerDialog(BuildContext context) async {
    if (valueSearchFieldType == null || valueSearchFieldData == null) return;

    final type = valueSearchFieldType!.toLowerCase();

    if (type == 'singleselect' || type == 'multiselect') {
      _showSelectValuePickerDialog(context);
    } else if (type == 'yesno') {
      _showYesNoValuePickerDialog(context);
    } else if (type == 'checkbox') {
      _showCheckboxValuePickerDialog(context);
    } else if (type == 'text' || type == 'processnumber') {
      _showTextValuePickerDialog(context);
    }
  }

  void _showSelectValuePickerDialog(BuildContext context) async {
    final options = (valueSearchFieldData?['options'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .toList() ?? [];
    final allowsOwnText = valueSearchFieldData?['ownText'] as bool? ?? false;

    await showUnfocusingDialog(
      context: context,
      builder: (context) {
        return BaseDialog(
          title: AppLocalizations.of(context)!.statsFieldValues,
          enableSearch: true,
          content: [
            RadioListTile<String>(
              value: kEmptyValueSentinel,
              // ignore: deprecated_member_use
              groupValue: valueSearchValue,
              title: Text('${AppLocalizations.of(context)!.search}: (${AppLocalizations.of(context)!.statsEmptyValue.toLowerCase()})'),
              // ignore: deprecated_member_use
              onChanged: (value) {
                onValueSelected(value);
                Navigator.pop(context, value);
              },
            ),
            ...options.map((option) => RadioListTile<String>(
              value: option,
              // ignore: deprecated_member_use
              groupValue: valueSearchValue,
              title: Text(option),
              // ignore: deprecated_member_use
              onChanged: (value) {
                onValueSelected(value);
                Navigator.pop(context, value);
              },
            )),
            if (allowsOwnText)
              ListTile(
                leading: const Icon(Icons.edit_note),
                title: Text(AppLocalizations.of(context)!.statsFieldOwnTextOption),
                onTap: () {
                  Navigator.pop(context);
                  _showTextValuePickerDialog(context);
                },
              ),
          ],
          searchCriteria: (widget, query) {
            if (widget is RadioListTile<String>) {
              final title = widget.title as Text?;
              final text = title?.data ?? '';
              return text.toLowerCase().contains(query.toLowerCase());
            }
            return widget is ListTile;
          },
          onClose: () => Navigator.pop(context),
        );
      },
    );
  }

  void _showYesNoValuePickerDialog(BuildContext context) async {
    await showUnfocusingDialog(
      context: context,
      builder: (context) {
        return BaseDialog(
          title: AppLocalizations.of(context)!.statsFieldValues,
          content: [
            RadioListTile<String>(
              value: kEmptyValueSentinel,
              // ignore: deprecated_member_use
              groupValue: valueSearchValue,
              title: Text('${AppLocalizations.of(context)!.search}: (${AppLocalizations.of(context)!.statsEmptyValue.toLowerCase()})'),
              // ignore: deprecated_member_use
              onChanged: (value) {
                onValueSelected(value);
                Navigator.pop(context, value);
              },
            ),
            RadioListTile<String>(
              value: 'true',
              // ignore: deprecated_member_use
              groupValue: valueSearchValue,
              title: Text(AppLocalizations.of(context)!.yesOption),
              // ignore: deprecated_member_use
              onChanged: (value) {
                onValueSelected(value);
                Navigator.pop(context, value);
              },
            ),
            RadioListTile<String>(
              value: 'false',
              // ignore: deprecated_member_use
              groupValue: valueSearchValue,
              title: Text(AppLocalizations.of(context)!.noOption),
              // ignore: deprecated_member_use
              onChanged: (value) {
                onValueSelected(value);
                Navigator.pop(context, value);
              },
            ),
          ],
          onClose: () => Navigator.pop(context),
        );
      },
    );
  }

  void _showCheckboxValuePickerDialog(BuildContext context) async {
    await showUnfocusingDialog(
      context: context,
      builder: (context) {
        return BaseDialog(
          title: AppLocalizations.of(context)!.statsFieldValues,
          content: [
            RadioListTile<String>(
              value: 'true',
              // ignore: deprecated_member_use
              groupValue: valueSearchValue,
              title: Text(AppLocalizations.of(context)!.yesOption),
              // ignore: deprecated_member_use
              onChanged: (value) {
                onValueSelected(value);
                Navigator.pop(context, value);
              },
            ),
            RadioListTile<String>(
              value: 'false',
              // ignore: deprecated_member_use
              groupValue: valueSearchValue,
              title: Text(AppLocalizations.of(context)!.noOption),
              // ignore: deprecated_member_use
              onChanged: (value) {
                onValueSelected(value);
                Navigator.pop(context, value);
              },
            ),
          ],
          onClose: () => Navigator.pop(context),
        );
      },
    );
  }

  void _showTextValuePickerDialog(BuildContext context) async {
    final textController = TextEditingController(text: valueSearchValue ?? '');

    await showUnfocusingDialog(
      context: context,
      builder: (context) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;

        final dialog = AlertDialog(
          scrollable: true,
          title: Text(AppLocalizations.of(context)!.statsFieldValues),
          content: Padding(
            padding: EdgeInsets.only(bottom: kIsWeb ? bottomInset : 0),
            child: TextField(
              controller: textController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.search,
                border: const OutlineInputBorder(),
              ),
              autofocus: true,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                onValueSelected(kEmptyValueSentinel);
                Navigator.pop(context);
              },
              child: Text('${AppLocalizations.of(context)!.search}: (${AppLocalizations.of(context)!.statsEmptyValue.toLowerCase()})'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                onValueSelected(textController.text.trim());
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.okOption),
            ),
          ],
        );

        return kIsWeb
            ? MediaQuery(
                data: MediaQuery.of(context).copyWith(viewInsets: EdgeInsets.zero),
                child: dialog,
              )
            : dialog;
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
              title: AppLocalizations.of(context)!.statsFieldValues,
              subtitle: AppLocalizations.of(context)!.statsFieldValuesSubtitle,
              csvComingSoon: true,
              infoParagraphs: [
                AppLocalizations.of(context)!.statsFieldValuesInfo,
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
                      if (valueSearchTemplateId != null)
                        Row(
                          children: [
                            const Icon(Icons.description, color: Colors.blueGrey),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                templates.firstWhere((t) => t['id'] == valueSearchTemplateId)['templateModel']['Name'],
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        )
                      else
                        Text(AppLocalizations.of(context)!.protocolFillableMultiSelectPlaceholder),
                      if (valueSearchTemplateId != null) ...[
                        const SizedBox(height: 8),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(AppLocalizations.of(context)!.onlyShowOwnGroups),
                          value: onlyOwnGroups,
                          onChanged: (v) => onOnlyOwnChanged(v ?? false),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (valueSearchTemplateId != null) ...[
              const SizedBox(height: 12),
              if (!isLoadingFields && searchableFields.isEmpty)
                StatisticsInfoCard(text: AppLocalizations.of(context)!.valueSearchNoFields)
              else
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
                            AppLocalizations.of(context)!.statsSelectField,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            icon: isLoadingFields
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.list),
                            label: Text(valueSearchFieldName ?? AppLocalizations.of(context)!.statsSelectField),
                            onPressed: isLoadingFields ? null : () => _showFieldSelectionDialog(context),
                          ),
                          if (valueSearchFieldType != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                'Typ: $valueSearchFieldType',
                                style: const TextStyle(fontSize: 13, color: Colors.blueGrey, fontWeight: FontWeight.w500),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
            if (valueSearchFieldId != null) ...[
              const SizedBox(height: 12),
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
                          AppLocalizations.of(context)!.statsFieldValues,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.edit),
                          label: Text(
                            valueSearchValue == null
                                ? AppLocalizations.of(context)!.protocolFillableMultiSelectPlaceholder
                                : (valueSearchValue == kEmptyValueSentinel ? '(${AppLocalizations.of(context)!.statsEmptyValue.toLowerCase()})' : valueSearchValue!),
                          ),
                          onPressed: () => _showValuePickerDialog(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            if (valueSearchFieldId != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${AppLocalizations.of(context)!.selectStartDate} / ${AppLocalizations.of(context)!.selectEndDate} ${AppLocalizations.of(context)!.optional}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextButton.icon(
                                icon: const Icon(Icons.date_range),
                                label: Text(
                                  valueSearchStartDate != null
                                      ? LocalDateTimeCodec.formatDate(valueSearchStartDate!)
                                      : AppLocalizations.of(context)!.selectStartDate,
                                ),
                                onPressed: () => _pickDate(context, isStart: true),
                              ),
                            ),
                            Expanded(
                              child: TextButton.icon(
                                icon: const Icon(Icons.date_range),
                                label: Text(
                                  valueSearchEndDate != null
                                      ? LocalDateTimeCodec.formatDate(valueSearchEndDate!)
                                      : AppLocalizations.of(context)!.selectEndDate,
                                ),
                                onPressed: () => _pickDate(context, isStart: false),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.search),
                label: Text(AppLocalizations.of(context)!.statsFindFieldValue),
                onPressed: (valueSearchTemplateId != null &&
                    valueSearchFieldId != null &&
                    valueSearchValue != null &&
                    (valueSearchValue == kEmptyValueSentinel || valueSearchValue!.isNotEmpty) &&
                    !isLoadingStats)
                    ? onSearch
                    : null,
              ),
            if (isLoadingStats)
              const Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            if (valueSearchResults != null)
              _buildValueSearchResults(context, valueSearchResults!),
          ],
        ),
      ),
    );
  }

  Widget _buildValueSearchResults(BuildContext context, Map<String, dynamic> results) {
    final matchingProtocols = results['matchingProtocols'] as List<dynamic>? ?? [];
    final totalCount = results['totalMatchingProtocols'] as int? ?? 0;
    final hasNextPage = results['hasNextPage'] as bool? ?? false;

    return Column(
      children: [
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.analytics, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        '${AppLocalizations.of(context)!.statsProtocolCount}: $totalCount',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${AppLocalizations.of(context)!.search}: ${results['searchValue'] ?? ''}',
                    style: TextStyle(fontSize: 13, color: Colors.blueGrey, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (matchingProtocols.isEmpty)
          StatisticsInfoCard(text: AppLocalizations.of(context)!.statsNoData)
        else
          ...matchingProtocols.map((protocol) => ProtocolResultCard(
            protocol: protocol,
            templateId: valueSearchTemplateId ?? '',
          )),
        if (hasNextPage)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.arrow_downward),
              label: Text(AppLocalizations.of(context)!.statsLoadMore),
              onPressed: onLoadMore,
            ),
          ),
      ],
    );
  }
}

