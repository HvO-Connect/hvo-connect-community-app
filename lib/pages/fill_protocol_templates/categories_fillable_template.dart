import 'dart:convert';

import 'package:app/components/dialog_helper.dart';
import 'package:app/components/notifier/protocol_evaluation_notifier.dart';
import 'package:app/components/protocol_downloader.dart';
import 'package:app/components/protocol_offline_saver.dart';
import 'package:flutter/material.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/components/saver/protocol_template_fill_related/backend_protocol_saver.dart';
import 'package:app/pages/fill_protocol_templates/fields_fillable_template.dart';
import 'package:hive_ce/src/box_collection/box_collection_stub.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/category_change_notifier.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/components/transfer_offline_protocols.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/user_group_loader.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:app/pages/evaluate_protocols/overview_evaluate_protocols.dart';
import 'package:app/components/http_request.dart';

import '../../components/notification_bar.dart';

class CategoriesFillableTemplatePage extends StatefulWidget {
  final String templateId;
  final int categoryCount;
  final Map<String, dynamic>? publishedProtocol;
  final bool isEvaluationMode;
  final bool isWatchMode;
  final bool isLocalProtocol;
  final String localTemplateId;
  final String groupId;

  const CategoriesFillableTemplatePage({
    super.key,
    required this.templateId,
    required this.categoryCount,
    this.publishedProtocol,
    this.isEvaluationMode = false,
    this.isWatchMode = false,
    this.isLocalProtocol = false,
    this.localTemplateId = '',
    required this.groupId,
  });

  @override
  State<CategoriesFillableTemplatePage> createState() =>
      _CategoriesFillableTemplatePageState();
}

