import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/statistics_helper.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/pages/evaluate_protocols/overview_evaluate_protocols.dart';
import 'statistics_tab_header.dart';

// Style of the range selection.
final ButtonStyle _kRangeSegmentStyle = SegmentedButton.styleFrom(
  selectedBackgroundColor: Colors.blueGrey,
  selectedForegroundColor: Colors.white,
);

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> with AutomaticKeepAliveClientMixin {
  final StatisticHelper statisticHelper = StatisticHelper();

  String range = 'week';
  Map<String, dynamic>? dashboard;
  bool isLoading = true;
  bool hasError = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  // Outdated answers of a previous selection are ignored.
  Future<void> loadDashboard() async {
    final requestedRange = range;
    setState(() {
      isLoading = true;
      hasError = false;
    });

    final result = await statisticHelper.fetchDashboard(range: requestedRange);
    if (!mounted || requestedRange != range) return;

    setState(() {
      dashboard = result;
      hasError = result == null;
      isLoading = false;
    });
  }

  void selectRange(String newRange) {
    if (newRange == range) return;
    setState(() => range = newRange);
    loadDashboard();
  }

  Future<void> openEvaluation() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const OverviewEvaluateProtocolsPage()),
    );
    if (mounted) loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;

    return RefreshIndicator(
      color: Colors.blueGrey,
      onRefresh: loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.of(context).viewPadding.bottom + 110,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StatisticsTabHeader(
                title: l10n.dashboardTab,
                subtitle: l10n.dashboardSubtitle,
                infoParagraphs: [l10n.dashboardInfo],
              ),
              const SizedBox(height: 16),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'today', label: Text(l10n.dashboardRangeToday)),
                  ButtonSegment(value: 'week', label: Text(l10n.dashboardRangeWeek)),
                  ButtonSegment(value: 'month', label: Text(l10n.dashboardRangeMonth)),
                ],
                selected: {range},
                showSelectedIcon: false,
                style: _kRangeSegmentStyle,
                onSelectionChanged: (selection) => selectRange(selection.first),
              ),
              const SizedBox(height: 16),
              ..._buildContent(context, l10n),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context, AppLocalizations l10n) {
    if (isLoading && dashboard == null) {
      return const [
        Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (hasError || dashboard == null) {
      return [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(l10n.dashboardLoadError, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                TextButton(onPressed: loadDashboard, child: Text(l10n.retryButton)),
              ],
            ),
          ),
        ),
      ];
    }

    final data = dashboard!;
    final protocolCount = (data['protocolCount'] as num?)?.toInt() ?? 0;
    final openApprovals = (data['openApprovals'] as num?)?.toInt();

    return [
      if (isLoading)
        LinearProgressIndicator(color: Colors.blueGrey, backgroundColor: Colors.blueGrey.shade100),
      _CountCard(data: data, range: range),
      if (openApprovals != null) ...[
        const SizedBox(height: 12),
        _ApprovalsCard(count: openApprovals, onTap: openEvaluation),
      ],
      const SizedBox(height: 12),
      if (protocolCount == 0)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(Icons.inbox_outlined, size: 40, color: Theme.of(context).colorScheme.onSurfaceVariant),
                const SizedBox(height: 8),
                Text(
                  range == 'today' ? l10n.dashboardEmptyToday : l10n.dashboardEmptyRange,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        )
      else ...[
        _TopListCard(
          title: l10n.dashboardTopGroups,
          icon: Icons.groups,
          entries: _entries(data['topGroups']),
          moreText: _moreCount(data['moreGroupCount']) > 0
              ? l10n.dashboardMoreGroups(_moreCount(data['moreGroupCount']), _moreCount(data['moreGroupProtocolCount']))
              : null,
        ),
        const SizedBox(height: 12),
        _TopListCard(
          title: l10n.dashboardTopTemplates,
          icon: Icons.description_outlined,
          entries: _entries(data['topTemplates']),
          moreText: _moreCount(data['moreTemplateCount']) > 0
              ? l10n.dashboardMoreTemplates(_moreCount(data['moreTemplateCount']), _moreCount(data['moreTemplateProtocolCount']))
              : null,
        ),
      ],
    ];
  }

  static List<Map<String, dynamic>> _entries(dynamic raw) =>
      (raw as List<dynamic>? ?? const []).whereType<Map<String, dynamic>>().toList();

  static int _moreCount(dynamic raw) => (raw as num?)?.toInt() ?? 0;
}

class _CountCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String range;

  const _CountCard({required this.data, required this.range});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final count = (data['protocolCount'] as num?)?.toInt() ?? 0;
    final previous = (data['previousProtocolCount'] as num?)?.toInt() ?? 0;
    final delta = count - previous;
    final deltaText = delta > 0 ? '+$delta' : (delta < 0 ? '−${delta.abs()}' : '±0');
    final deltaColor = delta > 0
        ? Colors.green.shade700
        : (delta < 0 ? Colors.red.shade700 : theme.colorScheme.onSurfaceVariant);

    final from = DateTime.tryParse(data['from']?.toString() ?? '');
    final to = DateTime.tryParse(data['to']?.toString() ?? '');
    final period = from == null || to == null
        ? ''
        : (from == to
            ? LocalDateTimeCodec.formatDate(from)
            : '${LocalDateTimeCodec.formatDate(from)} – ${LocalDateTimeCodec.formatDate(to)}');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.dashboardProtocolCount, style: theme.textTheme.titleMedium),
            if (period.isNotEmpty)
              Text(period, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 8),
            Text('$count', style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              range == 'today' ? l10n.dashboardCompareToday(deltaText) : l10n.dashboardComparePrevious(deltaText),
              style: theme.textTheme.bodyMedium?.copyWith(color: deltaColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _ApprovalsCard extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _ApprovalsCard({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: Icon(Icons.check_circle_rounded, color: count > 0 ? Colors.orange.shade700 : theme.colorScheme.onSurfaceVariant),
        title: Text(l10n.dashboardOpenApprovals),
        subtitle: Text(l10n.dashboardOpenApprovalsHint),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$count', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

class _TopListCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Map<String, dynamic>> entries;
  final String? moreText;

  const _TopListCard({
    required this.title,
    required this.icon,
    required this.entries,
    required this.moreText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
                ],
              ),
            ),
            const SizedBox(height: 4),
            for (final entry in entries)
              ListTile(
                dense: true,
                title: Text(entry['name']?.toString() ?? '–', overflow: TextOverflow.ellipsis),
                trailing: Text(
                  '${(entry['count'] as num?)?.toInt() ?? 0}',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            if (moreText != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(
                  moreText!,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
