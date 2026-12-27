import 'dart:async';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/early_access_badge.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:app/components/dynamic_fetcher.dart';
import 'package:app/components/saver/protocol_template_fill_related/backend_protocol_saver.dart';
import 'package:app/pages/fill_protocol_templates/overview_fillable_templates.dart';
import 'package:flutter/material.dart';
import 'package:app/components/nav_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/protocol_display_name_builder.dart';
import 'package:app/components/saver/protocol_template_fill_related/fillable_template_saver.dart';
import 'package:app/components/base_confirmation_dialog.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:provider/provider.dart';
import '../components/floating_action_button.dart';
import '../components/notifier/online_status_notifier.dart';
import '../components/user_group_loader.dart';
import 'fill_protocol_templates/categories_fillable_template.dart';
import 'package:app/components/date_formatter.dart';
import 'package:app/components/time/local_date_time.dart';
import '../components/deep_link_handler.dart';
import '../components/alarm_import_service.dart';
import '../src/error_reports/error_report_prompt.dart';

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
  Map<String, String> protocolGroupNames = {};
  bool canOpenTemplateOverview = false;

  DateTime? filterDateFrom;
  DateTime? filterDateTo;
  int? filterState;
  String? filterGroupId;
  String? filterTemplateId;

  List<Map<String, dynamic>> filterableGroups = [];
  List<Map<String, dynamic>> filterableTemplates = [];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    unawaited(loadFilterTemplates());
    canOpenTemplateOverview = true;
    unawaited(loadFilterGroups());

    await loadProtocolsAndUsers();

    if (mounted) unawaited(ErrorReportPrompt.maybePromptApp(context));
  }

  // Loads the groups the user can filter by.
  // The stored list is shown first and then refreshed.
  Future<void> loadFilterGroups() async {
    final cached = await groupLoader.loadGroupsForProtocolFilterLocal();
    if (cached.isNotEmpty && mounted) {
      setState(() {
        filterableGroups = cached;
      });
    }

    if (!mounted) return;
    final backendOk = await context.read<OnlineStatusNotifier>().checkBackendReachable();
    if (!backendOk) return;

    final groups = await groupLoader.loadGroupsForProtocolFilter();
    if (!mounted || groups.isEmpty) return;
    setState(() {
      filterableGroups = groups;
    });
  }

  Future<void> loadFilterTemplates() async {
    final templates = await templateSaver.loadAllTemplatesLocally();
    final seenIds = <String>{};
    final options = <Map<String, dynamic>>[];
    for (final template in templates) {
      final id = template['id']?.toString();
      if (id == null || id.isEmpty || !seenIds.add(id)) continue;
      final templateModel = template['templateModel'];
      final name = (templateModel is Map) ? templateModel['Name']?.toString() : null;
      options.add({'id': id, 'name': name ?? id});
    }
    options.sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));

    if (!mounted) return;
    setState(() {
      filterableTemplates = options;
    });
  }

  Future<void> processPendingAlarmData() async {
    final pendingAlarmData = DeepLinkHandler.pendingAlarmData;
    final pendingAlarmSource = DeepLinkHandler.pendingAlarmSource;

    if (pendingAlarmData != null && pendingAlarmSource != null) {
      DeepLinkHandler.pendingAlarmData = null;
      DeepLinkHandler.pendingAlarmSource = null;

      if (mounted) {
        await AlarmImportService.handleAlarmImport(
          context,
          pendingAlarmData,
          pendingAlarmSource,
        );
      }
    }
  }

  Future<void> loadGroups() async {
    final groups = await groupLoader.loadGroupsLocal();
    final names = await groupLoader.loadGroupNamesForProtocolsLocal();
    if (!mounted) return;
    setState(() {
      groupList = groups;
      protocolGroupNames = names;
    });
  }

  String subgroupInfoText(BuildContext context, String groupId) {
    final name = protocolGroupNames[groupId];
    return name != null
        ? AppLocalizations.of(context)!.protocolSubgroupInfoNamed(name)
        : AppLocalizations.of(context)!.protocolSubgroupInfo;
  }

  Future<void> loadAllowedGroupForTemplates(List<Map<String, dynamic>> fetchedTemplates) async {
    final ids = fetchedTemplates
        .map((t) => t['id'])
        .whereType<String>()
        .toList();
    await groupLoader.loadGroupsFromAllowedList(ids);
  }

  // The stored templates are shown until the new ones are loaded.
  Future<void> fetchTemplates() async {
    try {
      await loadFilterTemplates();
      if (!mounted) return;

      final backendOk = await context.read<OnlineStatusNotifier>().checkBackendReachable();
      if (!backendOk) {
        if (!mounted) return;
        setState(() {
          canOpenTemplateOverview = true;
        });
        return;
      }

      final fetchedTemplates = await backendSaver.fetchTemplates(context);
      if (fetchedTemplates.isNotEmpty) {
        await templateSaver.clearAllTemplatesLocally();
        await templateSaver.saveAllTemplatesLocally(fetchedTemplates);
      }
      await loadAllowedGroupForTemplates(fetchedTemplates);
      await loadFilterTemplates();
      if (!mounted) return;
      setState(() {
        canOpenTemplateOverview = true;
      });
    } catch (e) {
      return;
    }
  }

  Future<void> fetchProtocols() async {
    if (!fetcher.hasMore) {
      return;
    }

    try {
      final fetched = await fetcher.fetchNextPage(
        dateFrom: filterDateFrom,
        dateTo: filterDateTo,
        state: filterState,
        groupId: filterGroupId,
        templateId: filterTemplateId,
      );

      if (!mounted) return;
      setState(() {
        protocols.addAll(fetched);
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
      isLoading = true;
      protocols.clear();
      fetcher.startSearch(searchController.text);
    });

    try {
      await fetchProtocols();
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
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

  bool? isSubgroupProtocol(String groupId) {
    if (groupList == null) return null;
    return !groupList!.any((g) => g['id']?.toString() == groupId);
  }

  void handleOpenProtocol(BuildContext context, Map<String, dynamic> protocol, bool isDraft, int status) async {
    final categoryCount = (protocol['protocolModel']['Schema'] as List).length;

    final dynamic rawGroupId = protocol['groupID'];
    final String groupId = rawGroupId.first.toString();

    final bool? isSubgroup = isSubgroupProtocol(groupId);

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoriesFillableTemplatePage(
          templateId: protocol['protocolModel']['id'],
          categoryCount: categoryCount,
          publishedProtocol: protocol,
          isWatchMode: !(status == 0 || isDraft),
          isSubgroup: isSubgroup,
          groupId: groupId,
        ),
      ),
    );
  }

  void clearFiltersAndReload() async {
    setState(() {
      filterDateFrom = null;
      filterDateTo = null;
      filterState = null;
      filterGroupId = null;
      filterTemplateId = null;
      fetcher.resetPagination();
      protocols.clear();
    });

    await fetchProtocols();
  }

  Future<void> _removeFilter({
    bool dateFrom = false,
    bool dateTo = false,
    bool state = false,
    bool groupId = false,
    bool templateId = false,
  }) async {
    setState(() {
      if (dateFrom) filterDateFrom = null;
      if (dateTo) filterDateTo = null;
      if (state) filterState = null;
      if (groupId) filterGroupId = null;
      if (templateId) filterTemplateId = null;
      fetcher.resetPagination();
      protocols.clear();
    });
    await fetchProtocols();
  }

  int get _activeFilterCount {
    var count = 0;
    if (filterDateFrom != null) count++;
    if (filterDateTo != null) count++;
    if (filterState != null) count++;
    if (filterGroupId != null) count++;
    if (filterTemplateId != null) count++;
    return count;
  }

  String _statusFilterLabel(int state) {
    switch (state) {
      case 0:
        return AppLocalizations.of(context)!.notApproved;
      case 2:
        return AppLocalizations.of(context)!.approved;
      default:
        return AppLocalizations.of(context)!.sentToEvaluate;
    }
  }

  Future<void> _openFilterSheet() async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
          child: _ProtocolFilterSheet(
            initialDateFrom: filterDateFrom,
            initialDateTo: filterDateTo,
            initialState: filterState,
            initialGroupId: filterGroupId,
            initialTemplateId: filterTemplateId,
            groups: filterableGroups,
            templates: filterableTemplates,
            onApply: (dateFrom, dateTo, state, groupId, templateId) async {
              setState(() {
                filterDateFrom = dateFrom;
                filterDateTo = dateTo;
                filterState = state;
                filterGroupId = groupId;
                filterTemplateId = templateId;
                fetcher.resetPagination();
                protocols.clear();
              });
              await fetchProtocols();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar(ThemeData theme) {
    final l10n = AppLocalizations.of(context)!;
    final chips = <Widget>[
      if (filterDateFrom != null)
        _filterChip(
          theme,
          icon: Icons.calendar_today,
          label: LocalDateTimeCodec.formatDateTime(filterDateFrom!),
          onDeleted: () => _removeFilter(dateFrom: true),
        ),
      if (filterDateTo != null)
        _filterChip(
          theme,
          icon: Icons.calendar_month,
          label: LocalDateTimeCodec.formatDateTime(filterDateTo!),
          onDeleted: () => _removeFilter(dateTo: true),
        ),
      if (filterState != null)
        _filterChip(
          theme,
          icon: Icons.flag_outlined,
          label: _statusFilterLabel(filterState!),
          onDeleted: () => _removeFilter(state: true),
        ),
      if (filterGroupId != null)
        _filterChip(
          theme,
          icon: Icons.group_outlined,
          label: filterableGroups.firstWhere(
                (g) => g['id']?.toString() == filterGroupId,
                orElse: () => <String, dynamic>{},
              )['name']?.toString() ??
              filterGroupId!,
          onDeleted: () => _removeFilter(groupId: true),
        ),
      if (filterTemplateId != null)
        _filterChip(
          theme,
          icon: Icons.description_outlined,
          label: filterableTemplates.firstWhere(
                (t) => t['id']?.toString() == filterTemplateId,
                orElse: () => <String, dynamic>{},
              )['name']?.toString() ??
              filterTemplateId!,
          onDeleted: () => _removeFilter(templateId: true),
        ),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _openFilterSheet,
                icon: Badge(
                  label: Text('$_activeFilterCount'),
                  isLabelVisible: _activeFilterCount > 0,
                  child: const Icon(Icons.filter_list_rounded, size: 20),
                ),
                label: Text(l10n.filterButtonLabel),
              ),
              if (_activeFilterCount > 0) ...[
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: clearFiltersAndReload,
                  icon: const Icon(Icons.restart_alt_rounded, color: Colors.redAccent),
                  label: Text(
                    l10n.resetFiltersButtonLabel,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              ],
            ],
          ),
          if (chips.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: chips),
          ],
        ],
      ),
    );
  }

  // The chip colors are set here, so they are readable in dark mode.
  Widget _filterChip(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required VoidCallback onDeleted,
  }) {
    final onChipColor = theme.colorScheme.onSurface;
    return InputChip(
      avatar: Icon(icon, size: 18, color: onChipColor),
      label: Text(label, overflow: TextOverflow.ellipsis),
      labelStyle: TextStyle(color: onChipColor),
      deleteIconColor: onChipColor,
      onDeleted: onDeleted,
      backgroundColor: theme.brightness == Brightness.light
          ? theme.colorScheme.surfaceContainerLow
          : theme.colorScheme.surfaceContainerHigh,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBody: true,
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
            : Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                AppLocalizations.of(context)!.protocolListHeader,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const EarlyAccessBadge(compact: true),
          ],
        ),
        actions: [
          if (!isSearchActive)
            RoleWidget(
              requiredPermission: [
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
        requiredPermission: [],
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
            _buildFilterBar(theme),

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

                  final bool isApproved = status == 2 && !isDraft;

                  if (isApproved) {
                    return Card(
                      elevation: 2,
                      color: statusColor,
                      child: ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                        leading: const Icon(Icons.check_circle, size: 18),
                        title: Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.calendar_today, size: 14, color: Colors.grey[700]),
                                const SizedBox(width: 4),
                                Text(
                                  DateFormatter().parseAndFormatDate(protocol['protocolModel']['date']),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            if (groupName != null) ...[
                              const SizedBox(height: 4),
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
                                  color: statusColor.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.info_outline, size: 16, color: Colors.deepOrange),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        subgroupInfoText(context, groupId),
                                        style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.blueGrey
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        trailing: Container(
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
                        onTap: () {
                          handleOpenProtocol(context, protocol, isDraft, status);
                        },
                      ),
                    );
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
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0.0),
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                    color: statusColor.withValues(alpha: 0.4),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.info_outline, size: 16, color: Colors.deepOrange),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          subgroupInfoText(context, groupId),
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.blueGrey
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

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

                                          final bool? isSubgroup = isSubgroupProtocol(groupId);

                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => CategoriesFillableTemplatePage(
                                                templateId: protocol['protocolModel']['id'],
                                                categoryCount: categoryCount,
                                                publishedProtocol: protocol,
                                                isWatchMode: !(status == 0 || isDraft),
                                                isSubgroup: isSubgroup,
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
                  ),
                  );
                },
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
        child: GlassFloatingActionButton(
          onPressed: () {
            if (!canOpenTemplateOverview) {
              InfoNotification(
                AppLocalizations.of(context)!.templatesStillLoadingMessage,
                Icons.info_outline,
              ).show(context);
              return;
            }

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OverviewFillableTemplatePage(),
              ),
            );
          },
          tooltip: AppLocalizations.of(context)!.navBarItemCreate,
          child: const Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: const HomeNavFabLocation(),
      bottomNavigationBar: const NavBar(),
    );
  }
}

