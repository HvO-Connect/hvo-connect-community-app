import 'dart:convert';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/saver/protocol_template_creation_related/local_template_saver.dart';
import 'package:app/pages/create_protocol_templates/overview_protocol_templates.dart';
import 'package:app/src/db/database_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/src/secure_store.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'notification_bar.dart';

class ProtocolTemplateSettingsContent extends StatefulWidget {
  final String templateId;
  final String initialLanguage;
  final bool initialApprovalProcess;
  final List<String> initialGroupIds;
  final ValueChanged<Map<String, dynamic>> onChanged;

  const ProtocolTemplateSettingsContent({
    super.key,
    required this.initialLanguage,
    required this.initialApprovalProcess,
    required this.initialGroupIds,
    required this.onChanged,
    required this.templateId,
  });

  @override
  _ProtocolTemplateSettingsContentState createState() => _ProtocolTemplateSettingsContentState();
}

class _ProtocolTemplateSettingsContentState extends State<ProtocolTemplateSettingsContent> {
  final databaseService = DatabaseService();
  late String _selectedLanguage;
  List<Map<String, dynamic>> _allGroups = [];
  late Set<String> _selectedGroupIds;
  late bool _approvalProcess;

  final List<DropdownMenuItem<String>> _languageItems = [
    DropdownMenuItem(
      value: 'en',
      child: Text('English'),
    ),
    DropdownMenuItem(
      value: 'de',
      child: Text('Deutsch'),
    ),
    DropdownMenuItem(
      value: 'uk',
      child: Text('Українська'),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedLanguage = widget.initialLanguage;
    _approvalProcess = widget.initialApprovalProcess;
    _selectedGroupIds = widget.initialGroupIds.toSet();
    _loadAvailableGroups();
  }

  Future<void> _loadAvailableGroups() async {
    final jsonString = await SecureStore.read(key: 'groupIds');
    if (jsonString != null) {
      final List<dynamic> decoded = jsonDecode(jsonString);
      setState(() {
        _allGroups = decoded
            .map((e) => {
          'id': e['id'] as String,
          'name': e['name'] as String,
        }).toList();
      });
    }
  }

  Map<String, dynamic> getSettings() {
    return {
      "Language": _selectedLanguage,
      "ApprovalProcess": _approvalProcess,
      'GroupIds': _selectedGroupIds.toList(),
    };
  }

  void _notifyChange() {
    widget.onChanged(getSettings());
  }

  Map<String, dynamic> transformExistingTemplateForPost(Map<String, dynamic> originalTemplate, List<String> allowedGroupIds) {
    return {
      "Name": (originalTemplate["Name"] ?? '') + "_COPY",
      "Description": originalTemplate["Description"] ?? '',
      "Language": originalTemplate["Language"] ?? 'en',
      "ApprovalProcess": originalTemplate["ApprovalProcess"] ?? false,
      "NameFieldOfProtocol": originalTemplate["NameFieldOfProtocol"] ?? [],
      "GroupIds": allowedGroupIds,
      "Actions": originalTemplate["Actions"] ?? [],
      "Schema": originalTemplate["Schema"] ?? [],
    };
  }

  String getExportedTemplateName(String originalName) {
    final now = DateTime.now();
    final formattedDate = "${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}";
    return "${originalName}_EXPORTED_$formattedDate";
  }

  Future<void> exportTemplate(Map<String, dynamic> template, String fileName) async {
    final jsonString = const JsonEncoder.withIndent('  ').convert(template);
    final Uint8List bytes = Uint8List.fromList(utf8.encode(jsonString));
    final String fullFileName = "$fileName.json";

    try {
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Export Template as JSON',
        fileName: fullFileName,
        bytes: bytes,
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null) {
        SuccessNotification(
          AppLocalizations.of(context)!.successExportingTemplate,
          Icons.error_outline,
        ).show(context);
      } else {

      }
    } catch (e) {
      ErrorNotification(
        AppLocalizations.of(context)!.errorExportingTemplate,
        Icons.error_outline,
      ).show(context);
    }
  }


