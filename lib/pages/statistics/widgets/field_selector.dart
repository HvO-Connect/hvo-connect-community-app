import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/base_dialog.dart';
import 'statistics_info_card.dart';

// Card with a button that opens the field selection.
class FieldSelectorCard extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> fields;
  final String? selectedFieldId;
  final String? selectedFieldName;
  final bool isLoadingFields;
  final Function(String?, String?) onFieldSelected;
  final String? hint;
  // Shown when the template has no matching field.
  final String? emptyText;

  const FieldSelectorCard({
    super.key,
    required this.title,
    required this.fields,
    required this.selectedFieldId,
    required this.selectedFieldName,
    required this.isLoadingFields,
    required this.onFieldSelected,
    this.hint,
    this.emptyText,
  });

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

  void _showFieldSelectionDialog(BuildContext context) async {
    await showUnfocusingDialog(
      context: context,
      builder: (context) {
        return BaseDialog(
          title: AppLocalizations.of(context)!.statsSelectField,
          enableSearch: true,
          content: _sortedFields().map((field) {
            final isActive = field['activeInCurrentVersion'] as bool? ?? true;

            return RadioListTile<String>(
              value: field['id'],
              // ignore: deprecated_member_use
              groupValue: selectedFieldId,
              title: Text(
                field['name'],
                style: isActive ? null : const TextStyle(color: Colors.grey),
              ),
              subtitle: Text(field['type'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
              secondary: FieldVersionChip(field: field),
              // ignore: deprecated_member_use
              onChanged: (value) {
                onFieldSelected(value, field['name']);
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
    if (emptyText != null && !isLoadingFields && fields.isEmpty) {
      return StatisticsInfoCard(text: emptyText!);
    }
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
              ElevatedButton.icon(
                icon: isLoadingFields
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.list),
                label: Text(selectedFieldName ?? AppLocalizations.of(context)!.statsSelectField),
                onPressed: isLoadingFields ? null : () => _showFieldSelectionDialog(context),
              ),
              if (hint != null) ...[
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hint!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Chip that shows whether a field is current or from an older version.
class FieldVersionChip extends StatelessWidget {
  final Map<String, dynamic> field;

  const FieldVersionChip({super.key, required this.field});

  @override
  Widget build(BuildContext context) {
    final isActive = field['activeInCurrentVersion'] as bool? ?? true;
    final lastSeenVersion = field['lastSeenVersion'];
    final tagLabel = isActive
        ? AppLocalizations.of(context)!.statsFieldActiveTag
        : '${AppLocalizations.of(context)!.statsFieldHistoricalTag}'
            '${lastSeenVersion != null ? ' v$lastSeenVersion' : ''}';

    return Chip(
      label: Text(tagLabel, style: const TextStyle(fontSize: 11)),
      backgroundColor: isActive ? Colors.green.shade100 : Colors.orange.shade100,
      labelStyle: TextStyle(color: isActive ? Colors.green.shade900 : Colors.orange.shade900),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
