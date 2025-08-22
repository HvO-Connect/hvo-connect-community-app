import 'package:app/components/dialog_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/nav_bar.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/components/saver/protocol_template_creation_related/backend_template_saver.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/statistics_helper.dart';
import 'package:app/components/user_group_loader.dart';

class StatisticPage extends StatefulWidget {
  const StatisticPage({super.key});

  @override
  State<StatisticPage> createState() => _StatisticPageState();
}

class _StatisticPageState extends State<StatisticPage> {
  bool showNotch = false;
  bool isLoading = true;
  List<Map<String, dynamic>> templates = [];
  List<Map<String, dynamic>> groupList = [];
  final BackendTemplateSaver backendSaver = BackendTemplateSaver();
  final StatisticHelper statisticHelper = StatisticHelper();
  final UserGroupLoader groupLoader = UserGroupLoader();
  Map<String, dynamic>? statistics;

  String? selectedTemplateId;

  DateTime? startDate;
  DateTime? endDate;

  @override
  void initState() {
    super.initState();
    loadTemplatesData();
  }

  Future<void> loadGroups() async {
    groupList = await UserGroupLoader().loadGroupsForStatistic();
  }

  Future<void> fetchTemplates() async {
    try {
      final backendOk = await context.read<OnlineStatusNotifier>().checkBackendReachable();
      if (!backendOk) {
        ErrorNotification(
          AppLocalizations.of(context)!.offlineNoticeTitle,
          Icons.error_outline,
        ).show(context);
        return;
      }
      final fetchedTemplates = await backendSaver.fetchTemplatesForStatistics(context);
      if (fetchedTemplates.isNotEmpty) {
        setState(() {
          templates = fetchedTemplates;
        });
      }

    } catch (e) {
      return;
    }
  }

  Future<void> loadTemplatesData() async {
    setState(() {
      isLoading = true;
    });
    try {
        await loadGroups();
        await fetchTemplates();
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void showTemplateSelectionDialog() async {
    await showUnfocusingDialog(
      context: context,
      builder: (context) {
        return BaseDialog(
          title: AppLocalizations.of(context)!.selectTemplate,
          enableSearch: true,
          content: templates.map((template) {
            final id = template['id'];
            final name = template['templateModel']['Name'] ?? 'Unnamed';
            final groupIds = template['templateModel']['GroupIds'] as List<dynamic>? ?? [];

            String groupLabel = '';
            if (groupIds.isNotEmpty) {
              final match = groupList.firstWhere(
                    (g) => g['id'] == groupIds.first,
                orElse: () => {},
              );
              groupLabel = match['name'] ?? '';
            }

            final displayText = groupLabel.isNotEmpty ? "$name ($groupLabel)" : name;

            return RadioListTile<String>(
              value: id,
              groupValue: selectedTemplateId,
              title: Text(displayText),
              onChanged: (value) {
                setState(() {
                  selectedTemplateId = value;
                });
                Navigator.pop(context, value);
              },
            );
          }).toList(),
          searchCriteria: (widget, query) {
            if (widget is RadioListTile<String>) {
              return widget.title.toString().toLowerCase().contains(query.toLowerCase());
            }
            return false;
          },
          onClose: () => Navigator.pop(context),
        );
      },
    ).then((selectedId) async {
      if (selectedId != null) {
        setState(() {
          selectedTemplateId = selectedId;
        });
        await tryFetchStatistics(false);
      }
    });
  }

  Future<void> pickDate({
    required BuildContext context,
    required bool isStart,
  }) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: now,
    );

    if (pickedDate != null) {
      setState(() {
        if (isStart) {
          startDate = pickedDate;
        } else {
          endDate = DateTime(pickedDate.year, pickedDate.month, pickedDate.day, 23, 59, 999, 999 );
        }
      });
      await tryFetchStatistics(false);
    }
  }

  Future<void> tryFetchStatistics(bool buttonClick) async {
    if (selectedTemplateId != null && buttonClick){
      final stats = await statisticHelper.fetchStatistics(
        templateId: selectedTemplateId!,
      );

      if (stats != null) {
        setState(() {
          statistics = stats;
        });
      } else {
        ErrorNotification(AppLocalizations.of(context)!.statisticsFetchError, Icons.error_outline).show(context);
      }
    } else if (selectedTemplateId != null && startDate != null && endDate != null) {
      final stats = await statisticHelper.fetchStatistics(
        templateId: selectedTemplateId!,
        startDate: startDate!,
        endDate: endDate!,
      );

      if (stats != null) {
        setState(() {
          statistics = stats;
        });
      } else {
        ErrorNotification(AppLocalizations.of(context)!.statisticsFetchError, Icons.error_outline).show(context);
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return RoleWidget(
        requiredPermission: [Permission.readStatistics],
        allPermissionsRequired: false,
        child: Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.navBarItemStats,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: isLoading ? Center(
        child: CircularProgressIndicator(),
      ) : SingleChildScrollView(
        child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.protocolTemplateStatsInfo,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.normal),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.search),
                            label: Text(AppLocalizations.of(context)!.selectTemplate),
                            onPressed: showTemplateSelectionDialog,
                          ),
                          const SizedBox(height: 16),
                          if (selectedTemplateId != null)
                            Row(
                              children: [
                                const Icon(Icons.description, color: Colors.green),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    templates.firstWhere((t) => t['id'] == selectedTemplateId)['templateModel']['Name'],
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              ],
                            )
                          else
                            Text(AppLocalizations.of(context)!.protocolFillableMultiSelectPlaceholder),
                          const SizedBox(height: 16),
                          Text(AppLocalizations.of(context)!.selectStartDate,
                              style: Theme.of(context).textTheme.titleMedium),
                          TextButton.icon(
                            icon: const Icon(Icons.date_range),
                            label: Text(
                              startDate != null
                                  ? startDate!.toLocal().toString().split(' ')[0]
                                  : AppLocalizations.of(context)!.protocolFillableFieldDateSetButton,
                            ),
                            onPressed: () => pickDate(context: context, isStart: true),
                          ),

                          const SizedBox(height: 12),
                          Text(AppLocalizations.of(context)!.selectEndDate,
                              style: Theme.of(context).textTheme.titleMedium),
                          TextButton.icon(
                            icon: const Icon(Icons.date_range),
                            label: Text(
                              endDate != null
                                  ? endDate!.toLocal().toString().split(' ')[0]
                                  : AppLocalizations.of(context)!.protocolFillableFieldDateSetButton,
                            ),
                            onPressed: () => pickDate(context: context, isStart: false),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        label: Text(AppLocalizations.of(context)!.statsExecute),
                        icon: const Icon(Icons.analytics),
                        onPressed: () async {
                          tryFetchStatistics(false);
                        },
                      ),
                    ),
                  ],
                ),
                if (statistics != null) ...[
                  const SizedBox(height: 12),
                  buildStatisticsCard(statistics!, context),
                ],
              ],
            ),
          ),
        ],
      ),),),
      bottomNavigationBar: NavBar(
        shape: showNotch ? const CircularNotchedRectangle() : null,
      ),
    ),
    );
  }
}

