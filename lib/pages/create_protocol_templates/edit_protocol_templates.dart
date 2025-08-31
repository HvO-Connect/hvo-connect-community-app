import 'dart:async';
import 'package:app/components/dialog_helper.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:app/components/local_db_deleter.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/components/template_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/http_request.dart';
import 'package:app/pages/create_protocol_templates/edit_protocol_template_category.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/saver/protocol_template_creation_related/utility_saver.dart';
import 'package:app/components/saver/protocol_template_creation_related/local_template_saver.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/field_name_of_protocol_builder.dart';
import 'package:app/src/role-checker/permission_table.dart';

class EditProtocolTemplatesPage extends StatefulWidget {
  final String templateId;
  const EditProtocolTemplatesPage({super.key, required this.templateId});

  @override
  State<EditProtocolTemplatesPage> createState() => _EditProtocolTemplatesPageState();
}

class _EditProtocolTemplatesPageState extends State<EditProtocolTemplatesPage> {
  bool showNotch = false;
  Timer? hideBannerTimer;
  bool firstBuildDone = false;
  final HttpRequest apiService = HttpRequest();
  final databaseService = DatabaseService();
  final BackendTemplateSaver backendSaver = BackendTemplateSaver();
  final LocalTemplateSaver localSaver = LocalTemplateSaver();
  final LocalDatabaseDeleter deleter = LocalDatabaseDeleter();

