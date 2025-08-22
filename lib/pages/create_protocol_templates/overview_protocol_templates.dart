import 'dart:convert';

import 'package:app/components/user_group_loader.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/pages/create_protocol_templates/edit_protocol_templates.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app/components/nav_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/http_request.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/saver/protocol_template_creation_related/local_template_saver.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/saver/protocol_template_creation_related/utility_saver.dart';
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
      final fetchedTemplates = await backendSaver.fetchEditableTemplates(context);
      setState(() {
        templates = fetchedTemplates;
      });
    } catch (e) {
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
      setState(() {
        isLoading = false;
      });
    }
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

  @override
  Widget build(BuildContext context) {
    final localeManager = context.watch<LocaleManager>();
    return RoleWidget(
      requiredPermission: [Permission.writeTemplates, Permission.manageTemplates],
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.protocolTemplates,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        body: RefreshIndicator(
          onRefresh: loadTemplates,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: kIsWeb ? MainAxisAlignment.end: MainAxisAlignment.spaceBetween,
                  children: [
                    if (!kIsWeb) ...[
                      ElevatedButton.icon(
                        icon: const Icon(Icons.file_upload),
                        label: Text(AppLocalizations.of(context)!.importTemplateButton),
                        onPressed: () async {
                          try {
                            final result = await FilePicker.platform.pickFiles(
                              type: FileType.custom,
                              allowedExtensions: ['json'],
                              withData: true,
                            );

                            if (result == null || result.files.single.bytes == null) return;

                            final bytes = result.files.single.bytes!;
                            final jsonString = utf8.decode(bytes);
                            final Map<String, dynamic> importedTemplate = jsonDecode(jsonString);

                            final userGroups = await backendGetter.fetchUserGroup(context);
                            if (userGroups.isEmpty) {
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
                            final newTemplateId = await backendSaver.createAndSaveTemplate(context, newTemplate);
                            await localSaver.saveTemplateInitialLocally(newTemplate, newTemplateId);
                            await Future.delayed(const Duration(seconds: 1));
                            await updateTemplates();
                          } catch (e) {
                            ErrorNotification(
                              AppLocalizations.of(context)!.errorImportingTemplate,
                              Icons.error_outline,
                            ).show(context);
                          }
                        },
                      ),
                    ],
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
                            //"ReadyToPublish": false,
                            "Actions": [],
                            "Schema": []
                          };
                          final templateId = await backendSaver.createAndSaveTemplate(context, jsonTemplate);
                          await localSaver.saveTemplateInitialLocally(jsonTemplate, templateId);

                          await Navigator.push(context,
                              MaterialPageRoute(builder: (context) => EditProtocolTemplatesPage(templateId: templateId)));
                          updateTemplates();
                        }catch(e){
                          debugPrint('error $e');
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
                    itemCount: templates.length,
                    itemBuilder: (context, index) {
                      final template = templates[index];
                      final templateModel = template['templateModel'];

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
                              if ((templateModel['GroupIds'] as List?)?.isNotEmpty == true)
                                Wrap(
                                  spacing: 6,
                                  runSpacing: -8,
                                  children: (templateModel['GroupIds'] as List<dynamic>? ?? [])
                                      .whereType<String>()
                                      .map((groupId) {
                                    final match = groupList.firstWhere(
                                          (g) => g['id'] == groupId,
                                      orElse: () => {},
                                    );
                                    final groupName = match['name'] ?? '–';
                                    return Container(
                                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.group, size: 16, color: Colors.blueGrey),
                                          const SizedBox(width: 4),
                                          Text(
                                            groupName,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Colors.black87,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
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

                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditProtocolTemplatesPage(
                                        templateId: template['id'],
                                      ),
                                    ),
                                  );
                                  updateTemplates();
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
                                onPressed: () async {
                                  await deleteTemplate(template['id'],
                                      AppLocalizations.of(context)!.deleteTemplateConfirmationTitle,
                                      AppLocalizations.of(context)!.deleteTemplateConfirmationContent);
                                },
                              ),
                            ],
                          ),
                          onTap: () async {
                            await localSaver.saveTemplateInitialLocally(templateModel, template['id']);

                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditProtocolTemplatesPage(
                                  templateId: template['id'],
                                ),
                              ),
                            );
                            updateTemplates();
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
        bottomNavigationBar: NavBar(
          shape: showNotch ? const CircularNotchedRectangle() : null,
        ),
      ),
    );
  }
}