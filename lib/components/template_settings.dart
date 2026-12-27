import 'dart:convert';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/permissions_and_groups.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/saver/protocol_template_creation_related/local_template_saver.dart';
import 'package:app/pages/create_protocol_templates/overview_protocol_templates.dart';
import 'package:app/src/db/database_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/orange_info_banner.dart';
import '../src/role-checker/group.dart';
import 'notification_bar.dart';

class ProtocolTemplateSettingsContent extends StatefulWidget {
  final String templateId;
  final String initialLanguage;
  final bool initialApprovalProcess;
  final bool initialAllowSharing;
  final List<String> initialGroupIds;
  final ValueChanged<Map<String, dynamic>> onChanged;
  final bool readOnly;

  const ProtocolTemplateSettingsContent({
    super.key,
    required this.initialLanguage,
    required this.initialApprovalProcess,
    this.initialAllowSharing = false,
    required this.initialGroupIds,
    required this.onChanged,
    required this.templateId,
    this.readOnly = false,
  });

  @override
  _ProtocolTemplateSettingsContentState createState() => _ProtocolTemplateSettingsContentState();
}

class _ProtocolTemplateSettingsContentState extends State<ProtocolTemplateSettingsContent> {
  final databaseService = DatabaseService();
  final PermissionAndGroupHandler permissionAndGroupHandler = PermissionAndGroupHandler();
  late String _selectedLanguage;
  List<Group> _allGroups = [];
  late Set<String> _selectedGroupIds;
  late bool _approvalProcess;
  late bool _allowSharing;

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
    _selectedLanguage = _normalizeLanguageCode(widget.initialLanguage);
    _approvalProcess = widget.initialApprovalProcess;
    _allowSharing = widget.initialAllowSharing;
    _selectedGroupIds = widget.initialGroupIds.toSet();
    _loadAvailableGroups();
  }

  // Reduces a language code to a supported one, e.g. "de-DE" to "de".
  String _normalizeLanguageCode(String raw) {
    final base = raw.trim().toLowerCase().split(RegExp(r'[-_]')).first;
    final supported = _languageItems.map((item) => item.value).toSet();
    return supported.contains(base) ? base : 'de';
  }

  Future<void> _loadAvailableGroups() async {
    final List<Group> fromApi = await permissionAndGroupHandler.getGroupsWithHierarchyAndWriteTemplates();

    final Map<String, Group> byId = {};
    for (final g in fromApi) {
      byId[g.id] = g;
    }

    setState(() {
      _allGroups = byId.values.toList();
    });
  }

  Map<String, dynamic> getSettings() {
    return {
      "Language": _selectedLanguage,
      "ApprovalProcess": _approvalProcess,
      "AllowSharing": _allowSharing,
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
      "AllowSharing": originalTemplate["AllowSharing"] ?? false,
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
      final result = await FilePicker.saveFile(
        dialogTitle: 'Export Template as JSON',
        fileName: fullFileName,
        bytes: bytes,
      );

      if (result != null) {
        SuccessNotification(
          AppLocalizations.of(context)!.successExportingTemplate,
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


  Future<void> _copyTemplateToMyGroups() async {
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

    if (!mounted) return;
    if (_allGroups.isEmpty || originalTemplateRaw == null) {
      ErrorNotification(
        AppLocalizations.of(context)!.errorcopyingGroup,
        Icons.error_outline,
      ).show(context);
      return;
    }

    try {
      final Map<String, dynamic> originalTemplate = Map<String, dynamic>.from(originalTemplateRaw);
      final List<String> allowedGroupIds = _allGroups.map((g) => g.id).toList();

      final newTemplate = transformExistingTemplateForPost(originalTemplate, allowedGroupIds);

      final newTemplateId = await BackendTemplateSaver().createAndSaveTemplate(context, newTemplate);
      await LocalTemplateSaver().saveTemplateInitialLocally(newTemplate, newTemplateId);

      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => OverviewProtocolTemplatesPage()),
      );
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(
        AppLocalizations.of(context)!.errorcopyingGroup,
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
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 16.0, top: 12.0),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.white,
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
                        _allGroups.map((g) => g.id).toList();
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
          if (widget.readOnly) ...[
            OrangeInfoBanner(
              child: Row(
                children: [
                  Icon(Icons.lock_outline, color: Colors.orange.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.predefinedSettingsLockedInfo,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (!widget.readOnly) ...[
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
                  initialValue: _selectedLanguage,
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

          buildSectionCard(
            AppLocalizations.of(context)!.templateSettingsAllowSharingLabel,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.templateSettingsAllowSharingInfo,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: Text(
                    AppLocalizations.of(context)!.templateSettingsAllowSharingLabel,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  value: _allowSharing,
                  onChanged: widget.readOnly
                      ? null
                      : (val) {
                          setState(() => _allowSharing = val);
                          _notifyChange();
                        },
                ),
              ],
            ),
          ),

          buildSectionCard(
            AppLocalizations.of(context)!.profileGroupAndRoleTitle,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.protocolTemplateSettingsGroups,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.red,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
                ..._allGroups.map((g) {
                  final id = g.id;
                  final name = g.name;
                  return CheckboxListTile(
                    title: Text(name),
                    value: _selectedGroupIds.contains(id),
                    onChanged: (checked) {
                      if (checked == false && _selectedGroupIds.length == 1) {
                        ErrorNotification(
                          AppLocalizations.of(context)!.templateMustHaveAtLeastOneGroup,
                          Icons.error_outline,
                        ).show(context);
                        return;
                      }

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
                }),
              ],
            ),
          ),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                icon: const Icon(Icons.copy_all),
                label: Text(AppLocalizations.of(context)!.copyTemplateToMyGroups),
                onPressed: _copyTemplateToMyGroups,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