typedef _FilterApplyCallback = void Function(
  DateTime? dateFrom,
  DateTime? dateTo,
  int? state,
  String? groupId,
  String? templateId,
);

// Filter options in a bottom sheet, applied all at once.
class _ProtocolFilterSheet extends StatefulWidget {
  final DateTime? initialDateFrom;
  final DateTime? initialDateTo;
  final int? initialState;
  final String? initialGroupId;
  final String? initialTemplateId;
  final List<Map<String, dynamic>> groups;
  final List<Map<String, dynamic>> templates;
  final _FilterApplyCallback onApply;

  const _ProtocolFilterSheet({
    required this.initialDateFrom,
    required this.initialDateTo,
    required this.initialState,
    required this.initialGroupId,
    required this.initialTemplateId,
    required this.groups,
    required this.templates,
    required this.onApply,
  });

  @override
  State<_ProtocolFilterSheet> createState() => _ProtocolFilterSheetState();
}

class _ProtocolFilterSheetState extends State<_ProtocolFilterSheet> {
  DateTime? _dateFrom;
  DateTime? _dateTo;
  int? _state;
  String? _groupId;
  String? _templateId;

  @override
  void initState() {
    super.initState();
    _dateFrom = widget.initialDateFrom;
    _dateTo = widget.initialDateTo;
    _state = widget.initialState;
    _groupId = widget.initialGroupId;
    _templateId = widget.initialTemplateId;
  }

