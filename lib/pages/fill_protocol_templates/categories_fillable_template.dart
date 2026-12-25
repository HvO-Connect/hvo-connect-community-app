import 'package:app/components/app_logger.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/protocol_downloader.dart';
import 'package:app/components/share/protocol_share_dialog.dart';
import 'package:app/components/protocol_offline_saver.dart';
import 'package:app/components/protocol_template_resolver.dart';
import 'package:flutter/material.dart';
import 'package:app/components/category_handler/category.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/components/saver/protocol_template_fill_related/backend_protocol_saver.dart';
import 'package:app/pages/fill_protocol_templates/fields_fillable_template.dart';
import 'package:hive_ce/src/box_collection/box_collection_stub.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/category_change_notifier.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/components/notifier/user_manager_notifier.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/components/transfer_offline_protocols.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/user_group_loader.dart';
import 'package:app/src/role-checker/permission_table.dart';

import '../../components/notification_bar.dart';
import '../../components/widgets/subgroup_info_widget.dart';
import '../../components/field_handler/widgets/field_card_style.dart';

class CategoriesFillableTemplatePage extends StatefulWidget {
  final String templateId;
  final int categoryCount;
  final Map<String, dynamic>? publishedProtocol;
  final bool isEvaluationMode;
  final bool isWatchMode;
  final bool? isSubgroup;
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
    this.isSubgroup = false,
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
  late List<Category> categories = [];
  late Map<String, dynamic> protocolTemplate;
  bool isLoading = true;
  bool isSending = false;
  bool _templateAllowsSharing = false;

  int selectedCategoryIndex = 0;

  String? selectedGroupId;
  bool _groupsLoaded = false;
  List<Map<String, dynamic>> groupList = [];
  String? subgroupName;

  bool _templateUnavailable = false;

  @override
  void initState() {
    super.initState();
    loadCategories();
    loadGroups();
  }

  List<Permission> _downloadPermissions(bool isSubgroup) => isSubgroup
      ? [Permission.manageChildGroupProtocols]
      : [Permission.manageProtocols, Permission.downloadOwnProtocols];

  bool _canDownloadPdf() {
    final bool? isSubgroup =
        widget.isSubgroup ?? (_groupsLoaded ? !groupList.any((g) => g['id']?.toString() == widget.groupId) : null);
    if (widget.isLocalProtocol || widget.publishedProtocol?['id'] == null || isSubgroup == null) return false;

    final userManager = context.read<UserManager>();
    return _downloadPermissions(isSubgroup).any(
      (permission) => userManager.hasPermission(permission, checkApplication: true, checkGroups: true),
    );
  }

