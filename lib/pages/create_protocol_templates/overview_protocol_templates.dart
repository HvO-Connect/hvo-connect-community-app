import 'dart:convert';
import 'dart:typed_data';

import 'package:app/components/app_logger.dart';
import 'package:app/components/user_group_loader.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/pages/create_protocol_templates/edit_protocol_templates.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:app/components/nav_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/http_request.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/saver/protocol_template_creation_related/local_template_saver.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/saver/protocol_template_creation_related/utility_saver.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/pages/create_protocol_templates/predefined_template_library.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/language_notifier.dart';

import '../../src/role-checker/permission_table.dart';

class OverviewProtocolTemplatesPage extends StatefulWidget {
  const OverviewProtocolTemplatesPage({super.key});

  @override
  State<OverviewProtocolTemplatesPage> createState() => _OverviewProtocolTemplatesPage();
}

class _OverviewProtocolTemplatesPage extends State<OverviewProtocolTemplatesPage> {
  bool showNotch = false;
  final HttpRequest apiService = HttpRequest();
  final BackendTemplateSaver backendSaver = BackendTemplateSaver();
  final LocalTemplateSaver localSaver = LocalTemplateSaver();
  final UserGroupLoader backendGetter = UserGroupLoader();
  List<Map<String, dynamic>> templates = [];
  List<Map<String, dynamic>> groupList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTemplatesData();
    loadGroups();
  }

  Future<void> loadGroups() async {
    groupList = await backendGetter.loadGroupsLocal();
  }

  Future<void> loadTemplates() async {
    try {
      final fetchedTemplates = await backendSaver.fetchEditableTemplates(
        context,
        isStillNeeded: () => mounted,
      );
      if (!mounted) return;
      setState(() {
        templates = fetchedTemplates;
      });
    } on RequestCancelledException {
      // Ignored on purpose.
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(
        AppLocalizations.of(context)!.templatesFetchError,
        Icons.error_outline,
      ).show(context);
    }
  }

  Future<void> loadTemplatesData() async {
    setState(() {
      isLoading = true;
    });
    try {
      await loadTemplates();
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Refreshes the template after the editor was closed.
  Future<void> _updateTemplateAfterEditing(String id, dynamic result) async {
    Map<dynamic, dynamic>? model = result?['templateModel'];
    if (model == null) {
      try {
        final coll = await DatabaseService().collection;
        final box = await coll.openSmartMapBox('protocol_templates');
        model = await box.get(id);
      } catch (e) {
        AppLogger.w('Edited template $id could not be read: $e');
      }
    }
    if (model == null || !mounted) return;
    setState(() {
      final idx = templates.indexWhere((t) => t['id'] == id);
      if (idx != -1) {
        templates[idx]['templateModel'] = Map<String, dynamic>.from(model!);
      }
    });
  }

  Future<void> deleteTemplate(String id, String title, String content) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => BaseConfirmationDialog(
        title: title,
        content: content,
        confirmText: AppLocalizations.of(context)!.confirm,
        cancelText: AppLocalizations.of(context)!.cancel,
        onConfirm: () => Navigator.pop(context, true),
        onCancel: () => Navigator.pop(context, false),
      ),
    );
    if (confirm == true) {
      await executeWriteOperations(
          context: context,
          firstFunction: () => backendSaver.deleteTemplateOnBackend(id, context),
          secondFunction: () => localSaver.deleteTemplateLocally(id, 'protocol_templates'),
          title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
          errorMessage: AppLocalizations.of(context)!.deleteTemplateError,
          successMessage: AppLocalizations.of(context)!.templateDeletedSuccessfully,
          showDialogPopup: true
      );
        setState(() {
          templates.removeWhere((template) => template['id'] == id);
        });
    }
  }

  Future<void> updateTemplates() async {
    await loadTemplates();
  }

  Future<void> _importFromFile() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (file == null) return;

      final Uint8List bytes;
      try {
        bytes = await file.readAsBytes();
      } catch (e) {
        AppLogger.e('Error reading picked template file: $e');
        return;
      }
      final jsonString = utf8.decode(bytes);
      final Map<String, dynamic> importedTemplate = jsonDecode(jsonString);

      final userGroups = await backendGetter.fetchUserGroup(context);
      if (userGroups.isEmpty) {
        if (!mounted) return;
        ErrorNotification(
          AppLocalizations.of(context)!.errorFetchingUserInfo,
          Icons.error_outline,
        ).show(context);
        return;
      }

      final newTemplate = {
        "Name": (importedTemplate["Name"] ?? '') + "_IMPORTED",
        "Description": importedTemplate["Description"] ?? '',
        "Language": importedTemplate["Language"] ?? 'en',
        "ApprovalProcess": importedTemplate["ApprovalProcess"] ?? false,
        "NameFieldOfProtocol": importedTemplate["NameFieldOfProtocol"] ?? [],
        "GroupIds": userGroups,
        "Actions": importedTemplate["Actions"] ?? [],
        "Schema": importedTemplate["Schema"] ?? [],
      };
      if (!mounted) return;
      final newTemplateId = await backendSaver.createAndSaveTemplate(context, newTemplate);
      await localSaver.saveTemplateInitialLocally(newTemplate, newTemplateId);
      await Future.delayed(const Duration(seconds: 1));
      await updateTemplates();
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(
        AppLocalizations.of(context)!.errorImportingTemplate,
        Icons.error_outline,
      ).show(context);
    }
  }

  Future<void> _openImportChooser() async {
    final choice = await showUnfocusingDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppLocalizations.of(context)!.importChooserTitle),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'file'),
            child: ListTile(
              leading: const Icon(Icons.folder_open, color: Colors.blueGrey),
              title: Text(AppLocalizations.of(context)!.importFromFileOption),
              subtitle: Text(AppLocalizations.of(context)!.importFromFileOptionSubtitle),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'library'),
            child: ListTile(
              leading: const Icon(Icons.auto_stories, color: Colors.blueGrey),
              title: Text(AppLocalizations.of(context)!.importFromLibraryOption),
              subtitle: Text(AppLocalizations.of(context)!.importFromLibraryOptionSubtitle),
            ),
          ),
        ],
      ),
    );

    if (!mounted || choice == null) return;

    if (choice == 'file') {
      await _importFromFile();
    } else if (choice == 'library') {
      final imported = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (context) => const PredefinedTemplateLibraryPage()),
      );
      if (imported == true) {
        await updateTemplates();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localeManager = context.watch<LocaleManager>();
    return RoleWidget(
      requiredPermission: [Permission.writeTemplates],
      child: Scaffold(
        extendBody: true,
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.protocolTemplates,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        body: isLoading
            ? const Center(
          child: CircularProgressIndicator(),
        )
            : RefreshIndicator(
          onRefresh: loadTemplates,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.file_upload),
                        label: Text(AppLocalizations.of(context)!.importTemplateButton),
                        onPressed: _openImportChooser,
                      ),
                    ElevatedButton(
                      onPressed: () async {
                        try {
                          final userGroups = await backendGetter.fetchUserGroup(context);
                          if (userGroups.isEmpty) {
                            ErrorNotification(
                              AppLocalizations.of(context)!.errorFetchingUserInfo,
                              Icons.error_outline,
                            ).show(context);
                            return;
                          }
                          final currentLocale = localeManager.locale;
                          final jsonTemplate = {
                            "Name": '',
                            "Description": '',
                            "Language": '$currentLocale',
                            "ApprovalProcess": false,
                            "NameFieldOfProtocol" : [],
                            "GroupIds": userGroups,
                            "Actions": [],
                            "Schema": []
                          };
                          final templateId = await backendSaver.createAndSaveTemplate(context, jsonTemplate);
                          await localSaver.saveTemplateInitialLocally(jsonTemplate, templateId);

                          await Navigator.push(context,
                              MaterialPageRoute(builder: (context) => EditProtocolTemplatesPage(templateId: templateId)));
                          await updateTemplates();
                        }catch(e){
                          AppLogger.e('error $e');
                          ErrorNotification(
                            AppLocalizations.of(context)!.databaseInitError,
                          ).show(context);
                        }
                      },
                      child: Text(AppLocalizations.of(context)!.addProtocolTemplateButton),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: templates.isEmpty
                      ? Center(
                    child: Text(
                      AppLocalizations.of(context)!.noTemplatesMessage,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.blueGrey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 120),
                    itemCount: templates.length,
                    itemBuilder: (context, index) {
                      final template = templates[index];
                      final templateModel = template['templateModel'];

                      final ids = (templateModel['GroupIds'] as List?)?.cast<String>() ?? const [];
                      final namesById = {
                        for (final g in groupList)
                          if (g['id'] != null) g['id'] as String: (g['name'] as String? ?? '–')
                      };
                      final matchedIds   = ids.where((id) => namesById.containsKey(id)).toList();
                      final unmatchedIds = ids.where((id) => !namesById.containsKey(id)).toList();
                      final visibleMatched = matchedIds.take(2).toList();
                      final extraUnmatched = unmatchedIds.length;

                      return Card(
                        child: ListTile(
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                templateModel['Name'] ?? AppLocalizations.of(context)!.unnamedTemplateTag,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              if ((template['groupID'] as List?)?.isNotEmpty == true)
                                Wrap(
                                  spacing: 6,
                                  runSpacing: -8,
                                  children: [
                                    if (matchedIds.isEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                        decoration: BoxDecoration(
                                          color: Colors.green.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                                          Icon(Icons.lock_open, size: 16, color: Colors.green),
                                          SizedBox(width: 4),
                                          Text(AppLocalizations.of(context)!.hierarchyTemplateVisibleText, style: TextStyle(fontSize: 13, color: Colors.green)),
                                        ]),
                                      ),

                                    ...visibleMatched.map((id) => Container(
                                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                                        const Icon(Icons.group, size: 16, color: Colors.blueGrey),
                                        const SizedBox(width: 4),
                                        Text(
                                          namesById[id] ?? '–',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ]),
                                    )),

                                    if (extraUnmatched > 0 && matchedIds.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                        decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(8)),
                                        child: Text('+$extraUnmatched', style: const TextStyle(fontSize: 12)),
                                      ),
                                  ],
                                ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blueGrey),
                                onPressed: () async {

                                  await localSaver.saveTemplateInitialLocally(templateModel, template['id']);

                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditProtocolTemplatesPage(
                                        templateId: template['id'],
                                      ),
                                    ),
                                  );

                                  await _updateTemplateAfterEditing(template['id'], result);

                                },
                              ),
                              RoleWidget(requiredPermission: [Permission.manageTemplates],
                                  blockContent: true,
                                  child: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
                                    onPressed: () async {
                                      await deleteTemplate(template['id'],
                                          AppLocalizations.of(context)!.deleteTemplateConfirmationTitle,
                                          AppLocalizations.of(context)!.deleteTemplateConfirmationContent);
                                    },
                                  ),
                              ),
                            ],
                          ),
                          onTap: () async {
                            await localSaver.saveTemplateInitialLocally(templateModel, template['id']);

                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditProtocolTemplatesPage(
                                  templateId: template['id'],
                                ),
                              ),
                            );

                            await _updateTemplateAfterEditing(template['id'], result);

                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          )
        ),
        bottomNavigationBar: NavBar(),
      ),
    );
  }
}