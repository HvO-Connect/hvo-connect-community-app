import 'package:app/components/transfer_offline_protocols.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/components/field_handler/category_field_handler.dart';
import 'package:app/components/saver/protocol_template_fill_related/fillable_template_saver.dart';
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
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:app/src/role-checker/permission_table.dart';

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
  final Category category;
  final int categoryIndex;
  final List<Category> categories;
  final Map<String, dynamic>? publishedProtocol;
  final bool isEvaluationMode;
  final bool isWatchMode;
  final String localTemplateId;
  final String groupId;

  const FieldsFillableTemplatePage({
    super.key,
    required this.templateId,
    required this.category,
    required this.categoryIndex,
    required this.categories,
    this.publishedProtocol,
    this.isEvaluationMode = false,
    this.isWatchMode = false,
    this.localTemplateId = '',
    required this.groupId,
  });

  @override
  State<FieldsFillableTemplatePage> createState() =>
      _FieldsFillableTemplatePageState();
}

class _FieldsFillableTemplatePageState
    extends State<FieldsFillableTemplatePage> {
  late List<BaseFieldWidget> fields;
  bool isLoading = true;
  bool isSending = false;
  TextEditingController commentController = TextEditingController();
  final BackendTemplateSaver backendSaver = BackendTemplateSaver();
  final offlineProtocolSaver = OfflineProtocolSaver();
  final databaseService = DatabaseService();

  @override
  void initState() {
    super.initState();
    commentController.text = widget.category.comment;
    loadFieldsData();
  }

  Future<void> loadFields() async {
    try {
      Map<String, dynamic>? templateData;
      if (widget.publishedProtocol != null){
        templateData = await FillableTemplateSaver().getTemplateById(widget.templateId, version: widget.publishedProtocol?['protocolModel']['version']);
      }else{
        templateData = await FillableTemplateSaver().getTemplateById(widget.templateId);
      }
      if (templateData != null) {
        await combineTemplateAndProtocolFields(templateData);
      } else {
        debugPrint("Template with Id ${widget.templateId} not found");
      }
    } catch (e) {
      debugPrint("error: $e");
    }
  }

  Future<void> combineTemplateAndProtocolFields(templateData) async {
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
        fields = categoryFieldBuilder.buildFields(widget.category);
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

  Future<void> handleSendProtocol() async {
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
        await offlineProtocolSaver.saveProtocolOffline(context, true, widget.categories, widget.templateId, localTemplateId: widget.localTemplateId, groupId: widget.groupId);
      }
    } catch (e) {
      debugPrint("Error while sending protocol: $e");
    } finally {
      setState(() {
        isSending = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 800;
    const String safeDelimiter = "\u241EDELIM\u241E";
    final notifier = Provider.of<MandatoryStatusNotifier>(context);
    final onlineStatus = context.watch<OnlineStatusNotifier>();
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = screenWidth > 600 ? 2 : 1;
    return RoleWidget(
        requiredPermission: [Permission.writeProtocols,Permission.readTemplates],
        allPermissionsRequired: true,
        child: Scaffold(
      resizeToAvoidBottomInset: !kIsWeb,
      appBar: AppBar(
        automaticallyImplyLeading: !isWideScreen,
        title: Text(widget.category.name,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, kIsWeb ? 16 + bottomInset : 16),
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : fields.isEmpty
                  ? Center(
                child: Text(
                  AppLocalizations.of(context)!.noFieldsMessage,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              )
                  : MasonryGridView.count(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                itemCount: fields.length,
                itemBuilder: (context, index) {
                  final field = fields[index];
                  return KeyedSubtree(
                      key: ValueKey(field.id),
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
                          values = [newValue.trim()];
                        }

                        final fieldToUpdate = widget.category.elements
                            .firstWhere(
                              (element) => element.id == field.id,
                          orElse: () => throw Exception(
                            "Field ${field.id} not found in category",
                          ),
                        );

                        fieldToUpdate.value = values;
                        notifier.updateOneStatuses(widget.category);

                        debugPrint(
                          "Updated field ${field.id} in category ${widget.categoryIndex} with value: $values",
                        );
                      },
                    ),
                  ),
                  );
                },
              ),
            ),
          ),
          if (widget.isEvaluationMode && !widget.isWatchMode)
              RoleWidget(
                requiredPermission: [Permission.manageProtocols],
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
            bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: widget.categoryIndex > 0
                          ? () {
                        int newIndex = widget.categoryIndex - 1;
                        if (widget.isEvaluationMode){
                          final target = FieldsFillableTemplatePage(
                            templateId: widget.templateId,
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
                            category: widget.categories[newIndex],
                            categoryIndex: newIndex,
                            categories: widget.categories,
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
                      label: Text(AppLocalizations.of(context)!.previousCategory),
                    ),
                    if (widget.categoryIndex < widget.categories.length - 1)
                      ElevatedButton.icon(
                        onPressed: () {
                          int newIndex = widget.categoryIndex + 1;
                          if (widget.isEvaluationMode){
                            final target = FieldsFillableTemplatePage(
                              templateId: widget.templateId,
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
                              category: widget.categories[newIndex],
                              categoryIndex: newIndex,
                              categories: widget.categories,
                              groupId: widget.groupId,
                            );
                            Navigator.pushReplacement(
                              context,
                              _createRoute(target, slideFromRight: true),
                            );
                          }
                        },
                        icon: const Icon(Icons.arrow_forward),
                        label: Text(AppLocalizations.of(context)!.nextCategory),
                      )
                    else
                      ElevatedButton.icon(
                        onPressed: isSending
                            ? null
                            : widget.isEvaluationMode
                            ? () {
                          Navigator.of(context).pop();
                        }
                            : () => handleSendProtocol(),
                        icon: Icon(widget.isEvaluationMode
                            ? Icons.arrow_back
                            : Icons.save),
                        label: Text(
                          widget.isEvaluationMode
                              ? AppLocalizations.of(context)!.backToOverview
                              : AppLocalizations.of(context)!.saveProtocol,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSending ? Colors.grey : Colors.green,
                        ),
                      ),
                  ],
                ),
              ),
          ) : null,
    ),
    );
  }

}