  Widget buildSectionCard(String title, Widget child) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!kIsWeb) ...[
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 16.0, top: 12.0),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    textStyle: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  icon: const Icon(Icons.download),
                  label:
                      Text(AppLocalizations.of(context)!.exportTemplateButton),
                  onPressed: () async {
                    final confirm = await showUnfocusingDialog<bool>(
                      context: context,
                      builder: (context) => BaseConfirmationDialog(
                        title:
                            AppLocalizations.of(context)!.exportTemplateButton,
                        content: AppLocalizations.of(context)!
                            .exportTemplateConfirmationContent,
                        confirmText: AppLocalizations.of(context)!.confirm,
                        cancelText: AppLocalizations.of(context)!.cancel,
                        onConfirm: () => Navigator.pop(context, true),
                        onCancel: () => Navigator.pop(context, false),
                      ),
                    );

                    if (confirm != true) return;

                    final coll = await DatabaseService().collection;
                    final box = await coll.openSmartMapBox('protocol_templates');
                    final originalTemplateRaw =
                        await box.get(widget.templateId);

                    if (originalTemplateRaw == null) {
                      ErrorNotification(
                        AppLocalizations.of(context)!.templatesFetchError,
                        Icons.error_outline,
                      ).show(context);
                      return;
                    }

                    final Map<String, dynamic> originalTemplate =
                        Map<String, dynamic>.from(originalTemplateRaw);
                    final List<String> allowedGroupIds =
                        _allGroups.map((g) => g['id'] as String).toList();
                    final exportTemplateMap = transformExistingTemplateForPost(
                        originalTemplate, allowedGroupIds);

                    exportTemplateMap["Name"] = getExportedTemplateName(
                        originalTemplate["Name"] ?? "template");

                    await exportTemplate(
                        exportTemplateMap, exportTemplateMap["Name"]);
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          // Sprache
          buildSectionCard(
            AppLocalizations.of(context)!.language,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.templateSettingsLanguageInfo,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedLanguage,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: _languageItems,
                  onChanged: (newLang) {
                    if (newLang == null) return;
                    setState(() => _selectedLanguage = newLang);
                    _notifyChange();
                  },
                ),
              ],
            ),
          ),

          // Freigabe-Prozess
          buildSectionCard(
            AppLocalizations.of(context)!.protocolTemplateApprovalProcessLabel,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.templateSettingsApprovalProcessInfo,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: Text(
                    AppLocalizations.of(context)!.protocolTemplateApprovalProcessLabel,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  value: _approvalProcess,
                  onChanged: (val) {
                    setState(() => _approvalProcess = val);
                    _notifyChange();
                  },
                ),
              ],
            ),
          ),

          // Gruppen
          buildSectionCard(
            AppLocalizations.of(context)!.profileGroupAndRoleTitle,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.protocolTemplateSettingsGroups,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
                ..._allGroups.map((g) {
                  final id = g['id'] as String;
                  final name = g['name'] as String;
                  return CheckboxListTile(
                    title: Text(name),
                    value: _selectedGroupIds.contains(id),
                    onChanged: (checked) {
                      setState(() {
                        if (checked == true) {
                          _selectedGroupIds.add(id);
                        } else {
                          _selectedGroupIds.remove(id);
                        }
                      });
                      _notifyChange();
                    },
                  );
                }).toList(),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  icon: const Icon(Icons.copy_all),
                  label: Text(AppLocalizations.of(context)!.copyTemplateToMyGroups),
                  onPressed: () async {
                    final confirm = await showUnfocusingDialog<bool>(
                      context: context,
                      builder: (context) => BaseConfirmationDialog(
                        title: AppLocalizations.of(context)!.copyTemplateToMyGroups,
                        content: AppLocalizations.of(context)!.copyTemplateConfirmationContent,
                        confirmText: AppLocalizations.of(context)!.confirm,
                        cancelText: AppLocalizations.of(context)!.cancel,
                        onConfirm: () => Navigator.pop(context, true),
                        onCancel: () => Navigator.pop(context, false),
                      ),
                    );

                    if (confirm != true) return;

                    final coll = await DatabaseService().collection;
                    final box = await coll.openSmartMapBox('protocol_templates');
                    final originalTemplateRaw = await box.get(widget.templateId);

                    if (_allGroups.isEmpty || originalTemplateRaw == null) {
                      ErrorNotification(
                        AppLocalizations.of(context)!.errorcopyingGroup,
                        Icons.error_outline,
                      ).show(context);
                      return;
                    }

                    try {
                      final Map<String, dynamic> originalTemplate = Map<String, dynamic>.from(originalTemplateRaw);
                      final List<String> allowedGroupIds = _allGroups.map((g) => g['id'] as String).toList();

                      final newTemplate = transformExistingTemplateForPost(originalTemplate, allowedGroupIds);

                      final newTemplateId = await BackendTemplateSaver().createAndSaveTemplate(context, newTemplate);
                      await LocalTemplateSaver().saveTemplateInitialLocally(newTemplate, newTemplateId);

                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => OverviewProtocolTemplatesPage()),
                      );
                    } catch (e) {
                      ErrorNotification(
                        AppLocalizations.of(context)!.errorcopyingGroup,
                      ).show(context);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
