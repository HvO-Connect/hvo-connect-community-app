import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'statistics_info_card.dart';

class WeekdayLocalizations {
  WeekdayLocalizations(this._l10n);

  final AppLocalizations _l10n;

  List<String> get keys => [
    'monday','tuesday','wednesday','thursday','friday','saturday','sunday'
  ];

  List<String> get full => [
    _l10n.monday,
    _l10n.tuesday,
    _l10n.wednesday,
    _l10n.thursday,
    _l10n.friday,
    _l10n.saturday,
    _l10n.sunday,
  ];

  List<String> get short => [
    _l10n.mondayShort,
    _l10n.tuesdayShort,
    _l10n.wednesdayShort,
    _l10n.thursdayShort,
    _l10n.fridayShort,
    _l10n.saturdayShort,
    _l10n.sundayShort,
  ];
}

// Bar chart by weekday.
class WeekdayChart extends StatelessWidget {
  final Map<String, dynamic> stats;

  const WeekdayChart({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final weekdays = WeekdayLocalizations(AppLocalizations.of(context)!);

    final weekdayKeys = weekdays.keys;
    final weekdayShortLabels = weekdays.short;

    final weekdayAvgs = Map<String, dynamic>.from(stats['averagePerWeekday'] ?? {})
        .map((k, v) => MapEntry(k.toString().toLowerCase(), v));

    final barGroups = <BarChartGroupData>[];
    for (var i = 0; i < weekdayKeys.length; i++) {
      final value = (weekdayAvgs[weekdayKeys[i].toLowerCase()] as num?)?.toDouble() ?? 0;
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: value,
              color: Theme.of(context).colorScheme.primary,
              width: 20,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }

    double maxY = 0;
    for (var group in barGroups) {
      if (group.barRods.first.toY > maxY) {
        maxY = group.barRods.first.toY;
      }
    }

    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.statsChartWeekday,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: maxY > 0 ? maxY * 1.2 : 1,
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          return BarTooltipItem(
                            rod.toY.toStringAsFixed(2),
                            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index >= 0 && index < weekdayShortLabels.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(weekdayShortLabels[index], style: const TextStyle(fontSize: 12)),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) {
                            return Text(value.toStringAsFixed(1), style: const TextStyle(fontSize: 10));
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: const FlGridData(show: true, drawVerticalLine: false),
                    borderData: FlBorderData(show: false),
                    barGroups: barGroups,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Heatmap by weekday and hour.
class HourlyHeatmap extends StatelessWidget {
  final Map<String, dynamic> stats;

  const HourlyHeatmap({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final weekdays = WeekdayLocalizations(AppLocalizations.of(context)!);

    final weekdayKeys = weekdays.keys;
    final weekdayShortLabels = weekdays.short;

    final hourData = Map<String, dynamic>.from(stats['averagePerHourByWeekday'] ?? {})
        .map((k, v) => MapEntry(k.toString().toLowerCase(), v));

    double maxValue = 0;
    for (var day in weekdayKeys) {
      if (hourData.containsKey(day)) {
        final dayData = Map<String, dynamic>.from(hourData[day]);
        for (var hour = 0; hour < 24; hour++) {
          final value = (dayData[hour.toString()] as num?)?.toDouble() ?? 0;
          if (value > maxValue) maxValue = value;
        }
      }
    }

    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.statsBasicAvgWeekdayHour,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 40),
                        ...List.generate(24, (hour) => SizedBox(
                          width: 30,
                          child: Center(
                            child: Text('$hour', style: const TextStyle(fontSize: 10)),
                          ),
                        )),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ...List.generate(7, (dayIndex) {
                      final dayKey = weekdayKeys[dayIndex];
                      final dayData = hourData.containsKey(dayKey)
                          ? Map<String, dynamic>.from(hourData[dayKey])
                          : <String, dynamic>{};

                      return Row(
                        children: [
                          SizedBox(
                            width: 40,
                            child: Text(weekdayShortLabels[dayIndex], style: const TextStyle(fontSize: 12)),
                          ),
                          ...List.generate(24, (hour) {
                            final value = (dayData[hour.toString()] as num?)?.toDouble() ?? 0;
                            final intensity = maxValue > 0 ? value / maxValue : 0.0;
                            return Container(
                              width: 28,
                              height: 28,
                              margin: const EdgeInsets.all(1),
                              decoration: BoxDecoration(
                                color: Color.lerp(
                                  Colors.grey.shade200,
                                  Theme.of(context).colorScheme.primary,
                                  intensity,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Center(
                                child: value > 0
                                    ? Text(
                                        value.toStringAsFixed(1),
                                        style: TextStyle(
                                          fontSize: 8,
                                          color: intensity > 0.5 ? Colors.white : Colors.black,
                                        ),
                                      )
                                    : null,
                              ),
                            );
                          }),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Pie chart of the value distribution.
class ValueDistributionChart extends StatelessWidget {
  final Map<String, dynamic> stats;

  const ValueDistributionChart({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final fieldValueAnalysis = Map<String, dynamic>.from(stats['fieldValueAnalysis'] ?? {});

    if (fieldValueAnalysis.isEmpty) {
      return StatisticsInfoCard(text: AppLocalizations.of(context)!.statsNoData);
    }

    final sortedEntries = fieldValueAnalysis.entries.toList()
      ..sort((a, b) => (b.value as num).compareTo(a.value as num));
    final topEntries = sortedEntries.take(10).toList();

    final total = topEntries.fold<num>(0, (sum, e) => sum + (e.value as num));

    final sections = <PieChartSectionData>[];
    final colors = [
      Colors.blue, Colors.red, Colors.green, Colors.orange, Colors.purple,
      Colors.teal, Colors.pink, Colors.indigo, Colors.amber, Colors.cyan,
    ];

    for (var i = 0; i < topEntries.length; i++) {
      final entry = topEntries[i];
      final percentage = total > 0 ? ((entry.value as num) / total * 100) : 0;
      sections.add(
        PieChartSectionData(
          color: colors[i % colors.length],
          value: (entry.value as num).toDouble(),
          title: '${percentage.toStringAsFixed(0)}%',
          radius: 60,
          titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.statsValueDistribution,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sections: sections,
                    centerSpaceRadius: 40,
                    sectionsSpace: 2,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: topEntries.asMap().entries.map((entry) {
                  return Chip(
                    avatar: CircleAvatar(
                      backgroundColor: colors[entry.key % colors.length],
                      radius: 8,
                    ),
                    label: Text('${entry.value.key}: ${entry.value.value}', style: const TextStyle(fontSize: 12)),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Line chart by month.
class MonthlyDistributionChart extends StatelessWidget {
  final Map<String, dynamic> stats;

  const MonthlyDistributionChart({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final monthlyDistribution = Map<String, dynamic>.from(stats['monthlyDistribution'] ?? {});

    if (monthlyDistribution.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedEntries = monthlyDistribution.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final spots = <FlSpot>[];
    for (var i = 0; i < sortedEntries.length; i++) {
      spots.add(FlSpot(i.toDouble(), (sortedEntries[i].value as num).toDouble()));
    }

    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.statsMonthlyDistribution,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: true),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index >= 0 && index < sortedEntries.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  sortedEntries[index].key.substring(5),
                                  style: const TextStyle(fontSize: 10),
                                ),
                              );
                            }
                            return const Text('');
                          },
                          reservedSize: 30,
                        ),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: true),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: Theme.of(context).colorScheme.primary,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Bar chart that compares two periods.
class ComparisonChart extends StatelessWidget {
  final Map<String, dynamic> data;

  const ComparisonChart({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final period1 = data['period1'] as Map<String, dynamic>?;
    final period2 = data['period2'] as Map<String, dynamic>?;

    if (period1 == null || period2 == null) return const SizedBox.shrink();

    final period1Stats = period1['statistics'] as Map<String, dynamic>?;
    final period2Stats = period2['statistics'] as Map<String, dynamic>?;

    final weekdays = WeekdayLocalizations(AppLocalizations.of(context)!);

    final weekdayKeys = weekdays.keys;
    final weekdayShortLabels = weekdays.short;

    final period1Weekday = Map<String, dynamic>.from(period1Stats?['averagePerWeekday'] ?? {})
        .map((k, v) => MapEntry(k.toString().toLowerCase(), v));
    final period2Weekday = Map<String, dynamic>.from(period2Stats?['averagePerWeekday'] ?? {})
        .map((k, v) => MapEntry(k.toString().toLowerCase(), v));

    final barGroups = <BarChartGroupData>[];
    for (var i = 0; i < weekdayKeys.length; i++) {
      final value1 = (period1Weekday[weekdayKeys[i]] as num?)?.toDouble() ?? 0;
      final value2 = (period2Weekday[weekdayKeys[i]] as num?)?.toDouble() ?? 0;
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: value1,
              color: Colors.blue.shade400,
              width: 12,
              borderRadius: BorderRadius.circular(4),
            ),
            BarChartRodData(
              toY: value2,
              color: Colors.orange.shade400,
              width: 12,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }

    double maxY = 0;
    for (var group in barGroups) {
      for (var rod in group.barRods) {
        if (rod.toY > maxY) maxY = rod.toY;
      }
    }

    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.statsChartWeekday,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(width: 16, height: 16, color: Colors.blue.shade400),
                  const SizedBox(width: 4),
                  Text(AppLocalizations.of(context)!.statsPeriod1),
                  const SizedBox(width: 16),
                  Container(width: 16, height: 16, color: Colors.orange.shade400),
                  const SizedBox(width: 4),
                  Text(AppLocalizations.of(context)!.statsPeriod2),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: maxY > 0 ? maxY * 1.2 : 1,
                    barTouchData: BarTouchData(enabled: true),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index >= 0 && index < weekdayShortLabels.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(weekdayShortLabels[index], style: const TextStyle(fontSize: 12)),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: const FlGridData(show: true, drawVerticalLine: false),
                    borderData: FlBorderData(show: false),
                    barGroups: barGroups,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

