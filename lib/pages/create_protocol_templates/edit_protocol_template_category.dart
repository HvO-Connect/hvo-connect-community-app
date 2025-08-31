import 'package:app/src/role-checker/permission_table.dart';
import 'package:flutter/material.dart';
import 'package:app/components/role_widget.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/saver/protocol_template_creation_related/local_template_saver.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/field_handler/parser/field_parser.dart';
import 'package:app/components/saver/protocol_template_creation_related/utility_saver.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/field_handler/field_type_handler.dart';
import 'package:app/components/field_handler/field_type_icon_handler.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:app/components/dialog_helper.dart';

class EditProtocolTemplateCategoryPage extends StatefulWidget {
  final String templateId;
  final Map<String, dynamic> category;
  final List<String> nameFieldOfProtocol;
  final String language;
  final bool approvalProcess;
  final int index;
  const EditProtocolTemplateCategoryPage({super.key,required this.templateId, required this.category, required this.index, required this.nameFieldOfProtocol, required this.language, required this.approvalProcess});

  @override
  State<EditProtocolTemplateCategoryPage> createState() =>
      _EditProtocolTemplateCategoryPageState();
}

class _EditProtocolTemplateCategoryPageState
    extends State<EditProtocolTemplateCategoryPage> {
  bool showNotch = false;
  final BackendTemplateSaver backendSaver = BackendTemplateSaver();
  final LocalTemplateSaver localSaver = LocalTemplateSaver();

  late final String templateId;
  final TextEditingController nameController = TextEditingController();
  Map<String, dynamic>? category;
  final List<TemplateField> fields = [];

  @override
  void initState() {
    super.initState();
    nameController.text = widget.category['Name'] ?? '';
    //final elements = widget.category['Elements'] ?? [];
    //fields.addAll(FieldParser.parseFields(elements, context));
    //loadFields(); maybe some day needed to get independent from categoriePage
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (fields.isEmpty) {
      final elements = widget.category['Elements'] ?? [];
      fields.addAll(FieldParser.parseFields(elements, context));
    }
  }

  Future<void> updateCategoryOnBackend() async {
    final updatedCategoryElements = fields.map((field) => field.toJson()).toList();

    try {
      await backendSaver.updateCategoryOnBackend(
        templateId: widget.templateId,
        index: widget.index,
        name: nameController.text.trim(),
        nameFieldOfProtocol: widget.nameFieldOfProtocol,
        elements: updatedCategoryElements,
      );
    } catch (e) {
      throw Exception("Could not be safed: $e");
    }
  }


  Future<void> updateCategoryInLocalDatabase() async {
    final updatedCategory = {
      'Name': nameController.text.trimLeft(),
      'Elements': fields.map((field) => field.toJson()).toList(),
    };

    try {
      await localSaver.updateCategoryInTemplate(
        templateId: widget.templateId,
        index: widget.index,
        updatedCategory: updatedCategory,
      );
    } catch (e) {
      throw Exception("Could not be safed: $e");
    }
  }

  Future<void> deleteField(int index) async {
    final confirm = await showUnfocusingDialog<bool>(
      context: context,
      builder: (context) => BaseConfirmationDialog(
        title: AppLocalizations.of(context)!.deleteFieldTitle,
        content: AppLocalizations.of(context)!.deleteFieldContent,
        confirmText: AppLocalizations.of(context)!.confirm,
        cancelText: AppLocalizations.of(context)!.cancel,
        onConfirm: () => Navigator.pop(context, true),
        onCancel: () => Navigator.pop(context, false),
      ),
    );

    if (confirm == true) {
      setState(() {
        fields.removeAt(index);
      });

      await executeWriteOperations(
        context: context,
        firstFunction: updateCategoryOnBackend,
        secondFunction: updateCategoryInLocalDatabase,
        title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
        errorMessage: AppLocalizations.of(context)!.settingsSaveError,
        showDialogPopup: true,
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  void addField(TemplateField field) {
    setState(() {
      fields.add(field);
    });
  }

  Future<void> showFieldCreationDialog() async {
    await showUnfocusingDialog(
      context: context,
      builder: (context) {
        return BaseDialog(
          title: AppLocalizations.of(context)!.protocolTemplateChooseFieldType,
          content: getFieldTypeTiles(
            context: context,
            onFieldCreated: (field) {
              addField(field);
            },
            updateOperations: () async {
              await executeWriteOperations(
                context: context,
                title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
                showDialogPopup: true,
                  errorMessage: AppLocalizations.of(context)!.settingsSaveError
              );
            },
          ),
          enableSearch: true,
          searchCriteria: (widget, query) {
            if (widget is ListTile) {
              final title = widget.title as Text?;
              return title?.data?.toLowerCase().contains(query.toLowerCase()) ?? false;
            }
            return false;
          },
          onClose: () {
            Navigator.pop(context);
          },
        );
      },
    );
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return RoleWidget(
      requiredPermission: [Permission.writeTemplates],
      blockContent: false,
      child: Scaffold(
        resizeToAvoidBottomInset: !kIsWeb,
        appBar: AppBar(
          title: Text(
            (nameController.text).isEmpty
                ? AppLocalizations.of(context)!
                .protocolTemplateCategoriesCategoryName
                : nameController.text,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton(
                      //style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      onPressed: () {
                        showFieldCreationDialog();
                      },
                      child: Text(AppLocalizations.of(context)!
                          .protocolTemplateCategoriesAddFieldButton),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!
                        .protocolTemplateCategoriesCategoryName,
                    border: const OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.done,
                  onEditingComplete: () async {
                    await executeWriteOperations(
                        context: context,
                        firstFunction: updateCategoryOnBackend,
                        secondFunction: updateCategoryInLocalDatabase,
                        title: AppLocalizations.of(context)!
                            .titleSaveToBackendAndLocalDbFailed,
                        errorMessage: AppLocalizations.of(context)!
                            .settingsSaveError,
                        showDialogPopup: true);
                      FocusScope.of(context).unfocus();
                  },
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ReorderableListView(
                    onReorder: (oldIndex, newIndex) async {
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        final item = fields.removeAt(oldIndex);
                        fields.insert(newIndex, item);
                      });
                      await executeWriteOperations(
                          context: context,
                          firstFunction: updateCategoryOnBackend,
                          secondFunction: updateCategoryInLocalDatabase,
                          title: AppLocalizations.of(context)!
                              .titleSaveToBackendAndLocalDbFailed,
                          errorMessage: AppLocalizations.of(context)!
                              .settingsSaveError,
                          showDialogPopup: true);
                    },
                    children: fields.asMap().entries.map((entry) {
                      final index = entry.key;
                      final field = entry.value;

                      return Card(
                        key: ValueKey(field.id),
                        child: ListTile(
                          key: ValueKey(field.id),
                          leading: FieldTypeIcon.getIconForFieldType(field.type),
                          title: Text(field.name.isNotEmpty
                              ? field.name : AppLocalizations.of(context)!.unnamedTemplateTag),
                          subtitle: Text('Type: ${field.type}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blueGrey),
                                onPressed: () async {
                                  await showUnfocusingDialog(
                                    context: context,
                                    builder: (context) {
                                      return BaseDialog(
                                        title: AppLocalizations.of(context)!.protocolTemplateEditFieldInCategoryHeader,
                                        content: field.buildFieldEditor(context),
                                        enableSearch: false,
                                        onSave: () async {
                                          fields[index] = field;
                                          await executeWriteOperations(
                                            context: context,
                                            firstFunction: updateCategoryOnBackend,
                                            secondFunction: updateCategoryInLocalDatabase,
                                            title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
                                            errorMessage: AppLocalizations.of(context)!.settingsSaveError,
                                            showDialogPopup: true,
                                          );
                                          setState(() {});
                                          Navigator.pop(context);
                                        },
                                        onClose: () {
                                          Navigator.pop(context);
                                        },
                                      );
                                    },
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
                                onPressed: () async {
                                  await deleteField(index);
                                },
                              ),
                            ],
                          ),
                          onTap: () async {
                            await showUnfocusingDialog(
                              context: context,
                              builder: (context) {
                                return BaseDialog(
                                  title: AppLocalizations.of(context)!.protocolTemplateEditFieldInCategoryHeader,
                                  content: field.buildFieldEditor(context),
                                  enableSearch: false,
                                  onSave: () async {
                                    fields[index] = field;
                                    await executeWriteOperations(
                                      context: context,
                                      firstFunction: updateCategoryOnBackend,
                                      secondFunction: updateCategoryInLocalDatabase,
                                      title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
                                      errorMessage: AppLocalizations.of(context)!.settingsSaveError,
                                      showDialogPopup: true,
                                    );
                                    setState(() {});
                                    Navigator.pop(context);
                                  },
                                  onClose: () {
                                    Navigator.pop(context);
                                  },
                                );
                              },
                            );
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green),
                      onPressed: () async {
                        await executeWriteOperations(
                            context: context,
                            firstFunction: updateCategoryOnBackend,
                            secondFunction: updateCategoryInLocalDatabase,
                            title: AppLocalizations.of(context)!
                                .titleSaveToBackendAndLocalDbFailed,
                            errorMessage: AppLocalizations.of(context)!
                                .settingsSaveError,
                            showDialogPopup: false);
                        Navigator.pop(context, {
                          'Name': nameController.text.trimLeft(),
                          'Elements':
                              fields.map((field) => field.toJson()).toList(),
                        });
                      },
                      icon: const Icon(Icons.arrow_back),
                      label: Text(AppLocalizations.of(context)!.backToCategoryOverview),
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
