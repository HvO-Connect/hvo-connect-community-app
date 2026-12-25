import 'package:app/components/app_logger.dart';
import 'package:app/components/transfer_offline_protocols.dart';
import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/category_handler/template_conditions.dart';
import 'package:app/components/field_handler/category_field_handler.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:app/components/notifier/category_change_notifier.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/components/field_handler/widgets/base_field_widget.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/saver/protocol_template_fill_related/backend_protocol_saver.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/components/protocol_offline_saver.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:app/components/address_book/address_take_over_button.dart';
import 'package:app/components/address_book/protocol_address.dart';

Route _createRoute(Widget page, {required bool slideFromRight}) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionDuration: const Duration(milliseconds: 150),
    reverseTransitionDuration: const Duration(milliseconds: 150),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final begin = slideFromRight ? const Offset(1.0, 0.0) : const Offset(-1.0, 0.0);
      const end = Offset.zero;
      final tween = Tween(begin: begin, end: end)
          .chain(CurveTween(curve: Curves.easeInOut));
      return SlideTransition(
        position: animation.drive(tween),
        child: child,
      );
    },
  );
}

class FieldsFillableTemplatePage extends StatefulWidget {
  final String templateId;
  // Template in the version of the protocol.
  final Map<String, dynamic> template;
  final Category category;
  final int categoryIndex;
  final List<Category> categories;
  final Map<String, dynamic>? publishedProtocol;
  final bool isEvaluationMode;
  final bool isWatchMode;
  final bool? isSubgroup;
  final String localTemplateId;
  final String groupId;

  const FieldsFillableTemplatePage({
    super.key,
    required this.templateId,
    required this.template,
    required this.category,
    required this.categoryIndex,
    required this.categories,
    this.publishedProtocol,
    this.isEvaluationMode = false,
    this.isWatchMode = false,
    this.isSubgroup = false,
    this.localTemplateId = '',
    required this.groupId,
  });

  @override
  State<FieldsFillableTemplatePage> createState() =>
      _FieldsFillableTemplatePageState();
}

