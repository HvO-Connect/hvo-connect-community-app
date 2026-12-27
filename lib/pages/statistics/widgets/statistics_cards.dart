import 'package:app/components/saver/protocol_template_fill_related/backend_protocol_saver.dart';
import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/time/local_date_time.dart';

// Row with icon and text.
class StatRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const StatRow({
    super.key,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
      ],
    );
  }
}

// Card for basic statistics.
class StatisticsCard extends StatelessWidget {
  final Map<String, dynamic> stats;

  const StatisticsCard({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final weekdayKeys = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
    final weekdayLabelMap = {
      'monday': AppLocalizations.of(context)!.monday,
      'tuesday': AppLocalizations.of(context)!.tuesday,
      'wednesday': AppLocalizations.of(context)!.wednesday,
      'thursday': AppLocalizations.of(context)!.thursday,
      'friday': AppLocalizations.of(context)!.friday,
      'saturday': AppLocalizations.of(context)!.saturday,
      'sunday': AppLocalizations.of(context)!.sunday,
    };

    final weekdayAvgs = Map<String, dynamic>.from(stats['averagePerWeekday'] ?? {})
        .map((k, v) => MapEntry(k.toString().toLowerCase(), v));
    final sortedWeekdays = weekdayKeys
        .where((k) => weekdayAvgs.containsKey(k))
        .map((k) => MapEntry(k, weekdayAvgs[k]))
        .toList()
      ..sort((a, b) => (b.value as num).compareTo(a.value as num));

    final topWeekdays = sortedWeekdays.take(2).toList();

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
                AppLocalizations.of(context)!.statsBasic,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 16),
              StatRow(
                icon: Icons.summarize,
                text: "${AppLocalizations.of(context)!.statsBasicSum}: ${stats['count']}",
              ),
              const SizedBox(height: 8),
              StatRow(
                icon: Icons.date_range,
                text: "${AppLocalizations.of(context)!.statsBasicAvg}: ${stats['averagePerDay']}",
              ),
              const SizedBox(height: 8),
              Text(
                "${AppLocalizations.of(context)!.statsBasicBestWeekday}:",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              ...topWeekdays.map((entry) => Padding(
                padding: const EdgeInsets.only(left: 8, top: 4),
                child: Text(
                  "${weekdayLabelMap[entry.key]}: ${entry.value}",
                  style: const TextStyle(fontSize: 16),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

// Card for field statistics.
class FieldStatisticsCard extends StatelessWidget {
  final Map<String, dynamic> stats;

  const FieldStatisticsCard({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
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
                AppLocalizations.of(context)!.statsFieldAnalysis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 16),
              StatRow(
                icon: Icons.description,
                text: "${AppLocalizations.of(context)!.statsProtocolsWithField}: ${stats['protocolsWithField'] ?? 0}",
              ),
              const SizedBox(height: 8),
              StatRow(
                icon: Icons.category,
                text: "${AppLocalizations.of(context)!.statsUniqueValues}: ${stats['uniqueValues'] ?? 0}",
              ),
              const SizedBox(height: 8),
              StatRow(
                icon: Icons.summarize,
                text: "${AppLocalizations.of(context)!.statsTotal}: ${stats['totalProtocols'] ?? 0}",
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Card for the comparison of two periods.
class ComparisonCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const ComparisonCard({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final period1 = data['period1'] as Map<String, dynamic>?;
    final period2 = data['period2'] as Map<String, dynamic>?;
    final comparison = data['comparison'] as Map<String, dynamic>?;

    if (period1 == null || period2 == null || comparison == null) {
      return const SizedBox.shrink();
    }

    final period1Stats = period1['statistics'] as Map<String, dynamic>?;
    final period2Stats = period2['statistics'] as Map<String, dynamic>?;

    final countDiff = comparison['countDifference'] as num? ?? 0;
    final percentChange = comparison['countPercentageChange']?.toString() ?? 'N/A';

    final isPositive = countDiff > 0;
    final isNegative = countDiff < 0;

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
                AppLocalizations.of(context)!.statsComparison,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(AppLocalizations.of(context)!.statsPeriod1,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('${period1Stats?['count'] ?? 0}',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        Text(AppLocalizations.of(context)!.statsProtocolCount),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Icon(
                        isPositive ? Icons.trending_up : (isNegative ? Icons.trending_down : Icons.trending_flat),
                        color: isPositive ? Colors.green : (isNegative ? Colors.red : Colors.grey),
                        size: 40,
                      ),
                      Text(
                        '${isPositive ? '+' : ''}$countDiff',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isPositive ? Colors.green : (isNegative ? Colors.red : Colors.grey),
                        ),
                      ),
                      Text(
                        '$percentChange%',
                        style: TextStyle(
                          fontSize: 14,
                          color: isPositive ? Colors.green : (isNegative ? Colors.red : Colors.grey),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(AppLocalizations.of(context)!.statsPeriod2,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('${period2Stats?['count'] ?? 0}',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        Text(AppLocalizations.of(context)!.statsProtocolCount),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(AppLocalizations.of(context)!.statsAverage, style: const TextStyle(fontSize: 12)),
                      Text('${period1Stats?['averagePerDay'] ?? 0}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Icon(Icons.arrow_forward, color: Colors.grey),
                  Column(
                    children: [
                      Text(AppLocalizations.of(context)!.statsAverage, style: const TextStyle(fontSize: 12)),
                      Text('${period2Stats?['averagePerDay'] ?? 0}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Card for a protocol in the results.
class ProtocolResultCard extends StatelessWidget {
  final dynamic protocol;
  final String templateId;

  const ProtocolResultCard({
    super.key,
    required this.protocol,
    required this.templateId,
  });

  void _navigateToProtocol(BuildContext context) async {
    if (protocol == null) return;
    final BackendProtocolSaver protocolSaver = BackendProtocolSaver();

    final protocolToPass = protocolSaver.getProtocolOnBackend(protocol['protocolId'], context);

  }

  @override
  Widget build(BuildContext context) {
    final date = protocol['date'] ?? '';
    final state = protocol['state'] ?? '';
    final matchingValues = (protocol['matchingValues'] as List<dynamic>?)?.join(', ') ?? '';

    final formattedDate = LocalDateTimeCodec.displayDate(date.toString());

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => {  },
        leading: Icon(
          Icons.description,
          color: state == 'Approved' ? Color(0xA62E6831) : (state == 'NotApproved' ? Color(0xA67C2F2F) : Color(0xA67A6426)),
        ),
        title: Text(formattedDate, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${AppLocalizations.of(context)!.statsFieldValues}: $matchingValues',
              style: TextStyle(fontSize: 13, color: Colors.blueGrey, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        trailing: StateChip(state: state),
      ),
    );
  }
}

// Chip for the state of a protocol.
class StateChip extends StatelessWidget {
  final String state;

  const StateChip({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (state) {
      case 'Approved':
        color = Color(0xA62E6831);
        label = AppLocalizations.of(context)!.approved;
        break;
      case 'NotApproved':
        color = Color(0xA67C2F2F);
        label = AppLocalizations.of(context)!.notApproved;
        break;
      default:
        color = Color(0xA67A6426);
        label = AppLocalizations.of(context)!.sentToEvaluate;
    }

    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 10, color: Colors.white)),
      backgroundColor: color,
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

