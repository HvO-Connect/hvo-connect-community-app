import 'package:app/components/role_widget.dart';
import 'package:app/components/transfer_offline_protocols.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:flutter/material.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/components/nav_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/pages/fill_protocol_templates/categories_fillable_template.dart';
import 'package:app/components/date_formatter.dart';
import 'package:app/components/saver/protocol_template_fill_related/backend_protocol_saver.dart';
import 'package:hive_ce/hive.dart';

import '../../components/base_confirmation_dialog.dart';
import '../../components/category_handler/category.dart';
import '../../components/saver/protocol_template_creation_related/local_template_saver.dart';

class OverviewLocalTemplatePage extends StatefulWidget {
  const OverviewLocalTemplatePage({super.key});

  @override
  State<OverviewLocalTemplatePage> createState() => _OverviewLocalTemplatePageState();
}

class _OverviewLocalTemplatePageState extends State<OverviewLocalTemplatePage> {
  final databaseService = DatabaseService();
  final BackendProtocolSaver protocolSaver = BackendProtocolSaver();
  final LocalTemplateSaver localSaver = LocalTemplateSaver();
  bool isLoading = false;
  List<Map<String, dynamic>> localProtocols = [];

  @override
  void initState() {
    super.initState();
    loadLocalProtocols();
  }

  Future<void> loadLocalProtocols() async {
    setState(() {
      isLoading = true;
    });

    try {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          padding: const EdgeInsets.all(16.0),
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
                  itemCount: localProtocols.length,
                  itemBuilder: (context, index) {
                    final protocol = localProtocols[index];
                    final Color statusColor = const Color(0xA6BDBDBD);

                    return Card(
                      color: statusColor,
                      child: ListTile(
                        subtitle: Text(
                          '${DateFormatter().parseAndFormatDate(protocol['date'])} \n'
                              '[${AppLocalizations.of(context)!.version}: '
                              '${protocol['version']}]',
                          style: Theme.of(context).textTheme.bodyLarge,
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
                                      groupId: (protocol['groupIds'] as List).first, // sure that this is always only the first?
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
                                  setState(() {
                                    localProtocols.removeWhere((p) => p['localId'] == protocol['localId']);
                                  });
                                } else {
                                  return;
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
                                  final coll = await DatabaseService().collection;
                                  final CollectionBox<Map> templateBox = await coll.openSmartMapBox('fillable_protocol_templates');
                                  final template = await templateBox.get(templateId);
                                  final templateSchema = template?['templateModel']?['Schema'] as List<dynamic>;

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
                                  final categories = schema
                                      .map((categoryJson) => Category.fromJson(Map<String, dynamic>.from(categoryJson), mandatoryMap))
                                      .toList();
                                  await TransferOfflineProtocols().performTransfer(protocol['localId']);
                                  await protocolSaver.performProtocolSend(context, protocol['id'], null, categories, localTemplateId: protocol['localId'], groupId: protocol['groupIds'][0]);
                                } else {
                                  return;
                                }
                              },
                            ),
                          ],
                        ),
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