class _FieldsFillableTemplatePageState
    extends State<FieldsFillableTemplatePage> {
  List<BaseFieldWidget> fields = [];
  bool isLoading = true;
  bool isSending = false;
  TextEditingController commentController = TextEditingController();
  final BackendTemplateSaver backendSaver = BackendTemplateSaver();
  final offlineProtocolSaver = OfflineProtocolSaver();
  final databaseService = DatabaseService();

  final ItemScrollController _fieldScrollController = ItemScrollController();

  // Conditions of the template version.
  late final TemplateConditions _conditions = TemplateConditions.fromSchema(
    widget.template['templateModel']['Schema'] as List<dynamic>,
  );

  // Names of all fields, used as labels.
  late final Map<String, String> _fieldNames = {
    for (final category in widget.template['templateModel']['Schema'] as List<dynamic>)
      for (final element in (category['Elements'] as List<dynamic>?) ?? const [])
        if (element is Map) (element['ID'] ?? '').toString(): (element['Name'] ?? '').toString(),
  };

  // All addresses filled in in the protocol.
  List<ProtocolAddressSource> _protocolAddresses(String excludeFieldId) {
    final l10n = AppLocalizations.of(context)!;
    return protocolAddressSources(
      categories: widget.categories,
      fieldNames: _fieldNames,
      excludeFieldId: excludeFieldId,
      addressFallbackLabel: l10n.protocolTemplateFieldsAddress,
      personalDataFallbackLabel: l10n.protocolTemplateFieldsPersonalData,
    );
  }

  @override
  void initState() {
    super.initState();
    commentController.text = widget.category.comment;
    loadFieldsData();
  }

  Future<void> loadFields() async {
    try {
      Map<String, dynamic>? templateData;
      if (widget.template != null) {
        templateData = widget.template;
      }
      if (templateData != null) {
        await combineTemplateAndProtocolFields(templateData);
      } else {
        AppLogger.e("Template mit Id ${widget.templateId} not found");
      }
    } catch (e) {
      AppLogger.e("error: $e");
    }
  }

  Future<void> combineTemplateAndProtocolFields(dynamic templateData) async {
    _conditions.apply(widget.categories);

    final schema = templateData['templateModel']['Schema'] as List<dynamic>;
    final templateElements =
        (schema[widget.categoryIndex]['Elements'] as List<dynamic>?) ?? [];
    final protocolElements =
        widget.category.elements.map((field) => field.toJson()).toList();

    final categoryFieldBuilder = CategoryFieldBuilder(
      protocolElements: protocolElements,
      templateElements: templateElements,
    );
    if (widget.isEvaluationMode || widget.isWatchMode){
      setState(() {
        fields = categoryFieldBuilder.buildReadableFields(widget.category);
      });
    }else{
      setState(() {
        fields = categoryFieldBuilder.buildFields(widget.templateId, widget.groupId, widget.category);
      });
    }
  }

  Future<void> loadFieldsData() async {
    setState(() {
      isLoading = true;
    });
    try {
      await loadFields();
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  int? _visibleNeighbourIndex(int step) {
    for (var index = widget.categoryIndex + step; index >= 0 && index < widget.categories.length; index += step) {
      if (widget.categories[index].isVisible) return index;
    }
    return null;
  }

  bool isFieldHiddenByRuleset(String fieldId) {
    for (final field in widget.category.elements) {
      if (field.id == fieldId) {
        return field.hiddenByRuleset;
      }
    }
    return false;
  }

  Future<void> handleSendProtocol() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Future.delayed(Duration.zero);
    if (!mounted) return;

    setState(() {
      isSending = true;
    });

    final backendOk = await context.read<OnlineStatusNotifier>().checkBackendReachable();

    try {
      if (backendOk){
        if (widget.localTemplateId != ''){
          await TransferOfflineProtocols().performTransfer(widget.localTemplateId);
        }
        await BackendProtocolSaver().performProtocolSend(
            context, widget.templateId, widget.publishedProtocol?['id'], widget.categories, localTemplateId: widget.localTemplateId, groupId: widget.groupId);
      }else{
        await offlineProtocolSaver.saveProtocolOffline(context, true, widget.categories, widget.templateId, localTemplateId: widget.localTemplateId, groupId: widget.groupId, template: widget.template);
      }
    } catch (e) {
      AppLogger.e("Error while sending protocol: $e");
    } finally {
      setState(() {
        isSending = false;
      });
    }
  }

  void _syncFieldWidgetsFromCategory() {
    final categoryFieldsById = {
      for (final field in widget.category.elements) field.id: field,
    };

    for (final fieldWidget in fields) {
      final categoryField = categoryFieldsById[fieldWidget.id];
      if (categoryField == null) continue;

      fieldWidget.mandatoryDeactivatedByRuleset =
          categoryField.mandatoryDeactivatedByRuleset;
    }
  }

  // Conditions can affect fields in every category.
  Widget buildFieldItem(BaseFieldWidget field, String safeDelimiter, MandatoryStatusNotifier notifier) {
    return KeyedSubtree(
      key: ValueKey(field.id),
      child: ProtocolAddressScope(
      sources: _protocolAddresses,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 0.0),
        child: widget.isEvaluationMode || field is! FillableFieldWidget
            ? field.buildFieldWidget(context)
            : field.buildFieldWidget(
          context,
              (newValue) async {
            List<String> values;
            if (newValue.contains(safeDelimiter)) {
              values = newValue
                  .split(safeDelimiter)
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
            } else {
              final trimmed = newValue.trim();
              values = trimmed.isEmpty ? [] : [trimmed];
            }

            final fieldToUpdate = widget.category.elements
                .firstWhere(
                  (element) => element.id == field.id,
              orElse: () => throw Exception(
                "Field ${field.id} not found in category",
              ),
            );

            final bool canTriggerConditions =
                fieldToUpdate.type == 'Checkbox' || fieldToUpdate.type == 'YesNo';

            fieldToUpdate.value = values;

            if (canTriggerConditions) {
              _conditions.apply(widget.categories);
              _syncFieldWidgetsFromCategory();
              setState(() {});
              notifier.updateAllStatuses(widget.categories);
            } else {
              notifier.updateOneStatuses(widget.category);
            }

            AppLogger.d(
              "Updated field ${field.id} in category ${widget.categoryIndex} with value: $values",
            );
          },
        ),
      ),
      ),
    );
  }

  Future<void> scrollToFirstMissingMandatory(
      List<BaseFieldWidget> visibleFields,
      ) async {
    final missingIds =
    widget.category.missingMandatoryFieldIds.toSet();

    final targetIndex = visibleFields.indexWhere(
          (field) => missingIds.contains(field.id),
    );

    if (targetIndex < 0) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    if (!_fieldScrollController.isAttached) {
      return;
    }

    await _fieldScrollController.scrollTo(
      index: targetIndex,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
      alignment: 0.08,
    );
  }

  Widget buildMandatoryAppBarAction(List<BaseFieldWidget> visibleFields) {
    final l10n = AppLocalizations.of(context)!;
    final missingCount = widget.category.notFilledButMandatory;
    final allCompleted = missingCount == 0;

    final buttonColor =
        allCompleted ? const Color(0xFF599E5D) : const Color(0xFFE36363);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: IconButton(
        tooltip: allCompleted
            ? l10n.allMandatoryFieldsCompleted
            : missingCount == 1
                ? l10n.oneMandatoryFieldMissing
                : l10n.multipleMandatoryFieldsMissing,
        onPressed: allCompleted
            ? null
            : () => scrollToFirstMissingMandatory(visibleFields),
        style: IconButton.styleFrom(
          backgroundColor: buttonColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: buttonColor,
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        icon: allCompleted
            ? const Icon(Icons.check)
            : Badge(
                backgroundColor: Colors.white,
                textColor: buttonColor,
                label: Text('$missingCount'),
                child: const Icon(Icons.warning_amber_rounded),
              ),
      ),
    );
  }

  Widget buildMandatoryQuickActions(
      List<BaseFieldWidget> visibleFields,
      ) {
    final l10n = AppLocalizations.of(context)!;

    final missingCount = widget.category.notFilledButMandatory;
    final allCompleted = missingCount == 0;

    final statusColor = allCompleted
        ? Colors.green
        : Theme.of(context).colorScheme.error;

    final buttonColor = allCompleted
        ? const Color(0xFF599E5D)
        : const Color(0xFFE36363);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  allCompleted
                      ? Icons.check_circle_outline
                      : Icons.warning_amber_rounded,
                  color: statusColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.mandatoryFieldsTitle,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            Text(
              '$missingCount',
              style: Theme.of(context)
                  .textTheme
                  .displaySmall
                  ?.copyWith(
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              allCompleted
                  ? l10n.allMandatoryFieldsCompleted
                  : missingCount == 1
                  ? l10n.oneMandatoryFieldMissing
                  : l10n.multipleMandatoryFieldsMissing,
            ),

            const SizedBox(height: 18),

            IconButton(
              onPressed: allCompleted
                  ? null
                  : () => scrollToFirstMissingMandatory(
                visibleFields,
              ),
              style: IconButton.styleFrom(
                backgroundColor: buttonColor,
                foregroundColor: Colors.white,

                disabledBackgroundColor: buttonColor,
                disabledForegroundColor: Colors.white,

                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              icon: Icon(
                allCompleted
                    ? Icons.check
                    : Icons.arrow_downward,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 800;
    const String safeDelimiter = "\u241EDELIM\u241E";
    final notifier = Provider.of<MandatoryStatusNotifier>(context);
    final onlineStatus = context.watch<OnlineStatusNotifier>();
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final previousIndex = _visibleNeighbourIndex(-1);
    final nextIndex = _visibleNeighbourIndex(1);

    final visibleFields = fields
        .where((field) => !isFieldHiddenByRuleset(field.id))
        .toList();

    final hasSidebarWidth = MediaQuery.of(context).size.width - 32 >= 600;
    final showMandatoryAppBarAction = !hasSidebarWidth &&
        !widget.isEvaluationMode &&
        !widget.isWatchMode;

    return RoleWidget(
        requiredPermission: [Permission.writeProtocols,Permission.readTemplates],
        allPermissionsRequired: true,
        child: Scaffold(
          extendBody: true,
      resizeToAvoidBottomInset: !kIsWeb,
      appBar: AppBar(
        automaticallyImplyLeading: !isWideScreen,
        title: Text(widget.category.name,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (showMandatoryAppBarAction)
            buildMandatoryAppBarAction(visibleFields),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, kIsWeb ? bottomInset : 0),
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : visibleFields.isEmpty
                  ? Center(
                child: Text(
                  AppLocalizations.of(context)!.noFieldsMessage,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              )
                  : LayoutBuilder(
                builder: (context, constraints) {
                  final showSidebar = hasSidebarWidth &&
                      !widget.isEvaluationMode &&
                      !widget.isWatchMode;

                  final fieldList = ScrollablePositionedList.separated(
                    itemScrollController: _fieldScrollController,
                    padding: const EdgeInsets.only(bottom: 150),
                    itemCount: visibleFields.length,
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 12);
                    },
                    itemBuilder: (context, index) {
                      return buildFieldItem(
                        visibleFields[index],
                        safeDelimiter,
                        notifier,
                      );
                    },
                  );

                  if (!showSidebar) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 750,
                        ),
                        child: fieldList,
                      ),
                    );
                  }

                  return Align(
                    alignment: Alignment.topLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 1080,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: fieldList,
                          ),
                          const SizedBox(width: 24),
                          SizedBox(
                            width: 200,
                            child: buildMandatoryQuickActions(
                              visibleFields,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (widget.isEvaluationMode && !widget.isWatchMode)
              RoleWidget(
                requiredPermission: [Permission.manageProtocols, Permission.manageChildGroupProtocols],
                allPermissionsRequired: false,
                blockContent: true,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExpansionTile(
                        title: Text(AppLocalizations.of(context)!.enterComment),
                        children: [
                          const SizedBox(height: 8),
                          TextField(
                            controller: commentController,
                            decoration: InputDecoration(
                              labelText:
                                  AppLocalizations.of(context)!.commentInfo,
                              border: OutlineInputBorder(),
                            ),
                            maxLines: null,
                            onChanged: (newValue) {
                              widget.category.comment = newValue;
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
            else
              if (!widget.isWatchMode && widget.category.comment.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExpansionTile(
                        title: Text(AppLocalizations.of(context)!.watchComment),
                        children: [
                          TextFormField(
                            initialValue: widget.category.comment,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                            enabled: false,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ],
      ),
          bottomNavigationBar: !isWideScreen
              ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: previousIndex != null
                          ? () {
                        final newIndex = previousIndex;
                        if (widget.isEvaluationMode){
                          final target = FieldsFillableTemplatePage(
                            templateId: widget.templateId,
                            template: widget.template,
                            publishedProtocol: widget.publishedProtocol,
                            category: widget.categories[newIndex],
                            categoryIndex: newIndex,
                            categories: widget.categories,
                            isEvaluationMode: true,
                            isWatchMode: widget.isWatchMode,
                            groupId: widget.groupId,
                          );
                          Navigator.pushReplacement(
                            context,
                            _createRoute(target, slideFromRight: false),
                          );
                        }else{
                          final target = FieldsFillableTemplatePage(
                            templateId: widget.templateId,
                            template: widget.template,
                            publishedProtocol: widget.publishedProtocol,
                            category: widget.categories[newIndex],
                            categoryIndex: newIndex,
                            categories: widget.categories,
                            isWatchMode: widget.isWatchMode,
                            isSubgroup: widget.isSubgroup,
                            localTemplateId: widget.localTemplateId,
                            groupId: widget.groupId,
                          );
                          Navigator.pushReplacement(
                            context,
                            _createRoute(target, slideFromRight: false),
                          );
                        }
                      }
                          : null,
                      icon: const Icon(Icons.arrow_back),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey,
                      ),
                      label: Text(AppLocalizations.of(context)!.previousCategory),
                    ),
                    if (nextIndex != null) ...[
                      ElevatedButton.icon(
                        onPressed: () {
                          final newIndex = nextIndex;
                          if (widget.isEvaluationMode){
                            final target = FieldsFillableTemplatePage(
                              templateId: widget.templateId,
                              template: widget.template,
                              publishedProtocol: widget.publishedProtocol,
                              category: widget.categories[newIndex],
                              categoryIndex: newIndex,
                              categories: widget.categories,
                              isEvaluationMode: true,
                              isWatchMode: widget.isWatchMode,
                              groupId: widget.groupId,
                            );
                            Navigator.pushReplacement(
                              context,
                              _createRoute(target, slideFromRight: true),
                            );
                          }else{
                            final target = FieldsFillableTemplatePage(
                              templateId: widget.templateId,
                              template: widget.template,
                              publishedProtocol: widget.publishedProtocol,
                              category: widget.categories[newIndex],
                              categoryIndex: newIndex,
                              categories: widget.categories,
                              isWatchMode: widget.isWatchMode,
                              isSubgroup: widget.isSubgroup,
                              localTemplateId: widget.localTemplateId,
                              groupId: widget.groupId,
                            );
                            Navigator.pushReplacement(
                              context,
                              _createRoute(target, slideFromRight: true),
                            );
                          }
                        },
                        icon: const Icon(Icons.arrow_forward),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey,
                        ),
                        label: Text(AppLocalizations.of(context)!.nextCategory),
                      )
                    ] else ...[
                      ElevatedButton.icon(
                        onPressed: isSending
                            ? null
                            : widget.isEvaluationMode || widget.isWatchMode
                            ? () {
                          Navigator.of(context).pop();
                        }
                            : () => handleSendProtocol(),
                        icon: Icon(widget.isEvaluationMode || widget.isWatchMode
                            ? Icons.arrow_back
                            : Icons.save),
                        label: Text(
                          widget.isEvaluationMode || widget.isWatchMode
                              ? AppLocalizations.of(context)!.backToOverview
                              : AppLocalizations.of(context)!.saveProtocol,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSending ? Colors.grey : Colors.green,
                        ),
                      ),
                    ],
                ],
                ),
              ),
          ) : null,
    ),
    );
  }

}
