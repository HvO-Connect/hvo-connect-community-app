import 'package:app/src/role-checker/permission_table.dart';
import 'package:flutter/material.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/saver/protocol_template_creation_related/local_template_saver.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/field_handler/parser/field_parser.dart';
import 'package:app/components/saver/protocol_template_creation_related/utility_saver.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/orange_info_banner.dart';
import 'package:app/components/field_handler/field_type_handler.dart';
import 'package:app/components/field_handler/field_type_icon_handler.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/app_logger.dart';
import 'package:app/components/category_handler/condition_editor_model.dart';
import 'package:app/components/category_handler/template_conditions.dart';
import 'package:app/components/field_handler/widgets/condition_editor.dart';
import 'package:app/src/db/database_service.dart';


class EditProtocolTemplateCategoryPage extends StatefulWidget {
  final String templateId;
  final Map<String, dynamic> category;
  final List<String> nameFieldOfProtocol;
  final String language;
  final bool approvalProcess;
  final int index;
  final Future<void> Function(Map<String, dynamic> copiedCategory)? onCategoryDuplicated;

  final bool readOnly;
  final bool? editInExpertModeForRequest;
  const EditProtocolTemplateCategoryPage({
    super.key,required this.templateId, required this.category, required this.index, required this.nameFieldOfProtocol, required this.language, required this.approvalProcess, this.onCategoryDuplicated,
    this.readOnly = false,
    this.editInExpertModeForRequest,
  });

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

  bool _fieldsInitialized = false;

  late VisibilityRule? _categoryVisibility = VisibilityRule.tryFromJson(widget.category['Visibility']);
  // All categories of the stored template.
  List<dynamic> _templateSchema = const [];
  List<ConversionWarning> _conversionWarnings = const [];

  // Conversion warnings of this category.
  List<ConversionWarning> get _categoryWarnings {
    final fieldIds = {for (final field in fields) field.id};
    return _conversionWarnings.where((warning) => fieldIds.contains(warning.targetId)).toList();
  }

  @override
  void initState() {
    super.initState();
    nameController.text = widget.category['Name'] ?? '';
    _loadTemplateContext();
  }