  late final String templateId;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  List<String> groupIds = [];
  List<Map<String, dynamic>> actions = [];
  List<Map<String, dynamic>> categories = [];
  List<String> nameFieldOfProtocol = [];
  late String language;
  late bool approvalProcess;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    templateId = widget.templateId;
    loadCategories(templateId);
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    hideBannerTimer?.cancel();
    super.dispose();
  }


  Future<void> loadCategories(String templateId) async {
    setState(() {
      isLoading = true;
    });
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('protocol_templates');
      final template = await box.get(templateId);

      if (template != null) {
        final formattedTemplate = Map<String, dynamic>.from(template);
        setState(() {
          nameController.text = template['Name'] ?? '';
          descriptionController.text = template['Description'] ?? '';
          categories = (formattedTemplate['Schema'] as List)
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
          groupIds = List<String>.from(template['GroupIds'] ?? []);
          actions = List<Map<String, dynamic>>.from(template['Actions'] ?? []);
          nameFieldOfProtocol = List<String>.from(template['NameFieldOfProtocol'] ?? []);
          language = template['Language'] ?? 'en';
          approvalProcess = template['ApprovalProcess'] ?? false;
        });

      }
    } catch (e) {
      InfoNotification(
        AppLocalizations.of(context)!.templateCategoryLoadError,
        Icons.error_outline,
      ).show(context);
    }finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> editOrCreateCategory(BuildContext context, [int? index]) async {
    if (index == null) {
      final newCategory = {'Name': '', 'Elements': []};
      setState(() {
        categories.add(newCategory);
      });

      await executeWriteOperations(
        context: context,
        firstFunction: () => backendSaver.updateTemplateOnBackend(
            context: context,
            templateId: templateId,
            name: nameController.text,
            description: descriptionController.text,
            categories: categories,
            groupIds: groupIds,
            actions: actions,
            nameFieldOfProtocol: nameFieldOfProtocol, language: language, approvalProcess: approvalProcess),
        secondFunction: () => localSaver.updateTemplateLocally(
            templateId: templateId,
            name: nameController.text,
            description: descriptionController.text,
            groupIds: groupIds,
            categories: categories,
            nameFieldOfProtocol: nameFieldOfProtocol, language: language, approvalProcess: approvalProcess),
        title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
        showDialogPopup: false,
          errorMessage: AppLocalizations.of(context)!.settingsSaveError
      );

      final updatedCategory = await Navigator.push<Map<String, dynamic>>(
        context,
        MaterialPageRoute(
          builder: (context) => EditProtocolTemplateCategoryPage(
            templateId: templateId,
            category: newCategory,
            nameFieldOfProtocol: nameFieldOfProtocol,
            language: language,
            approvalProcess: approvalProcess,
            index: categories.length - 1,
          ),
        ),
      );
      await loadCategories(templateId);

      if (updatedCategory != null) {
        setState(() {
          categories[categories.length - 1] = updatedCategory;
        });
        await executeWriteOperations(
          context: context,
          firstFunction: () => backendSaver.updateTemplateOnBackend(
              context: context,
              templateId: templateId,
              name: nameController.text,
              description: descriptionController.text,
              categories: categories,
              groupIds: groupIds,
              actions: actions, nameFieldOfProtocol: nameFieldOfProtocol,
              language: language, approvalProcess: approvalProcess),
          secondFunction: () => localSaver.updateTemplateLocally(
              templateId: templateId,
              name: nameController.text,
              description: descriptionController.text,
              groupIds: groupIds,
              categories: categories, nameFieldOfProtocol: nameFieldOfProtocol,
              language: language, approvalProcess: approvalProcess),
          title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
          showDialogPopup: true,
            errorMessage: AppLocalizations.of(context)!.settingsSaveError
        );
      }
    } else {
      final category = categories[index];
      final updatedCategory = await Navigator.push<Map<String, dynamic>>(
        context,
        MaterialPageRoute(
          builder: (context) => EditProtocolTemplateCategoryPage(
            templateId: widget.templateId,
            category: category,
            nameFieldOfProtocol: nameFieldOfProtocol,
            language: language,
            approvalProcess: approvalProcess,
            index: index,
          ),
        ),
      );
      await loadCategories(templateId);

      if (updatedCategory != null) {
        setState(() {
          categories[index] = updatedCategory;
        });
        await executeWriteOperations(
          context: context,
          firstFunction: () => backendSaver.updateTemplateOnBackend(
              context: context,
              templateId: templateId,
              name: nameController.text,
              description: descriptionController.text,
              categories: categories,
              groupIds: groupIds,
              actions: actions, nameFieldOfProtocol: nameFieldOfProtocol,
              language: language, approvalProcess: approvalProcess),
          secondFunction: () => localSaver.updateTemplateLocally(
              templateId: templateId,
              name: nameController.text,
              description: descriptionController.text,
              groupIds: groupIds,
              categories: categories, nameFieldOfProtocol: nameFieldOfProtocol,
              language: language, approvalProcess: approvalProcess),
          title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
          showDialogPopup: true,
            errorMessage: AppLocalizations.of(context)!.settingsSaveError
        );
      }
    }
  }

  Future<void> deleteCategory(int index) async {
    final confirm = await showUnfocusingDialog<bool>(
      context: context,
      builder: (context) =>
          BaseConfirmationDialog(
            title: AppLocalizations.of(context)!.deleteCategoryTitle,
            content: AppLocalizations.of(context)!.deleteCategoryContent,
            confirmText: AppLocalizations.of(context)!.confirm,
            cancelText: AppLocalizations.of(context)!.cancel,
            onConfirm: () => Navigator.pop(context, true),
            onCancel: () => Navigator.pop(context, false),
          ),
    );
    if (confirm == true) {
      setState(() {
        categories.removeAt(index);
      });
      await executeWriteOperations(
        context: context,
        firstFunction: () => backendSaver.updateTemplateOnBackend(
            context: context,
            templateId: templateId,
            name: nameController.text,
            description: descriptionController.text,
            categories: categories,
            groupIds: groupIds,
            actions: actions, nameFieldOfProtocol: nameFieldOfProtocol,
            language: language, approvalProcess: approvalProcess),
        secondFunction: () => localSaver.updateTemplateLocally(
            templateId: templateId,
            name: nameController.text,
            description: descriptionController.text,
            groupIds: groupIds,
            categories: categories, nameFieldOfProtocol: nameFieldOfProtocol,
            language: language, approvalProcess: approvalProcess),
        title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
        showDialogPopup: true,
          errorMessage: AppLocalizations.of(context)!.settingsSaveError
      );
    }
  }

  void showReminderBanner(BuildContext ctx) {
    final messenger = ScaffoldMessenger.of(ctx);

    messenger.hideCurrentMaterialBanner();

    messenger.showMaterialBanner(
      MaterialBanner(
        backgroundColor: Colors.orange.withOpacity(0.1),
        leading: Icon(Icons.info_outline, color: Colors.orange),
        content: Text(
          AppLocalizations.of(ctx)!.templateSettingsReminder,
          style: TextStyle(
            color: Colors.orange[800],
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              messenger.hideCurrentMaterialBanner();
              hideBannerTimer?.cancel();
            },
            child: Icon(Icons.close, color: Colors.orange),
          ),
        ],
      ),
    );
    hideBannerTimer?.cancel();
    hideBannerTimer = Timer(const Duration(seconds: 6), () {
      messenger.hideCurrentMaterialBanner();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!firstBuildDone) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showReminderBanner(context);
      });
      firstBuildDone = true;
    }
    return RoleWidget(
        requiredPermission: [Permission.writeTemplates],
        blockContent: false,
        child: Scaffold(
          resizeToAvoidBottomInset: !kIsWeb,
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.createProtocolTemplatePageTitle,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        body: RefreshIndicator(
          onRefresh: () async => loadCategories(templateId),
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        showUnfocusingDialog(
                          context: context,
                          builder: (ctx) {
                            return BaseDialog(
                              title: AppLocalizations.of(context)!.defineProtocolNameTitle,
                              content: NameFieldOfProtocolEditor(
                                categories: categories,
                                initialSelection: nameFieldOfProtocol,
                                onChanged: (newSelection) {
                                  setState(() {
                                    nameFieldOfProtocol = List.from(newSelection);
                                  });
                                },
                              ),
                              enableSearch: false,
                              onSave: () async {
                                await executeWriteOperations(
                                    context: context,
                                    firstFunction: () => backendSaver.updateTemplateOnBackend(
                                        context: context,
                                        templateId: templateId,
                                        name: nameController.text,
                                        description: descriptionController.text,
                                        categories: categories,
                                        groupIds: groupIds,
                                        actions: actions, nameFieldOfProtocol: nameFieldOfProtocol,
                                        language: language, approvalProcess: approvalProcess),
                                    secondFunction: () => localSaver.updateTemplateLocally(
                                        templateId: templateId,
                                        name: nameController.text,
                                        description: descriptionController.text,
                                        groupIds: groupIds,
                                        categories: categories, nameFieldOfProtocol: nameFieldOfProtocol,
                                        language: language, approvalProcess: approvalProcess),
                                    title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
                                    showDialogPopup: true,
                                    errorMessage: AppLocalizations.of(context)!.settingsSaveError
                                );
                                setState(() {});
                                Navigator.pop(context);
                              },
                              onClose: () => Navigator.pop(context),
                            );
                          },
                        );
                      },
                      child: Text(AppLocalizations.of(context)!.defineProtocolNameButton),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        editOrCreateCategory(context);
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          FocusScope.of(context).unfocus();
                        });
                      },
                      child: Text(AppLocalizations.of(context)!.addCategoryButton),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.protocolTemplateNameLabel,
                    border: const OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.done,
                  onEditingComplete: () async {
                    await executeWriteOperations(
                      context: context,
                      firstFunction: () => backendSaver.updateTemplateOnBackend(
                          context: context,
                          templateId: templateId,
                          name: nameController.text,
                          description: descriptionController.text,
                          categories: categories,
                          groupIds: groupIds,
                          actions: actions, nameFieldOfProtocol: nameFieldOfProtocol,
                          language: language, approvalProcess: approvalProcess),
                      secondFunction: () => localSaver.updateTemplateLocally(
                          templateId: templateId,
                          name: nameController.text,
                          description: descriptionController.text,
                          groupIds: groupIds,
                          categories: categories, nameFieldOfProtocol: nameFieldOfProtocol,
                          language: language, approvalProcess: approvalProcess),
                      title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
                      showDialogPopup: true,
                        errorMessage: AppLocalizations.of(context)!.settingsSaveError
                    );
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      FocusScope.of(context).unfocus();
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.protocolTemplateDescriptionLabel,
                    border: const OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.done,
                  maxLines: 3,
                  onEditingComplete: () async {
                    await executeWriteOperations(
                      context: context,
                      firstFunction: () => backendSaver.updateTemplateOnBackend(
                          context: context,
                          templateId: templateId,
                          name: nameController.text,
                          description: descriptionController.text,
                          categories: categories,
                          groupIds: groupIds,
                          actions: actions, nameFieldOfProtocol: nameFieldOfProtocol,
                          language: language, approvalProcess: approvalProcess),
                      secondFunction: () => localSaver.updateTemplateLocally(
                          templateId: templateId,
                          name: nameController.text,
                          description: descriptionController.text,
                          groupIds: groupIds,
                          categories: categories, nameFieldOfProtocol: nameFieldOfProtocol,
                          language: language, approvalProcess: approvalProcess),
                      title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
                      showDialogPopup: true,
                        errorMessage: AppLocalizations.of(context)!.settingsSaveError
                    );
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      FocusScope.of(context).unfocus();
                    });
                  },
                ),
                const SizedBox(height: 32),
                //Kategorien
                Text(
                  AppLocalizations.of(context)!.protocolTemplateCategories,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ReorderableListView(
                    onReorder: (oldIndex, newIndex) async {
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        final item = categories.removeAt(oldIndex);
                        categories.insert(newIndex, item);
                      });
                      await executeWriteOperations(
                        context: context,
                        firstFunction: () => backendSaver.updateTemplateOnBackend(
                            context: context,
                            templateId: templateId,
                            name: nameController.text,
                            description: descriptionController.text,
                            categories: categories,
                            groupIds: groupIds,
                            actions: actions, nameFieldOfProtocol: nameFieldOfProtocol,
                            language: language, approvalProcess: approvalProcess),
                        secondFunction: () => localSaver.updateTemplateLocally(
                            templateId: templateId,
                            name: nameController.text,
                            groupIds: groupIds,
                            description: descriptionController.text,
                            categories: categories, nameFieldOfProtocol: nameFieldOfProtocol,
                            language: language, approvalProcess: approvalProcess),
                        title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
                        showDialogPopup: true,
                          errorMessage: AppLocalizations.of(context)!.settingsSaveError
                      );
                    },
                    children: categories.asMap().entries.map((entry) {
                      final index = entry.key;
                      final category = entry.value;

                      return Card(
                        key: ValueKey(index),
                        child: ListTile(
                          title: Text(category['Name'] ?? ''),
                          subtitle: Text('${AppLocalizations.of(context)!.fieldCount}: ${category['Elements']?.length ?? 0}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blueGrey),
                                onPressed: () {
                                  editOrCreateCategory(context, index);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
                                onPressed: () async {
                                  await deleteCategory(index);
                                },
                              ),
                            ],
                          ),
                          onTap: () async {
                            editOrCreateCategory(context, index);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              Center(
                child:Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                        onPressed: () async {
                          await showUnfocusingDialog(
                            context: context,
                            builder: (context) {
                              return BaseDialog(
                                title: AppLocalizations.of(context)!.settingsButton,
                                content: ProtocolTemplateSettingsContent(
                                    templateId: widget.templateId,
                                    initialLanguage: language,
                                    initialApprovalProcess: approvalProcess,
                                    initialGroupIds: groupIds,
                                    onChanged: (updatedSettings){
                                      setState(() {
                                        language = updatedSettings["Language"];
                                        approvalProcess = updatedSettings["ApprovalProcess"];
                                        groupIds = List<String>.from(updatedSettings["GroupIds"] as List);
                                      });
                                    },
                                    ),
                                onSave: () async {
                                     await executeWriteOperations(
                                        context: context,
                                        firstFunction: () => backendSaver.updateTemplateOnBackend(
                                            context: context,
                                            templateId: templateId,
                                            name: nameController.text,
                                            description: descriptionController.text,
                                            categories: categories,
                                            groupIds: groupIds,
                                            actions: actions, nameFieldOfProtocol: nameFieldOfProtocol, language: language, approvalProcess: approvalProcess),
                                        secondFunction: () => localSaver.updateTemplateLocally(
                                            templateId: templateId,
                                            name: nameController.text,
                                            groupIds: groupIds,
                                            description: descriptionController.text,
                                            categories: categories, nameFieldOfProtocol: nameFieldOfProtocol, language: language, approvalProcess: approvalProcess),
                                        title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
                                         showDialogPopup: true,
                                       errorMessage: AppLocalizations.of(context)!.settingsSaveError
                                    );
                                    Navigator.pop(context);
                                },
                                enableSearch: false,
                                onClose: () {
                                  Navigator.pop(context);
                                },
                              );
                            },
                          );
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            FocusScope.of(context).unfocus();
                          });
                        },
                        icon: const Icon(Icons.settings),
                        label: Text(AppLocalizations.of(context)!.settingsButton),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        onPressed: () async {
                          //save to backend and local db
                          await executeWriteOperations(
                              context: context,
                              firstFunction: () => backendSaver.updateTemplateOnBackend(
                                  context: context,
                                  templateId: templateId,
                                  name: nameController.text,
                                  description: descriptionController.text,
                                  categories: categories,
                                  groupIds: groupIds,
                                  actions: actions, nameFieldOfProtocol: nameFieldOfProtocol,
                                  language: language, approvalProcess: approvalProcess),
                              secondFunction: () => localSaver.updateTemplateLocally(
                                  templateId: templateId,
                                  name: nameController.text,
                                  description: descriptionController.text,
                                  groupIds: groupIds,
                                  categories: categories, nameFieldOfProtocol: nameFieldOfProtocol,
                                  language: language, approvalProcess: approvalProcess),
                              title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
                              showDialogPopup: true,
                              errorMessage: AppLocalizations.of(context)!.settingsSaveError
                          );
                          await deleter.clearBoxContents('protocol_templates');
                          Navigator.pop(context, {});
                        },
                        icon: const Icon(Icons.save),
                        label: Text(AppLocalizations.of(context)!.saveButton),
                      ),
                    ],
                  ),
              ),
              ],
            ),
          )
        ),
      ),
    );
  }
}

