import 'dart:async';
import 'package:app/components/date_formatter.dart';
import 'package:app/components/dynamic_fetcher.dart';
import 'package:app/components/notifier/protocol_evaluation_notifier.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:flutter/material.dart';
import 'package:app/components/nav_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/protocol_display_name_builder.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/pages/fill_protocol_templates/categories_fillable_template.dart';
import 'package:provider/provider.dart';
import 'package:app/components/user_group_loader.dart';

class OverviewEvaluateProtocolsPage extends StatefulWidget {
  const OverviewEvaluateProtocolsPage({super.key});

  @override
  State<OverviewEvaluateProtocolsPage> createState() =>
      _OverviewEvaluateProtocolsPageState();
}

class _OverviewEvaluateProtocolsPageState
    extends State<OverviewEvaluateProtocolsPage> {
  final DynamicFetcher fetcher = DynamicFetcher(endpoint: '/protocol/evaluate');
  final UserGroupLoader groupLoader = UserGroupLoader();
  bool showNotch = false;
  List<Map<String, dynamic>> protocols = [];
  List<Map<String, dynamic>> groupList = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadProtocolsAndTemplates();
  }

  Future<void> loadGroups() async {
    groupList = await groupLoader.loadGroupsLocal();
  }

  Future<void> fetchProtocols() async {
    if (!fetcher.hasMore) {
      return;
    }

    try {
      final fetchedProtocols = await fetcher.fetchNextPage(statusFilter: true, status: 1, draftFilter: true);
      setState(() {
        protocols.addAll(fetchedProtocols);
      });
    } catch (e) {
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
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProtocolEvaluationNotifier>(
      builder: (context, notifier, child) {
        if (notifier.statusChanged) {
          notifier.resetStatus();
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              if (notifier.statusChanged == true){
                await loadProtocolsAndTemplates();
              }
            });
        }
        return RoleWidget(
          requiredPermission: [Permission.manageProtocols],
          child: Scaffold(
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
                                itemCount: protocols.length,
                                itemBuilder: (context, index) {
                                  final protocolData = protocols[index];
                                  final protocol = protocolData['protocol'];

                                  final displayName = ProtocolDisplayNameBuilder().buildProtocolDisplayName(protocol);

                                  return Card(
                                    elevation: 4,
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
                                              children: (protocol['groupID'] as List<dynamic>? ?? [])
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
                                        icon: const Icon(
                                            Icons
                                                .fact_check_rounded,
                                            color: Color(0xFF202020)),
                                        onPressed: () async {
                                          final categoryCount = (protocol['protocolModel']['Schema'] as List).length;

                                          final dynamic rawGroupId = protocol['groupID'];
                                          final String groupId = rawGroupId.first.toString();

                                          await Navigator.push(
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
                                        },
                                      ),
                                      onTap: () async {
                                        final categoryCount = (protocol['protocolModel']['Schema'] as List).length;

                                        final dynamic rawGroupId = protocol['groupID'];
                                        final String groupId = rawGroupId.first.toString();

                                        await Navigator.push(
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
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                  if (fetcher.hasMore)
                  const SizedBox(height: 16.0),
                  if (fetcher.hasMore)
                  Center(
                    child: ElevatedButton(
                      onPressed: isLoading ? null : fetchProtocols,
                      child: Text(AppLocalizations.of(context)!.loadMore),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: NavBar(
              shape: showNotch ? const CircularNotchedRectangle() : null,
            ),
          ),
        );
      },
    );
  }
}
