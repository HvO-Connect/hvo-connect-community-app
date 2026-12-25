import 'package:app/components/app_logger.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:app/src/secure_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app/components/http_request.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/nav_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/saver/protocol_template_fill_related/fillable_template_saver.dart';
import 'package:app/components/uuid_generator.dart';
import 'package:app/pages/fill_protocol_templates/categories_fillable_template.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/components/regex_loader.dart';
import 'package:app/components/vascular_access_catalog_loader.dart';
import 'package:app/components/blood_gas_catalog_loader.dart';
import 'package:app/components/user_group_loader.dart';
import 'package:app/pages/local_protocols/overview_local_protocols.dart';
import 'package:provider/provider.dart';

import '../../components/group_selection_dialog.dart';
import '../../components/notifier/online_status_notifier.dart';
import '../../components/saver/user_notifications/user_notification_saver.dart';
import '../../components/time/local_date_time.dart';

class OverviewFillableTemplatePage extends StatefulWidget {
  const OverviewFillableTemplatePage({super.key});

  @override
  State<OverviewFillableTemplatePage> createState() =>
      _OverviewFillTemplatePageState();
}

class _OverviewFillTemplatePageState extends State<OverviewFillableTemplatePage> {
  bool showNotch = false;
  final HttpRequest apiService = HttpRequest();
  final databaseService = DatabaseService();
  final RegexLoader regexLoader = RegexLoader();
  final VascularAccessCatalogLoader vascularAccessCatalogLoader = VascularAccessCatalogLoader();
  final BloodGasCatalogLoader bloodGasCatalogLoader = BloodGasCatalogLoader();
  final UserGroupLoader userGroupLoader = UserGroupLoader();
  final BackendTemplateSaver backendSaver = BackendTemplateSaver();
  final FillableTemplateSaver templateSaver = FillableTemplateSaver();
  final UserGroupLoader groupLoader = UserGroupLoader();
  List<Map<String, dynamic>> templates = [];
  bool isLoading = true;

  String? selectedGroupId;
  List<Map<String, dynamic>> groupList = [];

  @override
  void initState() {
    super.initState();
    loadTemplatesData();
    loadDiveraKey();
  }

  Future<void> loadGroups() async {
    final groups = await groupLoader.loadGroupsLocal();
    setState(() {
      groupList = groups;
    });
  }

  Future<void> loadDiveraKey() async {
    try {
      final isOnline = context.read<OnlineStatusNotifier>().isOnline;
      if (!isOnline) {
        return;
      }

      final saver = UserNotificationSaver();
      final key = await saver.fetchDiveraKey(context: context);

      if (key.isNotEmpty) {
        await SecureStore.write(key: "diveraKey", value: key);
      }
    } catch (e) {
      AppLogger.e('Fehler beim Laden des Divera-Keys: $e');
    }
  }

  Future<void> loadAllowedGroupForTemplates(List<Map<String, dynamic>> fetchedTemplates) async {
    final ids = fetchedTemplates
        .map((t) => t['id'])
        .whereType<String>()
        .toList();
    await groupLoader.loadGroupsFromAllowedList(ids);
  }

  Future<void> fetchTemplates() async {
    try {
      final fetchedTemplates = await backendSaver.fetchTemplates(context);

      if (fetchedTemplates.isNotEmpty) {
        await templateSaver.clearAllTemplatesLocally();
        await templateSaver.saveAllTemplatesLocally(fetchedTemplates);
      }
      await loadAllowedGroupForTemplates(fetchedTemplates);
      setState(() {
        templates = fetchedTemplates;
        isLoading = false;
      });

    } catch (e) {
      return;
    }
  }

  // Reloads the templates and the group members.
  Future<void> _refresh() async {
    await fetchTemplates();
    try {
      await userGroupLoader.loadUsersInGroups();
    } catch (e) {
      AppLogger.w('Members of own groups could not be refreshed: $e');
    }
  }

  // Loads the group members only if none are stored yet.
  Future<void> _loadUsersInGroupsIfMissing() async {
    try {
      if (await userGroupLoader.hasCachedUsersInGroups()) return;
      await userGroupLoader.loadUsersInGroups();
    } catch (e) {
      AppLogger.w('Members of own groups could not be loaded: $e');
    }
  }