  Future<void> _loadTemplateContext() async {
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('protocol_templates');
      final template = await box.get(widget.templateId);
      if (!mounted || template == null) return;
      setState(() {
        _templateSchema = List<dynamic>.from(template['Schema'] as List? ?? const []);
        _conversionWarnings = openConversionWarnings(template['ConversionWarnings'], _templateSchema);
      });
    } catch (e) {
      AppLogger.e('Error loading template for conditions: $e');
    }
  }

  Future<void> _markConversionWarningsDone(Set<ConversionWarning> done) async {
    await localSaver.removeConversionWarningsLocally(widget.templateId, done);
    if (!mounted) return;
    await executeWriteOperations(
      context: context,
      firstFunction: updateCategoryOnBackend,
      secondFunction: updateCategoryInLocalDatabase,
      title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
      errorMessage: AppLocalizations.of(context)!.settingsSaveError,
      showDialogPopup: true,
    );
  }

  TemplateConditionIndex _conditionIndex() {
    final count = _templateSchema.length > widget.index ? _templateSchema.length : widget.index + 1;
    return TemplateConditionIndex([
      for (var index = 0; index < count; index++)
        if (index == widget.index)
          EditorCategory(
            name: nameController.text.trim(),
            visibility: _categoryVisibility,
            fields: [
              for (final field in fields)
                EditorField(
                  id: field.id,
                  name: field.name,
                  type: field.type,
                  visibility: field.visibility,
                  mandatoryOffIf: field.mandatoryOffIf,
                ),
            ],
          )
        else if (index < _templateSchema.length && _templateSchema[index] is Map)
          EditorCategory.fromJson(_templateSchema[index] as Map)
        else
          const EditorCategory(name: '', fields: []),
    ]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_fieldsInitialized) {
      final elements = widget.category['Elements'] ?? [];
      fields.addAll(FieldParser.parseFields(elements, context));
      _fieldsInitialized = true;
    }
  }

  Future<void> updateCategoryOnBackend() async {
    final updatedCategoryElements = fields.map((field) => field.toTemplateJson()).toList();

    try {
      await backendSaver.updateCategoryOnBackend(
        templateId: widget.templateId,
        index: widget.index,
        name: nameController.text.trim(),
        nameFieldOfProtocol: widget.nameFieldOfProtocol,
        elements: updatedCategoryElements,
        visibility: _categoryVisibility?.toJson(),
        editInExpertMode: widget.editInExpertModeForRequest,
      );
    } catch (e) {
      throw Exception("Could not be safed: $e");
    }
  }


  Future<void> updateCategoryInLocalDatabase() async {
    final updatedCategory = {
      'Name': nameController.text.trimLeft(),
      'Elements': fields.map((field) => field.toTemplateJson()).toList(),
      if (_categoryVisibility != null) 'Visibility': _categoryVisibility!.toJson(),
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
    if (mounted) await _loadTemplateContext();
  }

  // Conditions on the deleted field are removed in all categories.
  Future<void> deleteField(int index) async {
    final removedFieldIds = {fields[index].id};
    final usages = _conditionIndex().usagesOf(removedFieldIds);

    final confirm = await showUnfocusingDialog<bool>(
      context: context,
      builder: (context) => BaseConfirmationDialog(
        title: AppLocalizations.of(context)!.deleteFieldTitle,
        content: [
          AppLocalizations.of(context)!.deleteFieldContent,
          if (usages > 0) AppLocalizations.of(context)!.conditionsUsedWarning(usages),
        ].join('\n\n'),
        confirmText: AppLocalizations.of(context)!.confirm,
        cancelText: AppLocalizations.of(context)!.cancel,
        onConfirm: () => Navigator.pop(context, true),
        onCancel: () => Navigator.pop(context, false),
      ),
    );

    if (confirm != true) return;
    final removedFieldId = fields[index].id;
    setState(() {
      fields.removeAt(index);
      widget.nameFieldOfProtocol.removeWhere((id) => id == removedFieldId);
      for (final field in fields) {
        field.visibility = visibilityWithoutTriggers(field.visibility, removedFieldIds);
        field.mandatoryOffIf = withoutTriggers(field.mandatoryOffIf, removedFieldIds);
      }
      _categoryVisibility = visibilityWithoutTriggers(_categoryVisibility, removedFieldIds);
    });

    if (usages == 0) return;
    await localSaver.removeConditionsOnFieldsLocally(widget.templateId, removedFieldIds);
    if (!mounted) return;
    await executeWriteOperations(
      context: context,
      firstFunction: updateCategoryOnBackend,
      secondFunction: updateCategoryInLocalDatabase,
      title: AppLocalizations.of(context)!.titleSaveToBackendAndLocalDbFailed,
      errorMessage: AppLocalizations.of(context)!.settingsSaveError,
      showDialogPopup: true,
    );
  }

  Future<void> _openCategoryVisibility() async {
    final index = _conditionIndex();
    VisibilityRule? pending = _categoryVisibility;

    await showUnfocusingDialog(
      context: context,
      builder: (dialogContext) => BaseDialog(
        title: AppLocalizations.of(dialogContext)!.conditionsVisibility,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(dialogContext)!.conditionsCategoryHint,
              style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                color: Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 16),
            VisibilityRuleEditor(
              initial: _categoryVisibility,
              options: index.triggerOptions(ConditionTarget.category(widget.index), forVisibility: true),
              index: index,
              onChanged: (rule) => pending = rule,
            ),
          ],
        ),
        onClose: () => Navigator.pop(dialogContext),
        onSave: () async {
          setState(() => _categoryVisibility = pending);
          await executeWriteOperations(
            context: dialogContext,
            firstFunction: updateCategoryOnBackend,
            secondFunction: updateCategoryInLocalDatabase,
            title: AppLocalizations.of(dialogContext)!.titleSaveToBackendAndLocalDbFailed,
            errorMessage: AppLocalizations.of(dialogContext)!.settingsSaveError,
            showDialogPopup: true,
          );
          if (dialogContext.mounted) Navigator.pop(dialogContext);
        },
      ),
    );
  }

  Widget _buildFieldConditions(BuildContext context, TemplateField field) {
    final l10n = AppLocalizations.of(context)!;
    final index = _conditionIndex();
    final target = ConditionTarget.field(field.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.conditionsTitle,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        VisibilityRuleEditor(
          initial: field.visibility,
          options: index.triggerOptions(target, forVisibility: true),
          index: index,
          onChanged: (rule) => field.visibility = rule,
        ),
        const SizedBox(height: 8),
        if (field.mandatory)
          MandatoryOffIfEditor(
            initial: field.mandatoryOffIf,
            options: index.triggerOptions(target, forVisibility: false),
            index: index,
            onChanged: (group) => field.mandatoryOffIf = group,
          )
        else
          Text(
            '${l10n.conditionsMandatoryOff} ${l10n.conditionsMandatoryOffOnlyMandatory}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.blueGrey),
          ),
      ],
    );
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

  Future<void> duplicateCategory() async {
    if (widget.onCategoryDuplicated == null) return;

    final confirm = await showUnfocusingDialog<bool>(
      context: context,
      builder: (context) => BaseConfirmationDialog(
        title: AppLocalizations.of(context)!.copyCategoryButton,
        content: AppLocalizations.of(context)!.copyCategoryConfirmContent,
        confirmText: AppLocalizations.of(context)!.confirm,
        cancelText: AppLocalizations.of(context)!.cancel,
        onConfirm: () => Navigator.pop(context, true),
        onCancel: () => Navigator.pop(context, false),
      ),
    );

    if (confirm != true) return;

    final copiedElements = fields.map((field) {
      final index = fields.indexOf(field);

      final json = Map<String, dynamic>.from(field.toJson());
      json['ID'] = 'uid-${DateTime.now().microsecondsSinceEpoch}$index';
      return json;
    }).toList();

    await widget.onCategoryDuplicated!({
      'Name': '${nameController.text.trimLeft()} (${AppLocalizations.of(context)!.copied})',
      'Elements': copiedElements,
    });

    InfoNotification(
      AppLocalizations.of(context)!.copyCategorySuccess,
      Icons.check_circle_outline,
    ).show(context);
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
          actions: [
            if (!widget.readOnly && _categoryWarnings.isNotEmpty)
              ConversionWarningsButton(
                warnings: _categoryWarnings,
                index: _conditionIndex(),
                onDone: _markConversionWarningsDone,
              ),
          ],
        ),
        body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.readOnly) ...[
                  OrangeInfoBanner(
                    child: Row(
                      children: [
                        Icon(Icons.visibility_outlined, size: 18, color: Colors.orange.shade700),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context)!.categoryViewOnlyInfo,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.orange.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ] else ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: _openCategoryVisibility,
                        icon: Icon(_categoryVisibility == null ? Icons.visibility_outlined : Icons.rule),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.blueGrey,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          showFieldCreationDialog();
                        },
                        child: Text(AppLocalizations.of(context)!
                            .protocolTemplateCategoriesAddFieldButton),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                TextField(
                  controller: nameController,
                  readOnly: widget.readOnly,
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
                  child: widget.readOnly
                      ? ListView(
                          children: fields.asMap().entries.map((entry) => _buildFieldCard(entry.key, entry.value)).toList(),
                        )
                      : ReorderableListView(
                          onReorderItem: (oldIndex, newIndex) async {
                            setState(() {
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
                          children: fields.asMap().entries.map((entry) => _buildFieldCard(entry.key, entry.value)).toList(),
                        ),
                ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.only(top: 4),
              child:Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (widget.onCategoryDuplicated != null && !widget.readOnly) ...[
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.blueGrey,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: duplicateCategory,
                        icon: const Icon(Icons.copy),
                      ),
                    ],
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green),
                      onPressed: () async {
                        if (widget.readOnly) {
                          Navigator.pop(context);
                          return;
                        }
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
                          'Elements': fields.map((field) => field.toTemplateJson()).toList(),
                          if (_categoryVisibility != null) 'Visibility': _categoryVisibility!.toJson(),
                        });
                      },
                      icon: const Icon(Icons.arrow_back),
                      label: Text(AppLocalizations.of(context)!.backToCategoryOverview),
                    ),
                  ],
                ),
              ),
              ],
            ),

        ),
      ),
    );
  }

  Widget _buildFieldCard(int index, TemplateField field) {
    final l10n = AppLocalizations.of(context)!;
    final warnings = _conversionWarnings.where((warning) => warning.targetId == field.id).toList();
    final hasConditions = field.visibility != null || field.mandatoryOffIf != null;

    return Card(
      key: ValueKey(field.id),
      child: ListTile(
        key: ValueKey(field.id),
        leading: FieldTypeIcon.getIconForFieldType(field.type),
        title: Text(field.name.isNotEmpty
            ? field.name : l10n.unnamedTemplateTag),
        subtitle: Text('Type: ${field.type}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (warnings.isNotEmpty)
              IconButton(
                tooltip: [
                  l10n.conditionsCheckHint,
                  ...warnings.map((warning) => conversionWarningText(l10n, warning.code)),
                ].join('\n'),
                icon: Icon(Icons.warning_amber_rounded, color: Colors.orange.shade700),
                visualDensity: VisualDensity.compact,
                onPressed: widget.readOnly
                    ? null
                    : () => showConversionWarningsDialog(
                          context,
                          warnings: warnings,
                          index: _conditionIndex(),
                          onDone: _markConversionWarningsDone,
                        ),
              ),
            if (hasConditions)
              Tooltip(
                message: l10n.conditionsTitle,
                child: const Icon(Icons.rule, color: Colors.blueGrey),
              ),
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blueGrey),
              onPressed: widget.readOnly ? null : () => _openFieldEditor(index, field),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
              onPressed: widget.readOnly ? null : () async {
                await deleteField(index);
              },
            ),
          ],
        ),
        onTap: widget.readOnly ? null : () => _openFieldEditor(index, field),
      ),
    );
  }

  Future<void> _openFieldEditor(int index, TemplateField field) async {
    await showUnfocusingDialog(
      context: context,
      builder: (context) {
        return BaseDialog(
          title: AppLocalizations.of(context)!.protocolTemplateEditFieldInCategoryHeader,
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              field.onMandatoryChanged = () => setDialogState(() {});
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  field.buildFieldEditor(context),
                  const Divider(height: 32),
                  _buildFieldConditions(context, field),
                ],
              );
            },
          ),
          enableSearch: false,
          onSave: () async {
            if (!field.mandatory) field.mandatoryOffIf = null;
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
        );
      },
    );
    field.onMandatoryChanged = null;
    if (mounted) setState(() {});
  }
}