  Widget _buildTemplateUnavailable(BuildContext context, bool isSubgroup) {
    final l10n = AppLocalizations.of(context)!;
    return RoleWidget(
      requiredPermission: _downloadPermissions(isSubgroup),
      allPermissionsRequired: false,
      blockContent: true,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.description_outlined, size: 56, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 12),
              Text(
                l10n.templateUnavailablePdfHint,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => ProtocolDownloader().downloadProtocol(context, widget.publishedProtocol!['id']),
                icon: const Icon(Icons.download),
                label: Text(l10n.downloadProtocol),
                style: FilledButton.styleFrom(foregroundColor: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> loadGroups() async {
    final groups = await groupLoader.loadGroupsLocal();
    final names = await groupLoader.loadGroupNamesForProtocolsLocal();
    if (!mounted) return;
    setState(() {
      groupList = groups;
      subgroupName = names[widget.groupId];
      _groupsLoaded = true;
    });
  }

  // The ID of the backend is stored in the local copy, so the protocol is
  // updated later and not created again.
  // Without a template the page is closed, so nothing is overwritten.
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
        protocol!['protocolOwnerId'] = widget.publishedProtocol?['id'];
        await box.put(widget.templateId, protocol);

        AppLogger.d("protocol draft: $protocol");
      }else{
        if (widget.isLocalProtocol && widget.localTemplateId != ''){
          protocol = await box.get(widget.localTemplateId);
          AppLogger.d("protocol new: $protocol");
        }else{
          protocol = await box.get(widget.templateId);
          AppLogger.d("protocol new: $protocol");
        }
      }

      if (protocol != null) {
        final template = await _loadProtocolTemplate(protocol);
        if (template == null) {
          if (!mounted) return;
          if (_canDownloadPdf()) {
            setState(() => _templateUnavailable = true);
          } else {
            Navigator.of(context).pop();
          }
          return;
        }
        protocolTemplate = template;

        final templateSchema = template['templateModel']['Schema'] as List<dynamic>;
        final schema = protocol['Schema'] as List<dynamic>;
        setState(() {
          _templateAllowsSharing = protocolTemplate?['templateModel']?['AllowSharing'] == true;
          categories = buildProtocolCategories(schema, templateSchema);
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

  Future<Map<String, dynamic>?> _loadProtocolTemplate(Map<dynamic, dynamic> protocol) async {
    final template = await loadProtocolTemplate(
      widget.templateId,
      protocol['version'],
      localId: widget.isLocalProtocol ? widget.localTemplateId : '',
      allowOtherVersion: widget.isLocalProtocol,
    );

    if (template == null && mounted) {
      ErrorNotification(
        widget.isLocalProtocol
            ? AppLocalizations.of(context)!.oldTemplateError
            : AppLocalizations.of(context)!.templateVersionUnavailableError,
        Icons.error_outline,
      ).show(context);
    }
    return template;
  }

  // Share button, only for approved protocols that allow sharing.
  Widget _shareAction(bool? isSubgroupProtocol) {
    final published = widget.publishedProtocol;
    final approved = published?['protocolModel']?['State'] == 2;
    if (published == null || published['id'] == null || widget.isLocalProtocol || !approved || !_templateAllowsSharing) {
      return const SizedBox.shrink();
    }
    final subgroup = isSubgroupProtocol == true;
    return RoleWidget(
      requiredPermission: subgroup
          ? [Permission.manageChildGroupProtocols]
          : [Permission.manageProtocols, Permission.downloadOwnProtocols],
      allPermissionsRequired: subgroup,
      blockContent: true,
      child: ProtocolShareButton(protocolId: published['id'].toString()),
    );
  }

  Future<void> handleSendProtocol(bool sendAsDraftOnly) async {
    if (categories.isEmpty) return;

    FocusManager.instance.primaryFocus?.unfocus();
    await Future.delayed(Duration.zero);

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
        await offlineProtocolSaver.saveProtocolOffline(context, sendAsDraftOnly, categories, widget.templateId, localTemplateId: widget.localTemplateId, groupId: widget.groupId, template: protocolTemplate);
      }

    } catch (e) {
      AppLogger.e("Error while sending protocol: $e");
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

        Navigator.pop(context, {
          'evaluated': true,
          'protocolId': widget.publishedProtocol?['id'],
          'status': status,
        });
        return;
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

  // Categories with only hidden fields are left out.
  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 800;
    final notifier = Provider.of<MandatoryStatusNotifier>(context);
    final onlineStatus = context.watch<OnlineStatusNotifier>();
    final isSmallScreen = MediaQuery.of(context).size.width < 400;

    final bool? isSubgroupProtocol =
        widget.isSubgroup ?? (_groupsLoaded ? !groupList.any((g) => g['id']?.toString() == widget.groupId) : null);

    final bool canSaveButtons   = isSubgroupProtocol == false;
    final bool showSubgroupInfo = isSubgroupProtocol == true;
    final bool showSubgroupLoad = isSubgroupProtocol == null;

    final visibleIndices = [
      for (var index = 0; index < categories.length; index++)
        if (categories[index].isVisible) index,
    ];
    if (visibleIndices.isNotEmpty && !visibleIndices.contains(selectedCategoryIndex)) {
      selectedCategoryIndex = visibleIndices.firstWhere(
        (index) => index > selectedCategoryIndex,
        orElse: () => visibleIndices.last,
      );
    }

    if (!isWideScreen) {
      return RoleWidget(
        requiredPermission: [
          Permission.writeProtocols,
          Permission.readTemplates
        ],
        allPermissionsRequired: true,
        child: Scaffold(
          extendBody: true,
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
                  !widget.isLocalProtocol) ...[
                    if(isSubgroupProtocol!) ...[
                      RoleWidget(
                        requiredPermission: [
                          Permission.manageChildGroupProtocols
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
                    ] else ...[
                      RoleWidget(
                        requiredPermission: [
                          Permission.manageProtocols, Permission.downloadOwnProtocols
                        ],
                        blockContent: true,
                        allPermissionsRequired: false,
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
              ],
              _shareAction(isSubgroupProtocol),
            ],
          ),

          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _templateUnavailable
                      ? _buildTemplateUnavailable(context, isSubgroupProtocol ?? true)
                      : categories.isEmpty
                      ? Center(
                    child: Text(
                      AppLocalizations.of(context)!.noCategoriesMessage,
                    ),
                  )
                      : ListView.builder(
                    itemCount: visibleIndices.length,
                    itemBuilder: (context, position) {
                      final index = visibleIndices[position];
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
                                      template: protocolTemplate,
                                      category: category,
                                      categoryIndex: index,
                                      categories: categories,
                                      isEvaluationMode: true,
                                      isWatchMode: widget.isWatchMode,
                                      isSubgroup: isSubgroupProtocol,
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
                                      template: protocolTemplate,
                                      category: category,
                                      categoryIndex: index,
                                      categories: categories,
                                      publishedProtocol:
                                      widget.publishedProtocol,
                                      localTemplateId:
                                      widget.localTemplateId,
                                      groupId: widget.groupId,
                                      isSubgroup: isSubgroupProtocol,
                                      isWatchMode: (isSubgroupProtocol ?? true),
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
                    if (canSaveButtons) ...[
                      ElevatedButton.icon(
                        onPressed:
                        isSending ? null : () => handleSendProtocol(true),
                        icon: const Icon(Icons.save_as),
                        label: isSmallScreen ? Text(AppLocalizations.of(context)!.isDraft) : Text(AppLocalizations.of(context)!.saveAsDraft),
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
                    ] else ...[
                      const Spacer(),
                      if (showSubgroupInfo) subgroupInfoPill(context, groupName: subgroupName),
                      if (showSubgroupLoad)
                        const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                      const Spacer(),
                    ],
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
                          backgroundColor: isSending ? Colors.grey : Colors
                              .green,
                        ),
                      ),
                  ] else if (widget.isWatchMode) ...[
                    if (showSubgroupInfo) ...[
                      const Spacer(),
                      subgroupInfoPill(context, groupName: subgroupName),
                      const Spacer(),
                    ] else if (showSubgroupLoad)...[
                      const Spacer(),
                      const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                      const Spacer(),
                    ],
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
                    if(isSubgroupProtocol!) ...[
                      RoleWidget(
                        requiredPermission: [
                          Permission.manageChildGroupProtocols
                        ],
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
                    ]else ...[
                      RoleWidget(
                        requiredPermission: [
                          Permission.manageProtocols, Permission.downloadOwnProtocols
                        ],
                        blockContent: true,
                        allPermissionsRequired: false,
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
                    ],
                  _shareAction(isSubgroupProtocol),
                  if (!widget.isEvaluationMode && !widget.isWatchMode) ...[
                    if (canSaveButtons) ...[
                      ElevatedButton.icon(
                        onPressed:
                        isSending ? null : () => handleSendProtocol(true),
                        icon: const Icon(Icons.save_as),
                        label: Text(AppLocalizations.of(context)!.saveAsDraft, overflow: TextOverflow.ellipsis,),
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
                    ] else ...[
                        const SizedBox(width: 8),
                        if (showSubgroupInfo) subgroupInfoPill(context, groupName: subgroupName),
                        if (showSubgroupLoad)
                          const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                    ],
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
                  ] else if (widget.isWatchMode) ...[
                    if (showSubgroupInfo) ...[
                      const SizedBox(width: 8),
                      subgroupInfoPill(context, groupName: subgroupName),
                    ] else if (showSubgroupLoad) ...[
                      const SizedBox(width: 8),
                      const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
        body: _templateUnavailable
            ? _buildTemplateUnavailable(context, isSubgroupProtocol ?? true)
            : categories.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Row(
          children: [
            Container(
              width: 220,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withValues(alpha: 0.025)
                    : Colors.black.withValues(alpha: 0.02),
                border: Border(
                  right: BorderSide(
                    color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
                  ),
                ),
              ),
              child: ListView.separated(
                itemCount: visibleIndices.length,
                separatorBuilder: (context, position) => const SizedBox(height: 4),
                itemBuilder: (context, position) {
                  final index = visibleIndices[position];
                  final cat = categories[index];
                  final isSelected = selectedCategoryIndex == index;
                  final palette = FieldCardPalette.of(context);
                  final mutedColor =
                      Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.68);

                  return Material(
                    color: isSelected
                        ? palette.accent.withValues(alpha: 0.14)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        setState(() => selectedCategoryIndex = index);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        child: Row(
                          children: [
                            Icon(
                              isSelected ? Icons.folder_copy : Icons.folder_outlined,
                              color: isSelected ? palette.accent : mutedColor,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Tooltip(
                                message: cat.name,
                                child: Text(
                                  cat.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight:
                                        isSelected ? FontWeight.w600 : FontWeight.normal,
                                    fontSize: 14.5,
                                    color: isSelected ? palette.accent : mutedColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            cat.notFilledButMandatory > 0
                                ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.warning_amber, color: Colors.red, size: 18,),
                                const SizedBox(width: 2),
                                Text(
                                  '${cat.notFilledButMandatory}',
                                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                              ],
                            )
                                : const Icon(Icons.check_circle, color: Color(0xFF028C00), size: 18),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: FieldsFillableTemplatePage(
                key: ValueKey('cat_${selectedCategoryIndex}_${categories[selectedCategoryIndex].name}'),
                templateId: widget.templateId,
                template: protocolTemplate,
                category: categories[selectedCategoryIndex],
                categoryIndex: selectedCategoryIndex,
                categories: categories,
                isEvaluationMode: widget.isEvaluationMode,
                isWatchMode: widget.isWatchMode || (isSubgroupProtocol ?? true),
                isSubgroup: isSubgroupProtocol,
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