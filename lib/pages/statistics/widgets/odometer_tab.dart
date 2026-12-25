import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/base_dialog.dart';
import 'template_selector.dart';
import 'statistics_info_card.dart';

// Tab for the odometer statistic.
class OdometerTab extends StatelessWidget {
  final List<Map<String, dynamic>> templates;
  final List<Map<String, dynamic>> groupList;
  final String? selectedTemplateId;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool onlyOwnGroups;
  final String? selectedVehicle;
  final bool isLoadingStats;
  final Map<String, dynamic>? odometerResult;
  final Function(String?) onTemplateSelected;
  final Function(DateTime) onStartDateSelected;
  final Function(DateTime) onEndDateSelected;
  final Function(bool) onOnlyOwnChanged;
  final Function(String?) onVehicleSelected;
  final VoidCallback onExecute;

  const OdometerTab({
    super.key,
    required this.templates,
    required this.groupList,
    required this.selectedTemplateId,
    required this.startDate,
    required this.endDate,
    this.onlyOwnGroups = false,
    this.selectedVehicle,
    this.isLoadingStats = false,
    this.odometerResult,
    required this.onTemplateSelected,
    required this.onStartDateSelected,
    required this.onEndDateSelected,
    required this.onOnlyOwnChanged,
    required this.onVehicleSelected,
    required this.onExecute,
  });

  List<String> _getVehiclesForTemplate() {
    if (selectedTemplateId == null) return [];
    final template = templates.firstWhere(
      (t) => t['id'] == selectedTemplateId,
      orElse: () => {},
    );
    if (template.isEmpty) return [];
    final schema = (template['templateModel']?['Schema'] as List<dynamic>?) ?? [];
    for (final category in schema) {
      final elements = (category['Elements'] as List<dynamic>?) ?? [];
      for (final element in elements) {
        if ((element['Type'] as String?) == 'Odometer') {
          return List<String>.from((element['Options'] as List<dynamic>?) ?? []);
        }
      }
    }
    return [];
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '–';
    return LocalDateTimeCodec.formatDate(date);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final vehicles = _getVehiclesForTemplate();
    final canExecute = selectedTemplateId != null && selectedVehicle != null && startDate != null && endDate != null && !isLoadingStats;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            TemplateAndDateSelector(
              templates: templates,
              groupList: groupList,
              selectedTemplateId: selectedTemplateId,
              startDate: startDate,
              endDate: endDate,
              onlyOwnGroups: onlyOwnGroups,
              onOnlyOwnChanged: onOnlyOwnChanged,
              onTemplateSelected: (id) {
                onTemplateSelected(id);
              },
              onStartDateSelected: onStartDateSelected,
              onEndDateSelected: onEndDateSelected,
            ),
            const SizedBox(height: 12),

            if (selectedTemplateId != null) ...[
              if (vehicles.isEmpty)
                StatisticsInfoCard(text: l10n.odometerNoVehicles)
              else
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
                            l10n.odometerSelectVehicle,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.directions_car),
                            label: Text(selectedVehicle ?? l10n.odometerSelectVehicle),
                            onPressed: () async {
                              await showUnfocusingDialog(
                                context: context,
                                builder: (ctx) => BaseDialog(
                                  title: l10n.odometerSelectVehicle,
                                  enableSearch: false,
                                  content: vehicles.map((v) {
                                    return RadioListTile<String>(
                                      value: v,
                                      // ignore: deprecated_member_use
                                      groupValue: selectedVehicle,
                                      title: Text(v),
                                      // ignore: deprecated_member_use
                                      onChanged: (val) {
                                        onVehicleSelected(val);
                                        Navigator.pop(ctx, val);
                                      },
                                    );
                                  }).toList(),
                                  onClose: () => Navigator.pop(ctx),
                                ),
                              );
                            },
                          ),
                          if (selectedVehicle != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.directions_car, size: 18, color: Colors.blueGrey),
                                const SizedBox(width: 6),
                                Text(
                                  selectedVehicle!,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
            ],

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.speed),
                  label: Text(l10n.statsExecute),
                  onPressed: canExecute ? onExecute : null,
                ),
              ],
            ),

            if (isLoadingStats)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 12),
                          Text(
                            l10n.loadingMessage,
                            style: TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.w500),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            if (odometerResult != null && !isLoadingStats) ...[
              const SizedBox(height: 16),
              OdometerResultCard(
                data: odometerResult!,
                vehicle: selectedVehicle!,
                startDate: startDate!,
                endDate: endDate!,
                formatDate: _formatDate,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class OdometerResultCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String vehicle;
  final DateTime startDate;
  final DateTime endDate;
  final String Function(DateTime?) formatDate;

  const OdometerResultCard({super.key, 
    required this.data,
    required this.vehicle,
    required this.startDate,
    required this.endDate,
    required this.formatDate,
  });

  Widget _statRow(IconData icon, String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blueGrey),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
          Text(
            value,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: valueColor),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final int totalKm = (data['totalKm'] as num?)?.toInt() ?? 0;
    final double months = (data['months'] as num?)?.toDouble() ?? 0.0;
    final int avgPerMonth = (data['averagePerMonth'] as num?)?.toInt() ?? 0;
    final int? currentKm = (data['currentKm'] as num?)?.toInt();

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          0,
          0,
          0,
          16 + MediaQuery.of(context).viewPadding.bottom + 110,
        ),
        child: Column(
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
                      Row(
                        children: [
                          const Icon(Icons.speed, color: Colors.blueGrey),
                          const SizedBox(width: 8),
                          Text(
                            l10n.odometerResultTitle,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      _statRow(
                          Icons.directions_car, l10n.odometerVehicle, vehicle),
                      _statRow(
                        Icons.calendar_today,
                        l10n.odometerPeriod,
                        '${formatDate(startDate)} – ${formatDate(endDate)}',
                      ),
                      const Divider(height: 20),
                      _statRow(Icons.route, l10n.odometerTotalKm, '$totalKm km',
                          valueColor: Colors.green),
                      _statRow(
                          Icons.calendar_month, l10n.odometerMonths, '$months'),
                      _statRow(Icons.trending_up, l10n.odometerAvgPerMonth,
                          '$avgPerMonth km'),
                      if (currentKm != null)
                        _statRow(
                            Icons.pin, l10n.odometerCurrentKm, '$currentKm km'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