  Future<void> loadTemplates() async {
    try {
        final fetchedTemplates = await templateSaver.loadAllTemplatesLocally();
        setState(() {
          templates = fetchedTemplates;
        });
      } catch (localError) {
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

    final isOnline = context.read<OnlineStatusNotifier>().isOnline;

    try {
      await loadTemplates();
      await loadGroups();
      if (isOnline){
        if (templates.isEmpty) {
          await fetchTemplates();
        }
        regexLoader.loadRegexesIfNeeded(
          maxAge: const Duration(minutes: 30),
        );
        vascularAccessCatalogLoader.loadCatalogIfNeeded(
          maxAge: const Duration(minutes: 30),
        );
        bloodGasCatalogLoader.loadCatalogIfNeeded(
          maxAge: const Duration(minutes: 30),
        );
        _loadUsersInGroupsIfMissing();
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }


  // The protocol gets a fixed ID, so sending it twice creates no duplicate.
  Future<void> createProtocol(String templateId, Map<String, dynamic> templateModel, int version, {required String groupId}) async {
    try {
      final schema = (templateModel['Schema'] as List)
          .map((category) => {
        "Name": category['Name'],
        "Elements": (category['Elements'] as List).map((element) {
          return {
            "ID": element['ID'],
            "Value": [],
            "DeactivateMandatory": element['Mandatory'] != null ? !element['Mandatory'] : true,
            "MandatoryDeactivatedByRuleset": false,
          };
        }).toList(),
        "comment": "",
      })
          .toList();

      final protocol = {
        "id": templateId,
        "version": version,
        "markAsDraft": true,
        "clientProtocolId": UuidGenerator.v4(),
        "protocolOwnerId": null,
        "Schema": schema,
        "date": LocalDateTimeCodec.encodeDateTime(DateTime.now()),
        "State": 0,
        "groupIds": [groupId],
      };
      try {
        final coll = await DatabaseService().collection;
        final box = await coll.openSmartMapBox('protocols');
        await box.put(templateId, protocol);
      } catch(e) {
        rethrow;
      }

      AppLogger.d("Protokoll erstellt: $protocol");
    } catch (e) {
      ErrorNotification(
        AppLocalizations.of(context)!.templatesFetchError,
        Icons.error_outline,
      ).show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.fillTemplateOverviewHeader,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              if (!kIsWeb)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: TextButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const OverviewLocalTemplatePage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.folder_open),
                    label: Text(AppLocalizations.of(context)!.localProtocolsPage),
                  ),
                ),
            ],
          ),
          body: isLoading
              ? Center(
            child: CircularProgressIndicator(),
          )
              : RoleWidget(
              requiredPermission: [Permission.writeProtocols,Permission.readTemplates],
              allPermissionsRequired: true,
              child: RefreshIndicator(
                onRefresh: _refresh,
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
                      padding: const EdgeInsets.only(bottom: 120),
                      itemCount: templates.length,
                      itemBuilder: (context, index) {
                        final template = templates[index];
                        final templateModel = Map<String, dynamic>.from(template['templateModel']);

                        final ids = (templateModel['GroupIds'] as List<dynamic>? ?? const [])
                            .map((e) => e.toString())
                            .toList();
                        final namesById = {
                          for (final g in groupList)
                            if (g['id'] != null) g['id'].toString(): (g['name']?.toString() ?? '–')
                        };
                        final matchedIds   = ids.where((id) => namesById.containsKey(id)).toList();
                        final unmatchedIds = ids.where((id) => !namesById.containsKey(id)).toList();
                        final visibleMatched = matchedIds.take(2).toList();
                        final extraUnmatched = unmatchedIds.length;

                        return Card(
                          elevation: 2,
                          child: ListTile(
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  templateModel['Name'] ?? AppLocalizations.of(context)!.unnamedTemplateTag,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                if ((template['groupID'] as List?)?.isNotEmpty == true)
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: -8,
                                    children: [
                                      if (matchedIds.isEmpty)
                                        Container(
                                          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                          decoration: BoxDecoration(
                                            color: Colors.green.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                                            Icon(Icons.lock_open, size: 16, color: Colors.green),
                                            SizedBox(width: 4),
                                            Text(AppLocalizations.of(context)!.hierarchyTemplateVisibleText, style: TextStyle(fontSize: 13, color: Colors.green)),
                                          ]),
                                        ),

                                      ...visibleMatched.map((id) => Container(
                                        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                        decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                                          const Icon(Icons.group, size: 16, color: Colors.blueGrey),
                                          const SizedBox(width: 4),
                                          Text(
                                            namesById[id] ?? '–',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ]),
                                      )),

                                      if (extraUnmatched > 0 && matchedIds.isNotEmpty)
                                        Container(
                                          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                          decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(8)),
                                          child: Text('+$extraUnmatched', style: const TextStyle(fontSize: 12)),
                                        ),
                                    ],
                                  ),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.playlist_add_check,
                                  color: Colors.blue),
                              onPressed: () async {
                                final allowedGroups = await groupLoader.loadSelectableGroupsForTemplate(Map<String, dynamic>.from(template));

                                if (allowedGroups.isEmpty) return;

                                if (allowedGroups.length > 1) {
                                  selectedGroupId = await showUnfocusingDialog<String>(
                                    context: context,
                                    builder: (context) => GroupSelectionDialog(groups: allowedGroups),
                                  );
                                  if (selectedGroupId == null) return;
                                } else {
                                  selectedGroupId = allowedGroups.first['id'];
                                }

                                final bool isSubgroupProtocol = !groupList.any((g) => g['id']?.toString() == selectedGroupId);

                                await createProtocol(template['id'], templateModel, template['version'], groupId: selectedGroupId!);

                                final categoryCount = (templateModel['Schema'] as List).length;
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CategoriesFillableTemplatePage(
                                      templateId: template['id'],
                                      isSubgroup: isSubgroupProtocol,
                                      categoryCount: categoryCount,
                                      groupId: selectedGroupId!,
                                    ),
                                  ),
                                );
                              },
                            ),
                            onTap: () async {
                              final allowedGroups = await groupLoader.loadSelectableGroupsForTemplate(Map<String, dynamic>.from(template));

                              if (allowedGroups.isEmpty) return;

                              if (allowedGroups.length > 1) {
                                selectedGroupId = await showUnfocusingDialog<String>(
                                  context: context,
                                  builder: (context) => GroupSelectionDialog(groups: allowedGroups),
                                );
                                if (selectedGroupId == null) return;
                              } else {
                                selectedGroupId = allowedGroups.first['id'];
                              }

                              final bool isSubgroupProtocol = !groupList.any((g) => g['id']?.toString() == selectedGroupId);

                              await createProtocol(template['id'], templateModel, template['version'], groupId: selectedGroupId!);

                              final categoryCount = (templateModel['Schema'] as List).length;
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CategoriesFillableTemplatePage(
                                    templateId: template['id'],
                                    isSubgroup: isSubgroupProtocol,
                                    categoryCount: categoryCount,
                                    groupId: selectedGroupId!,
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
          ),
          bottomNavigationBar: const NavBar(),
    );
  }
}
