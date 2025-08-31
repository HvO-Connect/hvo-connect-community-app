import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:app/components/dynamic_fetcher.dart';
import 'package:app/components/saver/protocol_template_fill_related/backend_protocol_saver.dart';
import 'package:app/pages/fill_protocol_templates/overview_fillable_templates.dart';
import 'package:flutter/material.dart';
import 'package:app/components/nav_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/protocol_display_name_builder.dart';
import 'package:app/components/saver/protocol_template_fill_related/fillable_template_saver.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:provider/provider.dart';
import '../components/notifier/online_status_notifier.dart';
import '../components/user_group_loader.dart';
import 'fill_protocol_templates/categories_fillable_template.dart';
import 'package:app/components/date_formatter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DynamicFetcher fetcher = DynamicFetcher(endpoint: '/protocol');
  bool showNotch = false;
  List<Map<String, dynamic>> protocols = [];
  List<Map<String, dynamic>> cachedProtocols = [];
  final BackendTemplateSaver backendSaver = BackendTemplateSaver();
  final BackendProtocolSaver protocolSaver = BackendProtocolSaver();
  final FillableTemplateSaver templateSaver = FillableTemplateSaver();
  final UserGroupLoader groupLoader = UserGroupLoader();
  bool isLoading = false;
  bool isSearchActive = false;
  final TextEditingController searchController = TextEditingController();

  List<Map<String, dynamic>>? groupList;

  @override
  void initState() {
    super.initState();
    loadProtocolsAndUsers();
    fetchTemplates();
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

      final fetchedTemplates = await backendSaver.fetchTemplates(context);
      if (fetchedTemplates.isNotEmpty) {
        await templateSaver.clearAllTemplatesLocally();
        await templateSaver.saveAllTemplatesLocally(fetchedTemplates);
      }
    } catch (e) {
      return;
    }
  }

  Future<void> fetchProtocols() async {
    if (!fetcher.hasMore) {
      return;
    }

    try {
      final fetchedProtocols = await fetcher.fetchNextPage();
      setState(() {
        protocols.addAll(fetchedProtocols);
      });
    } catch (e) {
      return;
    }
  }

  Future<void> loadProtocolsAndUsers() async {
    if (!mounted) return;
        setState(() {
      isLoading = true;
    });

    try {
      await fetchProtocols();
      await loadGroups();
      groupList = await groupLoader.loadGroupsLocal();
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void startSearch() async {
    if (searchController.text.isEmpty) return;
    setState(() {
      if (cachedProtocols.isEmpty){
        cachedProtocols = List.from(protocols);
      }

      isSearchActive = true;
      protocols.clear();
      fetcher.startSearch(searchController.text);
    });

    await fetchProtocols();
  }

  void clearSearch() {
    setState(() {
      searchController.clear();
      isSearchActive = false;
      fetcher.clearSearch();
      if (cachedProtocols.isNotEmpty) {
        protocols = List.from(cachedProtocols);
        cachedProtocols.clear();
      }
    });
  }

  void handleOpenProtocol(BuildContext context, Map<String, dynamic> protocol, bool isDraft, int status) async {
    final categoryCount = (protocol['protocolModel']['Schema'] as List).length;

    final dynamic rawGroupId = protocol['groupID'];
    final String groupId = rawGroupId.first.toString();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoriesFillableTemplatePage(
          templateId: protocol['protocolModel']['id'],
          categoryCount: categoryCount,
          publishedProtocol: protocol,
          isWatchMode: !(status == 0 || isDraft),
          groupId: groupId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: !kIsWeb,
      appBar: AppBar(
        title: isSearchActive
            ? TextField(
          controller: searchController,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.search,
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear, size: 32,),
              onPressed: clearSearch,
            ),
          ),
          onSubmitted: (_) => startSearch(),
        )
            : Text(
          AppLocalizations.of(context)!.protocolListHeader,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (!isSearchActive)
            RoleWidget(
              requiredPermission: [
                Permission.readProtocols,
                Permission.readTemplates,
              ],
              allPermissionsRequired: true,
              blockContent: true,
              child: IconButton(
                icon: const Icon(
                  Icons.manage_search,
                  size: 32,
                ),
                onPressed: () {
                  setState(() {
                    isSearchActive = true;
                  });
                },
              ),
            ),
        ],
      ),
      body: RoleWidget(
        requiredPermission: [Permission.readProtocols],
        allPermissionsRequired: true,
        child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isLoading ? const Expanded(
              child: Center(child: CircularProgressIndicator(),
              ),
            ) :protocols.isEmpty ? Expanded(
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
                itemCount: protocols.length,
                itemBuilder: (context, index) {
                  final protocolData = protocols[index];
                  final protocol = protocolData['protocol'];

                  final displayName = ProtocolDisplayNameBuilder().buildProtocolDisplayName(protocol);
                  final bool isDraft = protocol['protocolModel']['markAsDraft'] == true;
                  final int status = protocol['protocolModel']['State'] ?? -1;
                  final dynamic rawGroupId = protocol['groupID'];
                  final String groupId = rawGroupId.first.toString();
                  String? groupName;
                  String statusText = '';
                  Color statusColor = Color(0xA6FFE082);

                  if (isDraft){
                    statusText = AppLocalizations.of(context)!.isDraft;
                    statusColor = Color(0xA6BDBDBD);
                  }
                  else if (status == 0) {
                    statusText = AppLocalizations.of(context)!.notApproved;
                    statusColor = Color(0xA6EF9A9A);
                  } else if (status == 2) {
                    statusText = AppLocalizations.of(context)!.approved;
                    statusColor = Color(0xA6A5D6A7);
                  }else{
                    statusText = AppLocalizations.of(context)!.sentToEvaluate;
                  }

                  if (groupList != null) {
                    final match = groupList!.firstWhere(
                        (g) => g['id'] == groupId,
                        orElse: () => {},
                    );
                    if (match.isNotEmpty){
                      groupName = match['name'];
                    }
                  }

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                    if (status == 0 || status == 1 || status == 2 || isDraft) {
                      handleOpenProtocol(context, protocol, isDraft, status);
                    }
                  },
                  child: Card(
                    color: statusColor,
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0.0),
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Titel
                              Text(
                                displayName,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),

                              // Datum + Version
                              Row(
                                children: [
                                  Icon(Icons.calendar_today, size: 20, color: Colors.grey[700]),
                                  const SizedBox(width: 4),
                                  Text(
                                    DateFormatter().parseAndFormatDate(protocol['protocolModel']['date']),
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${AppLocalizations.of(context)!.version}: ${protocol['protocolModel']['version']}',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),

                              // Optional: Gruppenname anzeigen, wenn vorhanden
                              if (groupName != null) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: statusColor,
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
                                          color: Colors.black87,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              if (groupName == null) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: statusColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.info_outline, size: 16, color: Colors.deepOrange),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          AppLocalizations.of(context)!.noLongerMemberInfo,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.deepOrange,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              // Aktionsleiste
                              if (status == 0 || status == 1 || status == 2 || isDraft)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    RoleWidget(
                                      requiredPermission: [
                                        Permission.readTemplates,
                                        Permission.writeProtocols,
                                      ],
                                      allPermissionsRequired: true,
                                      blockContent: true,
                                      child: IconButton(
                                        icon: Icon(
                                          status == 0 || isDraft ? Icons.edit : Icons.visibility,
                                          color: const Color(0xFF202020),
                                        ),
                                        onPressed: () async {
                                          final categoryCount = (protocol['protocolModel']['Schema'] as List).length;

                                          final dynamic rawGroupId = protocol['groupID'];
                                          final String groupId = rawGroupId.first.toString();

                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => CategoriesFillableTemplatePage(
                                                templateId: protocol['protocolModel']['id'],
                                                categoryCount: categoryCount,
                                                publishedProtocol: protocol,
                                                isWatchMode: !(status == 0 || isDraft),
                                                groupId: groupId,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    if (status == 0 || status == 1)
                                      RoleWidget(
                                        requiredPermission: [Permission.writeProtocols, Permission.writeGroupProtocols],
                                        allPermissionsRequired: false,
                                        blockContent: true,
                                        child: IconButton(
                                          icon: const Icon(Icons.delete, color: Color(0xFF202020)),
                                          onPressed: () async {
                                            final confirm = await showUnfocusingDialog<bool>(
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
                                              await protocolSaver.deleteProtocolOnBackend(protocol['id'], context);
                                              setState(() {
                                                protocols.removeWhere((p) => p['protocol']['id'] == protocol['id']);
                                              });
                                            }
                                          },
                                        ),
                                      ),
                                  ],
                                ),
                            ],
                          ),

                          // Status Badge oben rechts
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                              decoration: BoxDecoration(
                                color: statusColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                statusText,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  );
                },
              ),
            ),
            if (protocols.length >= 10)
            const SizedBox(height: 16.0),
            if (protocols.length >= 10)
            Center(
              child: ElevatedButton(
                onPressed: isLoading ? null : fetchProtocols,
                child: Text(AppLocalizations.of(context)!.loadMore),
              ),
            ),
          ],
        ),
      ),
      ),
      floatingActionButton: RoleWidget(
          requiredPermission: [Permission.readTemplates, Permission.writeProtocols],
          blockContent: true,
          allPermissionsRequired: true,
          child: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => OverviewFillableTemplatePage()
                ),
              );
            },
            tooltip: AppLocalizations.of(context)!.navBarItemCreate,
            child: const Icon(Icons.add),
          ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      bottomNavigationBar: NavBar(
        shape: showNotch ? const CircularNotchedRectangle() : null,
      ),
    );
  }
}
