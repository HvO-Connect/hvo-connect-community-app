import 'package:app/components/app_logger.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/components/transfer_offline_protocols.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:flutter/material.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/components/nav_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/pages/fill_protocol_templates/categories_fillable_template.dart';
import 'package:app/components/date_formatter.dart';
import 'package:app/components/saver/protocol_template_fill_related/backend_protocol_saver.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/protocol_template_resolver.dart';
import 'package:app/components/saver/protocol_template_creation_related/local_template_saver.dart';
import 'package:app/components/user_group_loader.dart';

class OverviewLocalTemplatePage extends StatefulWidget {
  const OverviewLocalTemplatePage({super.key});

  @override
  State<OverviewLocalTemplatePage> createState() => _OverviewLocalTemplatePageState();
}

class _OverviewLocalTemplatePageState extends State<OverviewLocalTemplatePage> {
  final databaseService = DatabaseService();
  final BackendProtocolSaver protocolSaver = BackendProtocolSaver();
  final LocalTemplateSaver localSaver = LocalTemplateSaver();
  final UserGroupLoader groupLoader = UserGroupLoader();
  bool isLoading = false;
  List<Map<String, dynamic>> localProtocols = [];
  List<Map<String, dynamic>> groupList = [];

  @override
  void initState() {
    super.initState();
    loadLocalProtocols();
  }

  Future<void> loadGroups() async {
    groupList = await groupLoader.loadGroupsLocal();
  }

  Future<void> loadLocalProtocols() async {
    setState(() {
      isLoading = true;
    });

    try {
      await loadGroups();
      final coll = await DatabaseService().collection;
      final box = await coll.openSmartMapBox('unsafed_protocols');
      final keys = await box.getAllKeys();

      final protocols = <Map<String, dynamic>>[];
      for (var key in keys) {
        final template = await box.get(key);
        if (template != null) {
          protocols.add(Map<String, dynamic>.from(template));
        }
      }

      setState(() {
        localProtocols = List<Map<String, dynamic>>.from(protocols);
      });
      AppLogger.d("LOCAL LOADED: $localProtocols");
    } catch (e) {
      ErrorNotification(
        AppLocalizations.of(context)!.protocolLoadError,
        Icons.error_outline,
      ).show(context);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // The known ID is passed on, so an existing draft is updated and not duplicated.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.localProtocolsPage,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        body: RoleWidget(
          requiredPermission: [Permission.writeProtocols,Permission.readTemplates],
          allPermissionsRequired: true,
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
              isLoading
                  ? const Expanded(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
                  : localProtocols.isEmpty
                  ? Expanded(
                child: Center(
                  child: Text(
                    AppLocalizations.of(context)!.noProtocolsAvailable,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.blueGrey,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
                  : Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 120),
                  itemCount: localProtocols.length,
                  itemBuilder: (context, index) {
                    final protocol = localProtocols[index];

                    return Card(
                      elevation: 2,
                      child: ListTile(
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                                const SizedBox(width: 6),
                                Text(
                                  DateFormatter().parseAndFormatDate(protocol['date']),
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            if ((protocol['groupIds'] as List?)?.isNotEmpty == true)
                              Wrap(
                                spacing: 6,
                                runSpacing: -8,
                                children: (protocol['groupIds'] as List<dynamic>? ?? [])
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
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black87,
                                          ),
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
                              icon: const Icon(Icons.edit, color: Color(0xFF202020)),
                              onPressed: () async {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CategoriesFillableTemplatePage(
                                      templateId: protocol['id'],
                                      categoryCount: (protocol['Schema'] as List).length,
                                      isLocalProtocol: true,
                                      localTemplateId: protocol['localId'],
                                      groupId: (protocol['groupIds'] as List).first,
                                    ),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Color(0xFF202020)),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => BaseConfirmationDialog(
                                    title: AppLocalizations.of(context)!.protocolDeletionTitleQuestion,
                                    content: AppLocalizations.of(context)!.protocolDeletionContentQuestion,
                                    confirmText: AppLocalizations.of(context)!.yesOption,
                                    cancelText: AppLocalizations.of(context)!.noOption,
                                    onConfirm: () => Navigator.of(context).pop(true),
                                    onCancel: () => Navigator.of(context).pop(false),
                                  ),
                                );
                                if (confirm == true) {
                                  localSaver.deleteTemplateLocally(protocol['localId'], 'unsafed_protocols');
                                  deleteLocalProtocolTemplate(protocol['localId']);
                                  setState(() {
                                    localProtocols.removeWhere((p) => p['localId'] == protocol['localId']);
                                  });
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.sync, color: Color(0xFF202020)),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => BaseConfirmationDialog(
                                    title: AppLocalizations.of(context)!.offlineProtocolSyncTitleQuestion,
                                    content: AppLocalizations.of(context)!.offlineProtocolSyncContentQuestion,
                                    confirmText: AppLocalizations.of(context)!.yesOption,
                                    cancelText: AppLocalizations.of(context)!.noOption,
                                    onConfirm: () => Navigator.of(context).pop(true),
                                    onCancel: () => Navigator.of(context).pop(false),
                                  ),
                                );
                                if (confirm == true) {
                                  final templateId = protocol['id'];
                                  final template = await loadProtocolTemplate(
                                    templateId,
                                    protocol['version'],
                                    localId: protocol['localId'] ?? '',
                                    allowOtherVersion: true,
                                  );
                                  if (template == null) {
                                    if (!context.mounted) return;
                                    ErrorNotification(
                                      AppLocalizations.of(context)!.oldTemplateError,
                                      Icons.error_outline,
                                    ).show(context);
                                    return;
                                  }

                                  final categories = buildProtocolCategories(
                                    protocol['Schema'] as List<dynamic>,
                                    template['templateModel']['Schema'] as List<dynamic>,
                                  );

                                  await TransferOfflineProtocols().performTransfer(protocol['localId']);
                                  await protocolSaver.performProtocolSend(
                                    context,
                                    protocol['id'],
                                    protocol['protocolOwnerId'],
                                    categories,
                                    localTemplateId: protocol['localId'],
                                    groupId: protocol['groupIds'][0],
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                        onTap: () async {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CategoriesFillableTemplatePage(
                                templateId: protocol['id'],
                                categoryCount: (protocol['Schema'] as List).length,
                                isLocalProtocol: true,
                                localTemplateId: protocol['localId'],
                                groupId: (protocol['groupIds'] as List).first,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        ),
        bottomNavigationBar: const NavBar(),
    );
  }
}
