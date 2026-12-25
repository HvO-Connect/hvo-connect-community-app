import 'dart:async';
import 'package:app/components/date_formatter.dart';
import 'package:app/components/dynamic_fetcher.dart';
import 'package:app/components/http_request.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:flutter/material.dart';
import 'package:app/components/nav_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/protocol_display_name_builder.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/pages/fill_protocol_templates/categories_fillable_template.dart';
import '../../components/user_group_loader.dart';

class OverviewEvaluateProtocolsPage extends StatefulWidget {
  const OverviewEvaluateProtocolsPage({super.key});

  @override
  State<OverviewEvaluateProtocolsPage> createState() =>
      _OverviewEvaluateProtocolsPageState();
}

class _OverviewEvaluateProtocolsPageState
    extends State<OverviewEvaluateProtocolsPage> {
  late final DynamicFetcher fetcher = DynamicFetcher(
    endpoint: '/protocol/evaluate',
    isStillNeeded: () => mounted,
  );
  final UserGroupLoader groupLoader = UserGroupLoader();
  bool showNotch = false;
  List<Map<String, dynamic>> protocols = [];
  List<Map<String, dynamic>> groupList = [];
  Map<String, String> protocolGroupNames = {};
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadProtocolsAndTemplates();
  }

  Future<void> loadGroups() async {
    final groups = await groupLoader.loadGroupsLocal();
    final names = await groupLoader.loadGroupNamesForProtocolsLocal();
    setState(() {
      groupList = groups;
      protocolGroupNames = names;
    });
  }

  Future<void> fetchProtocols() async {
    if (!fetcher.hasMore) {
      return;
    }

    try {
      final fetchedProtocols = await fetcher.fetchNextPage(statusFilter: true, status: 1, draftFilter: true);
      if (!mounted) return;
      setState(() {
        protocols.addAll(fetchedProtocols);
      });
    } on RequestCancelledException {
      // Ignored on purpose.
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(
        AppLocalizations.of(context)!.protocolLoadError,
        Icons.error_outline,
      ).show(context);
    }
  }

  Future<void> loadProtocolsAndTemplates() async {
    setState(() {
      isLoading = true;
    });

    try {
      await fetchProtocols();
      await loadGroups();
    } finally {
      if (mounted) {
        setState(() {
        isLoading = false;
      });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
        return RoleWidget(
          requiredPermission: [Permission.manageProtocols, Permission.manageChildGroupProtocols],
          allPermissionsRequired: false,
          child: Scaffold(
            extendBody: true,
            appBar: AppBar(
              title: Text(
                AppLocalizations.of(context)!.profileEvaluateProtocolTemplateButton,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            body: Padding(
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
                      : protocols.isEmpty
                          ? Expanded(
                              child: Center(
                                child: Text(
                                  AppLocalizations.of(context)!
                                      .noProtocolsAvailable,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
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
                                itemCount: protocols.length + (fetcher.hasMore ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index == protocols.length){
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                                      child: Center(
                                        child: ElevatedButton(
                                          onPressed: isLoading ? null : fetchProtocols,
                                          child: Text(AppLocalizations.of(context)!.loadMore),
                                        ),
                                      ),
                                    );
                                  }
                                  final protocolData = protocols[index];
                                  final protocol = protocolData['protocol'];

                                  final ids = (protocol['groupID'] as List<dynamic>? ?? const [])
                                      .map((e) => e.toString())
                                      .toList();
                                  final namesById = {
                                    for (final g in groupList)
                                      if (g['id'] != null) g['id'].toString(): (g['name']?.toString() ?? '–'),
                                  };

                                  final matchedIds = ids.where((id) => namesById.containsKey(id)).toList();
                                  final unmatchedIds = ids.where((id) => !namesById.containsKey(id)).toList();
                                  final visibleMatched = matchedIds.take(2).toList();
                                  final extraUnmatched = unmatchedIds.length;

                                  final displayName = ProtocolDisplayNameBuilder().buildProtocolDisplayName(protocol);

                                  return Card(
                                    elevation: 2,
                                    child: ListTile(
                                            title: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  displayName,
                                                  style: Theme.of(context).textTheme.titleMedium,
                                                ),
                                                Text(
                                                  '${DateFormatter().parseAndFormatDate(protocol['protocolModel']['date'])} ',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium,
                                                ),
                                                if ((protocol['groupID'] as List?)?.isNotEmpty == true)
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
                                                          child: Row(
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                              const Icon(Icons.subdirectory_arrow_right, size: 16, color: Colors.green),
                                                              const SizedBox(width: 4),
                                                              Text(
                                                                protocolGroupNames[ids.first] != null
                                                                    ? AppLocalizations.of(context)!.protocolSubgroupInfoNamed(protocolGroupNames[ids.first]!)
                                                                    : AppLocalizations.of(context)!.protocolSubgroupInfoShort,
                                                                style: const TextStyle(fontSize: 13, color: Colors.green),
                                                              ),
                                                            ],
                                                          ),
                                                        ),

                                                      ...visibleMatched.map((id) => Container(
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
                                                              namesById[id] ?? '–',
                                                              style: const TextStyle(
                                                                fontSize: 13,
                                                                fontWeight: FontWeight.w500,
                                                                color: Colors.black87,
                                                              ),
                                                              overflow: TextOverflow.ellipsis,
                                                            ),
                                                          ],
                                                        ),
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
                                              icon: const Icon(
                                                  Icons
                                                      .fact_check_rounded,
                                                  color: Color(0xFF202020)),
                                              onPressed: () async {
                                                final categoryCount = (protocol['protocolModel']['Schema'] as List).length;

                                                final dynamic rawGroupId = protocol['groupID'];
                                                final String groupId = rawGroupId.first.toString();

                                                final result = await Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        CategoriesFillableTemplatePage(
                                                      templateId: protocol['protocolModel']['id'],
                                                      categoryCount:
                                                          categoryCount,
                                                      publishedProtocol:
                                                          protocol,
                                                      isEvaluationMode: true,
                                                          groupId: groupId,
                                                    ),
                                                  ),
                                                );

                                                if (result is Map && result['evaluated'] == true) {
                                                  final protocolId = result['protocolId'];
                                                  setState(() {
                                                    protocols.removeWhere((p) => p['protocol']?['id'] == protocolId);
                                                  });
                                                }
                                              },
                                            ),
                                          onTap: () async {
                                            final categoryCount = (protocol['protocolModel']['Schema'] as List).length;

                                            final dynamic rawGroupId = protocol['groupID'];
                                            final String groupId = rawGroupId.first.toString();

                                            final result = await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    CategoriesFillableTemplatePage(
                                                      templateId: protocol['protocolModel']['id'],
                                                      categoryCount:
                                                      categoryCount,
                                                      publishedProtocol:
                                                      protocol,
                                                      isEvaluationMode: true,
                                                      groupId: groupId,
                                                    ),
                                              ),
                                            );

                                            if (result is Map && result['evaluated'] == true) {
                                              final protocolId = result['protocolId'];
                                              setState(() {
                                                protocols.removeWhere((p) => p['protocol']?['id'] == protocolId);
                                              });
                                            }
                                          },
                                        ),
                                  );
                                },
                              ),
                            ),
                ],
              ),
            ),
            bottomNavigationBar: NavBar(),
          ),
        );
      }
}