class _CategoriesFillableTemplatePageState
    extends State<CategoriesFillableTemplatePage> {
  bool showNotch = false;
  final databaseService = DatabaseService();
  final offlineProtocolSaver = OfflineProtocolSaver();
  final UserGroupLoader groupLoader = UserGroupLoader();
  final HttpRequest _apiService = HttpRequest();
  late List<Category> categories = [];
  bool isLoading = true;
  bool isSending = false;

  int selectedCategoryIndex = 0;

  String? selectedGroupId;
  List<Map<String, dynamic>> groupList = [];

  @override
  void initState() {
    super.initState();
    loadCategories();
    loadGroups();
  }

  Future<void> loadGroups() async {
    groupList = await groupLoader.loadGroupsLocal();
  }

  Future<void> loadCategories() async {
    setState(() {
      isLoading = true;
    });
    try {
      Map<dynamic, dynamic>? protocol;
      final coll = await DatabaseService().collection;
      final CollectionBox<Map> box;
      if (widget.isLocalProtocol){
        box = await coll.openSmartMapBox('unsafed_protocols');
      }else{
        box = await coll.openSmartMapBox('protocols');
      }
      if (widget.publishedProtocol != null){
        protocol = widget.publishedProtocol?['protocolModel'];
        box.put(widget.templateId, protocol!);

      }else{
        if (widget.isLocalProtocol && widget.localTemplateId != ''){
          protocol = await box.get(widget.localTemplateId);
        }else{
          protocol = await box.get(widget.templateId);
        }
      }

      if (protocol != null) {
        final CollectionBox<Map> templateBox = await coll.openSmartMapBox('fillable_protocol_templates');
        Map<dynamic, dynamic>? protocolTemplate = await templateBox.get(widget.templateId);
        if (protocolTemplate == null){
          try {
            final templateVersion = protocol['version'] ?? 0;
            final response = await _apiService.sendRequest(
              method: HttpMethod.GET,
              endpoint: '/template/${widget.templateId}/$templateVersion',
            );

            final decoded = jsonDecode(response.body);
            if (decoded is List && decoded.isNotEmpty) {
              protocolTemplate = Map<String, dynamic>.from(decoded.first);
            }
          } catch (e){
            ErrorNotification(
              AppLocalizations.of(context)!.oldTemplateError,
              Icons.error_outline,
            ).show(context);
          }
        }

        final templateSchema = protocolTemplate?['templateModel']?['Schema'] as List<dynamic>;

        final Map<String, bool> mandatoryMap = {};
        for (final cat in templateSchema) {
          final elements = cat['Elements'] as List<dynamic>;
          for (final element in elements) {
            final id = element['ID'];
            final isMandatory = element['Mandatory'] ?? false;
            if (id != null) {
              mandatoryMap[id] = isMandatory;
            }
          }
        }

        final schema = protocol['Schema'] as List<dynamic>;
        setState(() {
          categories = schema
              .map((categoryJson) => Category.fromJson(Map<String, dynamic>.from(categoryJson), mandatoryMap))
              .toList();
        });
      }
    } catch (e) {
      categories = [];
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> handleSendProtocol(bool sendAsDraftOnly) async {
    setState(() {
      isSending = true;
    });

    final backendOk = await context.read<OnlineStatusNotifier>().checkBackendReachable();

    try {
      if (backendOk){
        if (widget.localTemplateId != ''){
          await TransferOfflineProtocols().performTransfer(widget.localTemplateId);
        }

        if (sendAsDraftOnly){
          await BackendProtocolSaver().performProtocolSend(context, widget.templateId, widget.publishedProtocol?['id'], categories, sendAsDraftOnly: sendAsDraftOnly, localTemplateId: widget.localTemplateId, groupId: widget.groupId);
        }else{
          await BackendProtocolSaver().performProtocolSend(context, widget.templateId, widget.publishedProtocol?['id'], categories, localTemplateId: widget.localTemplateId, groupId: widget.groupId);
        }
      }else {
        await offlineProtocolSaver.saveProtocolOffline(context, sendAsDraftOnly, categories, widget.templateId, localTemplateId: widget.localTemplateId, groupId: widget.groupId);
      }

    } catch (e) {
      debugPrint("Error while sending protocol: $e");
    } finally {
      setState(() {
        isSending = false;
      });
    }
  }

  Future<void> updateProtocolStatus(String status) async {
    setState(() {
      isSending = true;
    });
    try {
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('protocols');
      final protocolData = await box.get(widget.templateId);

      if (protocolData != null) {
        final updatedSchema = categories.map((category) => category.toJson())
            .toList();
        protocolData['Schema'] = updatedSchema;

        await box.put(widget.templateId, protocolData);
      }

      final success = await BackendProtocolSaver().sendProtocolWithComments(context, widget.publishedProtocol?['id'], categories, status);

      if (success) {
        await box.delete(widget.templateId);
        Provider.of<ProtocolEvaluationNotifier>(context, listen: false).notifyProtocolEvaluationUpdated();

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
              builder: (context) => const OverviewEvaluateProtocolsPage()),
              (route) => false,
        );
      }else{
        setState(() {
          isSending = false;
        });
      }
    }catch (e) {
      setState(() {
        isSending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 800;
    final notifier = Provider.of<MandatoryStatusNotifier>(context);
    final onlineStatus = context.watch<OnlineStatusNotifier>();

    if (!isWideScreen) {
      return RoleWidget(
        requiredPermission: [
          Permission.writeProtocols,
          Permission.readTemplates
        ],
        allPermissionsRequired: true,
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                if (widget.isWatchMode) {
                  Navigator.of(context).pop();
                  return;
                }

                final confirm = await showUnfocusingDialog<bool>(
                  context: context,
                  builder: (context) => BaseConfirmationDialog(
                    title: AppLocalizations.of(context)!.dialogTitleAbortProtocol,
                    content: AppLocalizations.of(context)!.dialogTextAbortProtocol,
                    confirmText: AppLocalizations.of(context)!.confirm,
                    cancelText: AppLocalizations.of(context)!.cancel,
                    onConfirm: () => Navigator.of(context).pop(true),
                    onCancel: () => Navigator.of(context).pop(false),
                  ),
                );

                if (confirm == true) {
                  Navigator.of(context).pop();
                }
              },
            ),
            title: Text(
              AppLocalizations.of(context)!.categoriesOverviewHeader,
              style: Theme
                  .of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            actions: [
              if (widget.publishedProtocol != null &&
                  widget.publishedProtocol?['id'] != null &&
                  !widget.isLocalProtocol)
                RoleWidget(
                  requiredPermission: [
                    Permission.manageProtocols
                  ],
                  blockContent: true,
                  child: IconButton(
                    icon: const Icon(Icons.download, size: 32),
                    tooltip: AppLocalizations.of(context)!.downloadProtocol,
                    onPressed: () {
                      ProtocolDownloader()
                          .downloadProtocol(
                          context, widget.publishedProtocol!['id']);
                    },
                  ),
                ),
            ],
          ),

          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: categories.isEmpty
                      ? Center(
                    child: Text(
                      AppLocalizations.of(context)!.noCategoriesMessage,
                    ),
                  )
                      : ListView.builder(
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final allMandatoryFilled =
                          category.allMandatoryFilled;

                      return GestureDetector(
                        onTap: () {
                          if (widget.isEvaluationMode ||
                              widget.isWatchMode) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    FieldsFillableTemplatePage(
                                      templateId: widget.templateId,
                                      category: category,
                                      categoryIndex: index,
                                      categories: categories,
                                      isEvaluationMode: true,
                                      isWatchMode: widget.isWatchMode,
                                      groupId: widget.groupId,
                                      publishedProtocol:
                                      widget.publishedProtocol,
                                    ),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    FieldsFillableTemplatePage(
                                      templateId: widget.templateId,
                                      category: category,
                                      categoryIndex: index,
                                      categories: categories,
                                      publishedProtocol:
                                      widget.publishedProtocol,
                                      localTemplateId:
                                      widget.localTemplateId,
                                      groupId: widget.groupId,
                                    ),
                              ),
                            );
                          }
                        },
                        child: Card(
                          child: ListTile(
                            title: Text(
                              category.name,
                              style: Theme
                                  .of(context)
                                  .textTheme
                                  .bodyLarge,
                            ),
                            subtitle: Text(
                              '${AppLocalizations.of(context)!
                                  .mandatoryFieldsLabel}: '
                                  '${category.notFilledButMandatory}',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.bold,
                                color: allMandatoryFilled
                                    ? const Color(0xFF028C00)
                                    : Colors.red,
                              ),
                            ),
                            trailing: Icon(
                              allMandatoryFilled
                                  ? Icons.check_circle
                                  : null,
                              color: allMandatoryFilled
                                  ? const Color(0xFF028C00)
                                  : Colors.red,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          bottomNavigationBar: SafeArea(
            child: Padding(
              padding:
              const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!widget.isEvaluationMode && !widget.isWatchMode) ...[
                    ElevatedButton.icon(
                      onPressed:
                      isSending ? null : () => handleSendProtocol(true),
                      icon: const Icon(Icons.save_as),
                      label: Text(AppLocalizations.of(context)!.saveAsDraft),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        isSending ? Colors.grey : Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed:
                      isSending ? null : () => handleSendProtocol(false),
                      icon: const Icon(Icons.save),
                      label: Text(AppLocalizations.of(context)!.saveProtocol),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        isSending ? Colors.grey : Colors.green,
                      ),
                    ),
                  ] else
                    if (widget.isEvaluationMode) ...[
                      ElevatedButton.icon(
                        onPressed:
                        isSending ? null : () => updateProtocolStatus('0'),
                        icon: const Icon(Icons.not_interested),
                        label:
                        Text(AppLocalizations.of(context)!.declineProtocol),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSending ? Colors.grey : Colors.red,
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed:
                        isSending ? null : () => updateProtocolStatus('2'),
                        icon: const Icon(Icons.check),
                        label:
                        Text(AppLocalizations.of(context)!.approveProtocol),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSending ? Colors.grey : Colors
                              .green,
                        ),
                      ),
                    ],
                ],
              ),
            ),
          ),
        ),
      );
    }
    return RoleWidget(
      requiredPermission: [Permission.writeProtocols, Permission.readTemplates],
      allPermissionsRequired: true,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              if (widget.isWatchMode) {
                Navigator.of(context).pop();
                return;
              }

              final confirm = await showUnfocusingDialog<bool>(
                context: context,
                builder: (context) => BaseConfirmationDialog(
                  title: AppLocalizations.of(context)!.dialogTitleAbortProtocol,
                  content: AppLocalizations.of(context)!.dialogTextAbortProtocol,
                  confirmText: AppLocalizations.of(context)!.confirm,
                  cancelText: AppLocalizations.of(context)!.cancel,
                  onConfirm: () => Navigator.of(context).pop(true),
                  onCancel: () => Navigator.of(context).pop(false),
                ),
              );

              if (confirm == true) {
                Navigator.of(context).pop();
              }
            },
          ),
          title: Text(
            AppLocalizations.of(context)!.categoriesOverviewHeader,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 26),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.publishedProtocol != null &&
                      widget.publishedProtocol?['id'] != null &&
                      !widget.isLocalProtocol)
                    RoleWidget(
                      requiredPermission: [
                        Permission.readGroupProtocols,
                        Permission.manageProtocols
                      ],
                      allPermissionsRequired: true,
                      blockContent: true,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: IconButton(
                          icon: const Icon(Icons.download, size: 32),
                          tooltip:
                              AppLocalizations.of(context)!.downloadProtocol,
                          onPressed: () {
                            ProtocolDownloader().downloadProtocol(
                                context, widget.publishedProtocol!['id']);
                          },
                        ),
                      ),
                    ),
                  if (!widget.isEvaluationMode && !widget.isWatchMode) ...[
                    ElevatedButton.icon(
                      onPressed:
                          isSending ? null : () => handleSendProtocol(true),
                      icon: const Icon(Icons.save_as),
                      label: Text(AppLocalizations.of(context)!.saveAsDraft),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isSending ? Colors.grey : Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed:
                          isSending ? null : () => handleSendProtocol(false),
                      icon: const Icon(Icons.save),
                      label: Text(AppLocalizations.of(context)!.saveProtocol),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSending ? Colors.grey : Colors.green,
                      ),
                    ),
                  ] else if (widget.isEvaluationMode) ...[
                    ElevatedButton.icon(
                      onPressed:
                          isSending ? null : () => updateProtocolStatus('0'),
                      icon: const Icon(Icons.not_interested),
                      label:
                          Text(AppLocalizations.of(context)!.declineProtocol),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSending ? Colors.grey : Colors.red,
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed:
                          isSending ? null : () => updateProtocolStatus('2'),
                      icon: const Icon(Icons.check),
                      label:
                          Text(AppLocalizations.of(context)!.approveProtocol),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSending ? Colors.grey : Colors.green,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        body: categories.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Row(
          children: [
            SizedBox(
              width: 200,
              child: ListView.builder(
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected = selectedCategoryIndex == index;

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    visualDensity: const VisualDensity(horizontal: 0, vertical: 1),
                    selected: isSelected,
                    selectedTileColor: Colors.grey[300],
                    leading: Icon(
                      isSelected ? Icons.folder_copy : Icons.folder,
                      color: isSelected ? Colors.blueGrey : Colors.grey[800],
                      size: 26,
                    ),
                    title: Tooltip(
                    message: cat.name,
                    child: Text(
                      cat.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 16,
                      ),
                    ),
                  ),
                    trailing: cat.notFilledButMandatory > 0
                      ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.warning_amber, color: Colors.red, size: 20,),
                      const SizedBox(width: 2),
                      Text(
                        '${cat.notFilledButMandatory}',
                        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 20),
                      ),
                    ],
                  )
                      : const Icon(Icons.check_circle, color: Color(0xFF028C00)),
                    onTap: () => setState(() => selectedCategoryIndex = index),
                  );
                },
              ),
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(
              child: FieldsFillableTemplatePage(
                key: ValueKey('cat_${selectedCategoryIndex}_${categories[selectedCategoryIndex].name}'),
                templateId: widget.templateId,
                category: categories[selectedCategoryIndex],
                categoryIndex: selectedCategoryIndex,
                categories: categories,
                isEvaluationMode: widget.isEvaluationMode,
                isWatchMode: widget.isWatchMode,
                publishedProtocol: widget.publishedProtocol,
                localTemplateId: widget.localTemplateId,
                groupId: widget.groupId,
              ),
            ),
          ],
        ),
      ),
    );
  }
}