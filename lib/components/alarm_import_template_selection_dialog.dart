import 'package:app/components/app_logger.dart';
import 'package:flutter/material.dart';
import 'package:app/src/db/database_service.dart';
import '../l10n/gen/app_localizations.dart';

class AlarmImportTemplateSelectionDialog extends StatefulWidget {
  final Map<String, String> alarmData;
  final String importSource;

  const AlarmImportTemplateSelectionDialog({
    super.key,
    required this.alarmData,
    required this.importSource,
  });

  @override
  State<AlarmImportTemplateSelectionDialog> createState() =>
      _AlarmImportTemplateSelectionDialogState();
}

class _AlarmImportTemplateSelectionDialogState
    extends State<AlarmImportTemplateSelectionDialog> {
  List<Map<String, dynamic>> availableTemplates = [];
  bool _isLoading = true;
  String? selectedTemplateId;

  @override
  void initState() {
    super.initState();
    loadTemplatesWithAlarmAutofill();
  }

  Future<void> loadTemplatesWithAlarmAutofill() async {
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('fillable_protocol_templates');
      final allKeys = await box.getAllKeys();

      final templatesWithAlarmAutofill = <Map<String, dynamic>>[];

      for (final key in allKeys) {
        final templateData = await box.get(key);
        if (templateData == null) continue;

        final template = Map<String, dynamic>.from(templateData);
        final schema = template['templateModel']['Schema'] as List<dynamic>?;

        if (schema != null) {
          bool hasAlarmAutofillField = false;

          for (var category in schema) {
            final elements = category['Elements'] as List<dynamic>?;
            if (elements != null) {
              for (var element in elements) {
                if (element['Type'] == 'AlarmAutofill') {
                  hasAlarmAutofillField = true;
                  break;
                }
              }
            }
            if (hasAlarmAutofillField) break;
          }

          if (hasAlarmAutofillField) {
            templatesWithAlarmAutofill.add(template);
          }
        }
      }

      setState(() {
        availableTemplates = templatesWithAlarmAutofill;
        _isLoading = false;
      });
    } catch (e) {
      AppLogger.e('Error loading templates: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget buildAlarmDataPreview() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blueGrey.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: Colors.grey[700]),
              const SizedBox(width: 8),
              Text(
                '${AppLocalizations.of(context)!.autoimportRecievedDataFromService} ${widget.importSource}:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...widget.alarmData.entries.map((entry) {
            if (entry.value.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${entry.key}: ',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: const TextStyle(color: Colors.black87),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget buildTemplateList() {
    if (availableTemplates.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(Icons.warning_amber_rounded, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context)!.autoimportNoTemplatesWithAlarmAutofillField,
                style: TextStyle(fontSize: 16, color: Colors.blueGrey, fontStyle: FontStyle.italic),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      itemCount: availableTemplates.length,
      itemBuilder: (context, index) {
        final template = availableTemplates[index];
        final templateId = template['id'] ?? template['ID'];
        final templateName = template['templateModel']['Name'] ?? 'Unnamed Template';
        final isSelected = selectedTemplateId == templateId;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          elevation: isSelected ? 4 : 1,
          color: isSelected ? Colors.blue[50] : null,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isSelected ? Colors.blueGrey : Colors.grey[300],
              child: Icon(
                Icons.description,
                color: isSelected ? Colors.white : Colors.grey[600],
              ),
            ),
            title: Text(
              templateName,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            trailing: isSelected
                ? const Icon(Icons.check_circle, color: Colors.blueGrey)
                : null,
            onTap: () {
              setState(() {
                selectedTemplateId = templateId;
              });
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16.0),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 600,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.autoimportTitleSelectTempateForImport,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () => Navigator.of(context).pop(null),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),

              Flexible(
                child: _isLoading
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            buildAlarmDataPreview(),
                            const SizedBox(height: 16),
                            Text(
                              AppLocalizations.of(context)!.autoimportContentChooseTemplate,
                              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
                            ),
                            const SizedBox(height: 12),
                            buildTemplateList(),
                          ],
                        ),
                      ),
              ),

              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(null),
                    child: Text(AppLocalizations.of(context)!.cancel),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: (selectedTemplateId == null || availableTemplates.isEmpty)
                        ? null
                        : () {
                            Navigator.of(context).pop(selectedTemplateId);
                          },
                    child: Text(AppLocalizations.of(context)!.saveAsDraft),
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