Widget buildStatisticsCard(Map<String, dynamic> stats, BuildContext context) {
  final weekdayKeys = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  final weekdayLabelMap = {
    'monday': AppLocalizations.of(context)!.monday,
    'tuesday': AppLocalizations.of(context)!.tuesday,
    'wednesday': AppLocalizations.of(context)!.wednesday,
    'thursday': AppLocalizations.of(context)!.thursday,
    'friday': AppLocalizations.of(context)!.friday,
    'saturday': AppLocalizations.of(context)!.saturday,
    'sunday': AppLocalizations.of(context)!.sunday,
  };

  final weekdayAvgs = Map<String, dynamic>.from(stats['averagePerWeekday'])
      .map((k, v) => MapEntry(k.toString().toLowerCase(), v));
  final sortedWeekdays = weekdayKeys
      .where((k) => weekdayAvgs.containsKey(k))
      .map((k) => MapEntry(k, weekdayAvgs[k]))
      .toList()
    ..sort((a, b) => (b.value as num).compareTo(a.value as num));

  final topWeekdays = sortedWeekdays.take(2).toList();
  final remainingWeekdays = sortedWeekdays.skip(2).toList();

  final hourData = Map<String, dynamic>.from(stats['averagePerHourByWeekday'])
      .map((k, v) => MapEntry(k.toString().toLowerCase(), v));

  return SizedBox(
    width: double.infinity,
    child: Card(
      elevation: 4,
      child: ExpansionTile(
        title: Text(
          AppLocalizations.of(context)!.statsBasic,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.summarize),
                    const SizedBox(width: 6),
                    Text(
                      "${AppLocalizations.of(context)!.statsBasicSum}: ${stats['count']}",
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.date_range),
                    const SizedBox(width: 8),
                    Text(
                      "${AppLocalizations.of(context)!.statsBasicAvg}: ${stats['averagePerDay']}",
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "${AppLocalizations.of(context)!.statsBasicBestWeekday}:",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                ...topWeekdays.map((entry) => Text(
                  "${weekdayLabelMap[entry.key]}: ${entry.value}",
                  style: const TextStyle(fontSize: 16),
                )),
                const SizedBox(height: 8),
                ExpansionTile(
                  title: Text(
                    AppLocalizations.of(context)!.statsBasicAllWeekdays,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  children: remainingWeekdays
                      .map((entry) => ListTile(
                    dense: true,
                    title: Text(
                      "${weekdayLabelMap[entry.key]}: ${entry.value}",
                      style: const TextStyle(fontSize: 16),
                    ),
                  ))
                      .toList(),
                ),
                const SizedBox(height: 8),
                ExpansionTile(
                  title: Text(
                    AppLocalizations.of(context)!.statsBasicAvgWeekdayHour,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  children: weekdayKeys
                      .where((k) => hourData.containsKey(k))
                      .map((k) {
                    final Map<String, dynamic> hourly = Map<String, dynamic>.from(hourData[k]);
                    final label = weekdayLabelMap[k]!;

                    final maxVal = hourly.values.fold<num>(0, (prev, el) {
                      final v = el is int ? el : num.tryParse(el.toString()) ?? 0;
                      return v > prev ? v : prev;
                    });

                    return ExpansionTile(
                      title: Text(label),
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: List.generate(24, (hour) {
                              final hourStr = hour.toString();
                              final rawValue = hourly[hourStr];
                              final valueNum = rawValue is num
                                  ? rawValue
                                  : num.tryParse(rawValue?.toString() ?? '0') ?? 0;
                              final isMax = maxVal > 0 && valueNum == maxVal;

                              return Container(
                                width: 60,
                                margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: isMax ? Colors.blueGrey : Colors.grey.shade300,
                                    width: isMax ? 2 : 1,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                  color: isMax ? Colors.blueGrey.withOpacity(0.05) : null,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      "$hourStr ${AppLocalizations.of(context)!.statsBasicHour}",
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "$valueNum",
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}


