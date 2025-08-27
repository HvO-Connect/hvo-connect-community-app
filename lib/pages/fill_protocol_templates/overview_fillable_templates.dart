import 'package:app/components/dialog_helper.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app/components/http_request.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/nav_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/saver/protocol_template_fill_related/fillable_template_saver.dart';
import 'package:app/pages/fill_protocol_templates/categories_fillable_template.dart';
import 'package:app/src/db/database_service.dart';
import 'package:app/components/regex_loader.dart';
import 'package:app/components/user_group_loader.dart';
import 'package:app/pages/local_protocols/overview_local_protocols.dart';
import 'package:provider/provider.dart';

import '../../components/group_selection_dialog.dart';
import '../../components/notifier/online_status_notifier.dart';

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
  }

  Future<void> loadGroups() async {
    groupList = await groupLoader.loadGroupsLocal();
  }

  Future<void> fetchTemplates() async {
    try {
      final backendOk = await context.read<OnlineStatusNotifier>().checkBackendReachable();
      if (!backendOk) {
        return;
      }

      await templateSaver.clearAllTemplatesLocally();

      final fetchedTemplates = await backendSaver.fetchTemplates(context);
      if (fetchedTemplates.isNotEmpty) {
        await templateSaver.clearAllTemplatesLocally();
        await templateSaver.saveAllTemplatesLocally(fetchedTemplates);
      }
      setState(() {
        templates = fetchedTemplates;
        isLoading = false;
      });

    } catch (e) {
      return;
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
        await fetchTemplates();
        await regexLoader.loadRegexes();
        await userGroupLoader.loadUsersInGroups();
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }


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
          };
        }).toList(),
        "comment": "",
      })
          .toList();

      final protocol = {
        "id": templateId,
        "version": version,
        "markAsDraft": true,
        //"language": templateModel['Language'],
        //"approvalProcess": templateModel['ApprovalProcess'],
        "Schema": schema,
        "date": DateTime.now().toIso8601String(),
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
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.fillTemplateOverviewHeader,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          body: isLoading
              ? Center(
            child: CircularProgressIndicator(),
          )
              : RoleWidget(
              requiredPermission: [Permission.writeProtocols,Permission.readTemplates],
              allPermissionsRequired: true,
              child: RefreshIndicator(
                onRefresh: fetchTemplates,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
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
                      itemCount: templates.length,
                      itemBuilder: (context, index) {
                        final template = templates[index];
                        final templateModel = Map<String, dynamic>.from(template['templateModel']);

                        return Card(
                          elevation: 4,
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
                                    children: (template['groupID'] as List<dynamic>? ?? [])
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
                            trailing: IconButton(
                              icon: const Icon(Icons.playlist_add_check,
                                  color: Colors.blue),
                              onPressed: () async {
                                final List<String> allowedGroupIds = List<String>.from(template['groupID']);
                                final List<Map<String, dynamic>> filteredGroupList = groupList
                                    .where((group) => allowedGroupIds.contains(group['id']))
                                    .toList();

                                if (filteredGroupList.isEmpty) return;

                                if (filteredGroupList.length > 1) {
                                  selectedGroupId = await showUnfocusingDialog<String>(
                                    context: context,
                                    builder: (context) => GroupSelectionDialog(groups: filteredGroupList),
                                  );
                                  if (selectedGroupId == null) return;
                                } else {
                                  selectedGroupId = filteredGroupList.first['id'];
                                }

                                await createProtocol(template['id'], templateModel, template['version'], groupId: selectedGroupId!);

                                final categoryCount = (templateModel['Schema'] as List).length;
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CategoriesFillableTemplatePage(
                                      templateId: template['id'],
                                      categoryCount: categoryCount,
                                      groupId: selectedGroupId!,
                                    ),
                                  ),
                                );
                              },
                            ),
                            onTap: () async {
                              final List<String> allowedGroupIds = List<String>.from(template['groupID']);
                              final List<Map<String, dynamic>> filteredGroupList = groupList
                                  .where((group) => allowedGroupIds.contains(group['id']))
                                  .toList();

                              if (filteredGroupList.isEmpty) return;

                              if (filteredGroupList.length > 1) {
                                selectedGroupId = await showUnfocusingDialog<String>(
                                  context: context,
                                  builder: (context) => GroupSelectionDialog(groups: filteredGroupList),
                                );
                                if (selectedGroupId == null) return;
                              } else {
                                selectedGroupId = filteredGroupList.first['id'];
                              }

                              await createProtocol(template['id'], templateModel, template['version'], groupId: selectedGroupId!);

                              final categoryCount = (templateModel['Schema'] as List).length;
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CategoriesFillableTemplatePage(
                                    templateId: template['id'],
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
                  if (!kIsWeb)
                    const SizedBox(height: 16.0),
                  if (!kIsWeb)
                    Center(
                      child: ElevatedButton(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const OverviewLocalTemplatePage(),
                            ),
                          );
                        },
                        child: Text(AppLocalizations.of(context)!.localProtocolsPage),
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