  Future<void> _pickDateFrom() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateFrom ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dateFrom = picked);
  }

  Future<void> _pickDateTo() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateTo ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dateTo = picked);
  }

  // The chip colors are set here, so they are readable in dark mode.
  Widget _dateField({
    required IconData icon,
    required String hint,
    required DateTime? value,
    required VoidCallback onPick,
    required VoidCallback onClear,
  }) {
    if (value == null) {
      return OutlinedButton.icon(
        onPressed: onPick,
        icon: Icon(icon, size: 18),
        label: Text(hint, overflow: TextOverflow.ellipsis),
      );
    }
    final onChipColor = Theme.of(context).colorScheme.onSurface;
    return InputChip(
      avatar: Icon(icon, size: 18, color: onChipColor),
      label: Text(
        LocalDateTimeCodec.formatDateTime(value),
        overflow: TextOverflow.ellipsis,
      ),
      labelStyle: TextStyle(color: onChipColor),
      deleteIconColor: onChipColor,
      onPressed: onPick,
      onDeleted: onClear,
    );
  }

  Widget _labeledDropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24), bottom: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.filterSheetTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _dateField(
                    icon: Icons.calendar_today,
                    hint: l10n.selectStartDateShort,
                    value: _dateFrom,
                    onPick: _pickDateFrom,
                    onClear: () => setState(() => _dateFrom = null),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _dateField(
                    icon: Icons.calendar_month,
                    hint: l10n.selectEndDateShort,
                    value: _dateTo,
                    onPick: _pickDateTo,
                    onClear: () => setState(() => _dateTo = null),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _labeledDropdown<int?>(
              label: l10n.selectStatus,
              value: _state,
              items: [
                DropdownMenuItem<int?>(value: null, child: Text(l10n.statsEmptyValue)),
                DropdownMenuItem<int?>(value: 0, child: Text(l10n.notApproved)),
                DropdownMenuItem<int?>(value: 1, child: Text(l10n.sentToEvaluate)),
                DropdownMenuItem<int?>(value: 2, child: Text(l10n.approved)),
              ],
              onChanged: (v) => setState(() => _state = v),
            ),
            const SizedBox(height: 12),
            _labeledDropdown<String?>(
              label: l10n.selectGroupFilter,
              value: _groupId,
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(l10n.statsEmptyValue)),
                ...widget.groups.map((g) => DropdownMenuItem<String?>(
                      value: g['id']?.toString(),
                      child: Text(g['name']?.toString() ?? g['id'].toString(), overflow: TextOverflow.ellipsis),
                    )),
              ],
              onChanged: (v) => setState(() => _groupId = v),
            ),
            const SizedBox(height: 12),
            _labeledDropdown<String?>(
              label: l10n.selectProtocolFilter,
              value: _templateId,
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(l10n.statsEmptyValue)),
                ...widget.templates.map((t) => DropdownMenuItem<String?>(
                      value: t['id']?.toString(),
                      child: Text(t['name']?.toString() ?? t['id'].toString(), overflow: TextOverflow.ellipsis),
                    )),
              ],
              onChanged: (v) => setState(() => _templateId = v),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _dateFrom = null;
                        _dateTo = null;
                        _state = null;
                        _groupId = null;
                        _templateId = null;
                      });
                    },
                    child: Text(l10n.resetFiltersButtonLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onApply(_dateFrom, _dateTo, _state, _groupId, _templateId);
                      Navigator.of(context).pop();
                    },
                    child: Text(l10n.applyFiltersButtonLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
