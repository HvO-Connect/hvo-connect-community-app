import 'dart:convert';
import 'package:app/components/app_logger.dart';
import 'package:app/components/app_time_picker.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/regex_loader.dart';
import 'package:app/components/regex_selector.dart';
import 'package:app/components/upper_case_text_formatter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';

import '../widgets/readable_field_widget.dart';

// Same colors as in the PDF.
const List<Color> _kLineColors = [
  Color(0xFFFF0000),
  Color(0xFF1E64DC),
  Color(0xFF00A050),
  Color(0xFFE68200),
  Color(0xFF8C00C8),
  Color(0xFF00A0B4),
];

// Reads the first number of a value, e.g. 120 from "120/80".
double? _parseFirstNumber(String value) {
  if (value.isEmpty) return null;
  final match = RegExp(r'\d+(?:[.,]\d+)?').firstMatch(value);
  if (match == null) return null;
  return double.tryParse(match.group(0)!.replaceAll(',', '.'));
}


const _kBloodPressureTypes = {'NIBP', 'IBP'};

// Not needed when a combined blood pressure type is configured.
const _kStandaloneBloodPressureTypes = {'Sys', 'Dia'};

// Display order of the measurement types. Other types come last.
const List<String> _kMeasurementTypeOrder = [
  'Puls',
  'Heartrate',
  'NIBP',
  'IBP',
  'Sys',
  'Dia',
  'SPO2',
  'AF',
  'Temperature',
  'BZ',
  'etCO2',
  'SPCO',
];

int _measurementTypeSortIndex(String type) {
  final idx = _kMeasurementTypeOrder.indexOf(type);
  return idx == -1 ? _kMeasurementTypeOrder.length : idx;
}


class MeasurementTimeSeriesChart extends StatelessWidget {
  final List<Map<String, String>> entries;
  final Map<String, String> typeNameMap;

  const MeasurementTimeSeriesChart({
    super.key,
    required this.entries,
    required this.typeNameMap,
  });

  // Blood pressure is split into two series.
  @override
  Widget build(BuildContext context) {
    final valid = entries.where((e) {
      if (LocalDateTimeCodec.decodeDateTime(e['Timestamp']) == null) return false;
      return _parseFirstNumber(e['Value'] ?? '') != null;
    }).toList();

    if (valid.isEmpty) return const SizedBox.shrink();

    final expandedEntries = <Map<String, String>>[];
    final expandedTypeNames = <String, String>{...typeNameMap};

    for (final e in valid) {
      final type = e['Type'] ?? '';
      if (_kBloodPressureTypes.contains(type)) {
        final slashIdx = (e['Value'] ?? '').indexOf('/');
        if (slashIdx > 0) {
          final sysVal = e['Value']!.substring(0, slashIdx).trim();
          final diaVal = e['Value']!.substring(slashIdx + 1).trim();
          final baseName = typeNameMap[type] ?? type;
          expandedEntries.add({...e, 'Type': '${type}_sys', 'Value': sysVal});
          expandedEntries.add({...e, 'Type': '${type}_dia', 'Value': diaVal});
          expandedTypeNames['${type}_sys'] = '$baseName sys';
          expandedTypeNames['${type}_dia'] = '$baseName dia';
        } else {
          expandedEntries.add(e);
        }
      } else {
        expandedEntries.add(e);
      }
    }

    final timestamps =
        valid.map((e) => LocalDateTimeCodec.decodeDateTime(e['Timestamp'])!).toList();
    final minTime =
        timestamps.reduce((a, b) => a.isBefore(b) ? a : b);
    final maxTime =
        timestamps.reduce((a, b) => a.isAfter(b) ? a : b);
    final xRange =
        maxTime.difference(minTime).inSeconds.toDouble().clamp(1.0, double.infinity);

    final allY = expandedEntries
        .map((e) => _parseFirstNumber(e['Value'] ?? ''))
        .whereType<double>()
        .toList();
    double yMin = allY.reduce((a, b) => a < b ? a : b) * 0.9;
    double yMax = allY.reduce((a, b) => a > b ? a : b) * 1.1;
    if ((yMax - yMin) < 1.0) {
      yMin -= 5;
      yMax += 5;
    }
    if (yMin == yMax) {
      yMin -= 5;
      yMax += 5;
    }

    final types = expandedEntries.map((e) => e['Type'] ?? '').toSet().toList();

    final lineBarsData = <LineChartBarData>[];
    for (int ti = 0; ti < types.length; ti++) {
      final typeEntries = expandedEntries
          .where((e) => e['Type'] == types[ti])
          .toList()
        ..sort((a, b) => LocalDateTimeCodec.decodeDateTime(a['Timestamp'])!
            .compareTo(LocalDateTimeCodec.decodeDateTime(b['Timestamp'])!));

      final spots = typeEntries
          .map((e) {
            final x = LocalDateTimeCodec.decodeDateTime(e['Timestamp'])!
                .difference(minTime)
                .inSeconds
                .toDouble();
            final y = _parseFirstNumber(e['Value']!);
            return y != null ? FlSpot(x, y) : null;
          })
          .whereType<FlSpot>()
          .toList();

      if (spots.isEmpty) continue;

      final color = _kLineColors[ti % _kLineColors.length];
      lineBarsData.add(LineChartBarData(
        spots: spots,
        isCurved: false,
        color: color,
        barWidth: 1.5,
        dotData: FlDotData(
          show: true,
          getDotPainter: (_, _, _, _) => FlDotCirclePainter(
            radius: 2.5,
            color: color,
            strokeWidth: 0,
          ),
        ),
        belowBarData: BarAreaData(show: false),
      ));
    }

    if (lineBarsData.isEmpty) return const SizedBox.shrink();

    final xInterval = xRange / 4;
    final yInterval = (yMax - yMin) / 4;

    final chart = SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: xRange,
          minY: yMin,
          maxY: yMax,
          clipData: const FlClipData.all(),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: yInterval,
            verticalInterval: xInterval,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: Color(0xFFc8c8c8),
              strokeWidth: 0.5,
            ),
            getDrawingVerticalLine: (_) => const FlLine(
              color: Color(0xFFc8c8c8),
              strokeWidth: 0.5,
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: const Border(
              bottom: BorderSide(color: Colors.black, width: 1),
              left: BorderSide(color: Colors.black, width: 1),
              right: BorderSide.none,
              top: BorderSide.none,
            ),
          ),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: xInterval,
                getTitlesWidget: (value, _) {
                  final ts =
                      minTime.add(Duration(seconds: value.toInt()));
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      LocalDateTimeCodec.formatTime(ts),
                      style: const TextStyle(fontSize: 9),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                interval: yInterval,
                getTitlesWidget: (value, _) => Text(
                  value.toStringAsFixed(0),
                  style: const TextStyle(fontSize: 9),
                ),
              ),
            ),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
          ),
          lineBarsData: lineBarsData,
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final ti = lineBarsData.indexOf(spot.bar);
                  final typeName = ti >= 0 && ti < types.length
                      ? (expandedTypeNames[types[ti]] ?? types[ti])
                      : '';
                  return LineTooltipItem(
                    '$typeName\n${spot.y.toStringAsFixed(1)}',
                    TextStyle(
                      color: _kLineColors[ti % _kLineColors.length],
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );

    final legend = Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        children: types.asMap().entries.map((entry) {
          final ti = entry.key;
          final type = entry.value;
          final color = _kLineColors[ti % _kLineColors.length];
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 16,
                height: 2,
                margin: const EdgeInsets.only(right: 4),
                color: color,
              ),
              Text(
                expandedTypeNames[type] ?? type,
                style: const TextStyle(fontSize: 11),
              ),
            ],
          );
        }).toList(),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [chart, legend],
    );
  }
}


class MeasurementTimeSeriesFieldTemplate extends TemplateField {
  List<String> options;

  MeasurementTimeSeriesFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
  }) : super(type: 'MeasurementTimeSeries');

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Name': name,
      'Type': type,
      'Mandatory': mandatory,
      'AbleToDeactivateMandatory': ableToDeactivateMandatory,
      'Options': options,
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    final Map<String, String> localizedFields = {
      "Heartrate": AppLocalizations.of(context)!.measurementFieldHeartRate,
      "Puls": AppLocalizations.of(context)!.measurementFieldPulse,
      "SPO2": AppLocalizations.of(context)!.measurementFieldSpo2,
      "Temperature": AppLocalizations.of(context)!.measurementFieldTemperature,
      "NIBP": AppLocalizations.of(context)!.measurementFieldNIBP,
      "IBP": AppLocalizations.of(context)!.measurementFieldIBP,
      "Sys": AppLocalizations.of(context)!.measurementFieldSys,
      "Dia": AppLocalizations.of(context)!.measurementFieldDia,
      "SPCO": AppLocalizations.of(context)!.measurementFieldSPCO,
      "etCO2": AppLocalizations.of(context)!.measurementFieldETCO2,
      "BZ": AppLocalizations.of(context)!.measurementFieldBZ,
      "AF": AppLocalizations.of(context)!.measurementFieldAF,
    };

    final availableFields = localizedFields.keys.toList();

    return StatefulBuilder(
      builder: (context, setState) {
        List<Map<String, String>> tempFields = options.map((option) {
          return Map<String, String>.from(json.decode(option));
        }).toList();

        void updateSelectedFields() {
          options = tempFields.map((field) => json.encode(field)).toList();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!
                  .protocolTemplateFieldMeasurementTimeSeriesInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldExtraInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.red,
                    fontStyle: FontStyle.italic,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ...tempFields.asMap().entries.map((entry) {
              final index = entry.key;
              final value = entry.value;
              final controller =
                  TextEditingController(text: value['Name'] ?? '');

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue:
                                value['Type']?.isEmpty ?? true
                                    ? null
                                    : value['Type'],
                            decoration: InputDecoration(
                              labelText:
                                  '${AppLocalizations.of(context)!.protocolTemplateFieldsOption} ${index + 1}',
                              border: const OutlineInputBorder(),
                            ),
                            items: availableFields
                                .where((field) =>
                                    !tempFields
                                        .map((e) => e['Type'])
                                        .contains(field) ||
                                    field == value['Type'])
                                .map((field) => DropdownMenuItem(
                                      value: field,
                                      child: Text(localizedFields[field]!),
                                    ))
                                .toList(),
                            onChanged: (newValue) {
                              if (newValue != null) {
                                setState(() {
                                  tempFields[index]['Type'] = newValue;
                                  tempFields[index]['Name'] =
                                      localizedFields[newValue] ?? '';
                                  controller.text =
                                      localizedFields[newValue] ?? '';
                                  updateSelectedFields();
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            setState(() {
                              tempFields.removeAt(index);
                              updateSelectedFields();
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (value['Type']?.isNotEmpty ?? false)
                      TextFormField(
                        controller: controller,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!
                              .protocolTemplateIndividualNameField,
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (newName) {
                          tempFields[index]['Name'] = newName;
                          updateSelectedFields();
                        },
                      ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                if (tempFields.length < availableFields.length) {
                  setState(() {
                    tempFields.add({'Name': '', 'Type': ''});
                    updateSelectedFields();
                  });
                }
              },
              child:
                  Text(AppLocalizations.of(context)!.protocolTemplateFieldsAddOptions),
            ),
          ],
        );
      },
    );
  }
}


class MeasurementTimeSeriesFieldFillable extends FillableFieldWidget {
  List<String> options;
  List<String> value;

  MeasurementTimeSeriesFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
    required this.options,
    required this.value,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Value': value,
      'DeactivateMandatory': deactivateMandatory,
    };
  }

  @override
  Widget buildFieldWidget(BuildContext context,
      [Function(String)? onValueChange]) {
    return MeasurementTimeSeriesFieldFillableWidget(
      parent: this,
      onValueChange: onValueChange!,
    );
  }
}


class MeasurementTimeSeriesFieldFillableWidget extends StatefulWidget {
  final MeasurementTimeSeriesFieldFillable parent;
  final Function(String) onValueChange;

  const MeasurementTimeSeriesFieldFillableWidget({
    super.key,
    required this.parent,
    required this.onValueChange,
  });

  @override
  State<MeasurementTimeSeriesFieldFillableWidget> createState() =>
      _MeasurementTimeSeriesFieldFillableWidgetState();
}

class _MeasurementTimeSeriesFieldFillableWidgetState
    extends State<MeasurementTimeSeriesFieldFillableWidget> {
  late List<Map<String, String>> _parsedOptions;
  late List<Map<String, String>> _entries;
  bool _isLoading = true;
  Map<String, String> _regexMap = {};


  @override
  void initState() {
    super.initState();
    _parsedOptions = widget.parent.options.map<Map<String, String>>((opt) {
      try {
        final decoded = json.decode(opt) as Map<String, dynamic>;
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      } catch (_) {
        return <String, String>{};
      }
    }).toList();

    _entries = widget.parent.value.map<Map<String, String>>((entry) {
      try {
        final decoded = json.decode(entry) as Map<String, dynamic>;
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      } catch (_) {
        return <String, String>{};
      }
    }).where((e) => e.isNotEmpty).toList();

    _loadRegexes();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notifyParent();
    });
  }

  Future<void> _loadRegexes() async {
    final loader = RegexLoader();
    _regexMap = await loader.getAllRegexes();
    AppLogger.d('MeasurementTimeSeries: loaded ${_regexMap.length} regexes');
    if (mounted) setState(() => _isLoading = false);
  }

  // Only entries with a value are passed on.
  void _notifyParent() {
    final filtered = _entries.where((e) => (e['Value'] ?? '').isNotEmpty).toList();
    widget.parent.value = filtered.map((e) => json.encode(e)).toList();
    widget.onValueChange(widget.parent.value.join('\u241EDELIM\u241E'));
  }

  Map<String, String> get _typeNameMap => {
        for (final opt in _parsedOptions)
          if ((opt['Type'] ?? '').isNotEmpty) opt['Type']!: opt['Name'] ?? opt['Type']!,
      };

  String _getTypeName(String type) {
    final option = _parsedOptions.firstWhere(
      (opt) => opt['Type'] == type,
      orElse: () => <String, String>{},
    );
    return option['Name'] ?? type;
  }

  Future<void> _showAddEntryDialog() async {
    final result = await showDialog<List<Map<String, String>>>(
      context: context,
      builder: (context) => _MeasurementEntryDialog(
        parsedOptions: _parsedOptions,
        regexMap: _regexMap,
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _entries.addAll(result);
        _notifyParent();
      });
    }
  }

  void _deleteEntry(int index) {
    setState(() {
      _entries.removeAt(index);
      _notifyParent();
    });
  }

  @override
  Widget build(BuildContext context) {
    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 0.0),
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          child: ExpansionTile(
            initiallyExpanded: true,
            tilePadding:
                const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            title: ElevatedButton.icon(
              onPressed: _isLoading ? null : _showAddEntryDialog,
              icon: const Icon(Icons.add),
              label: Text(AppLocalizations.of(context)!
                  .measurementTimeSeriesAddEntry),
            ),
            children: _isLoading
                ? [
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  ]
                : _entries.isEmpty
                    ? [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            AppLocalizations.of(context)!
                                .measurementTimeSeriesNoEntries,
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.blueGrey,
                                      fontStyle: FontStyle.italic,
                                    ),
                          ),
                        ),
                      ]
                    : _entries.asMap().entries.map((entry) {
                        final index = entry.key;
                        final e = entry.value;
                        final ts = e['Timestamp'] ?? '';
                        final type = e['Type'] ?? '';
                        final val = e['Value'] ?? '';
                        final ti = _parsedOptions
                            .indexWhere((opt) => opt['Type'] == type);
                        final typeColor = ti >= 0
                            ? _kLineColors[ti % _kLineColors.length]
                            : Colors.blueGrey;

                        final formattedTs = LocalDateTimeCodec.displayDateTime(ts);

                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 2.0, horizontal: 8.0),
                          child: Row(
                            children: [
                              Container(
                                width: 3,
                                height: 32,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  color: typeColor,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  formattedTs,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  _getTypeName(type),
                                  style:
                                      Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  val,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.deepOrangeAccent, size: 20),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => _deleteEntry(index),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
          ),
        ),

        if (!_isLoading && _entries.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: MeasurementTimeSeriesChart(
              entries: _entries,
              typeNameMap: _typeNameMap,
            ),
          ),
      ],
    );

    return widget.parent.buildBaseFieldWidget(context, fieldContent);
  }
}

class _MeasurementEntryDialog extends StatefulWidget {
  final List<Map<String, String>> parsedOptions;
  final Map<String, String> regexMap;

  const _MeasurementEntryDialog({
    required this.parsedOptions,
    required this.regexMap,
  });

  @override
  State<_MeasurementEntryDialog> createState() =>
      _MeasurementEntryDialogState();
}

class _MeasurementEntryDialogState extends State<_MeasurementEntryDialog> {
  DateTime _timestamp = DateTime.now();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String?> _errors = {};

  List<Map<String, String>> get _activeOptions {
    var active = widget.parsedOptions
        .where((opt) => (opt['Type'] ?? '').isNotEmpty)
        .toList();

    final configuredTypes = active.map((opt) => opt['Type']).toSet();
    final hasCombinedBloodPressure =
        _kBloodPressureTypes.any(configuredTypes.contains);
    if (hasCombinedBloodPressure) {
      active = active
          .where((opt) =>
              !_kStandaloneBloodPressureTypes.contains(opt['Type']))
          .toList();
    }

    active.sort((a, b) => _measurementTypeSortIndex(a['Type']!)
        .compareTo(_measurementTypeSortIndex(b['Type']!)));
    return active;
  }

  @override
  void initState() {
    super.initState();
    for (final opt in _activeOptions) {
      _controllers[opt['Type']!] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validate(String type, String value) {
    if (value.isEmpty) return null;
    final regexString = widget.regexMap[type] ?? '';
    if (regexString.isNotEmpty && !RegExp(regexString).hasMatch(value)) {
      return AppLocalizations.of(context)!.protocolRegexNotMatchedError;
    }
    return null;
  }

  bool get _hasAtLeastOneValue =>
      _controllers.values.any((c) => c.text.isNotEmpty);
  bool get _hasErrors => _errors.values.any((e) => e != null);

  Future<void> _pickTimestamp() async {
    final local = _timestamp;
    final d = await showDatePicker(
      context: context,
      initialDate: local,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    if (!mounted) return;
    final t = await showAppTimePicker(
      context,
      initialTime: TimeOfDay.fromDateTime(local),
    );
    if (t == null) return;
    setState(() {
      _timestamp = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    });
  }

  void _submit() {
    final iso = LocalDateTimeCodec.encodeDateTime(_timestamp);
    final entries = <Map<String, String>>[];
    for (final opt in _activeOptions) {
      final type = opt['Type']!;
      final value = _controllers[type]!.text;
      if (value.isEmpty) continue;
      entries.add({'Timestamp': iso, 'Type': type, 'Value': value});
    }
    Navigator.pop(context, entries);
  }

  Widget _buildInputBox(Map<String, String> opt) {
    final type = opt['Type']!;
    final label = (opt['Name']?.isNotEmpty ?? false) ? opt['Name']! : type;
    return TextFormField(
      controller: _controllers[type],
      keyboardType:
          RegexSelector.keyboardTypeForRegex(widget.regexMap[type] ?? ''),
      textCapitalization: TextCapitalization.characters,
      inputFormatters: const [UpperCaseTextFormatter()],
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        errorText: _errors[type],
        isDense: true,
      ),
      onChanged: (val) {
        setState(() {
          _errors[type] = _validate(type, val);
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final screenWidth = MediaQuery.of(context).size.width;
    final dialogWidth = screenWidth * 0.9 > 700 ? 700.0 : screenWidth * 0.9;

    final dialog = AlertDialog(
      title: Text(AppLocalizations.of(context)!.measurementTimeSeriesAddEntry),
      content: SizedBox(
        width: dialogWidth,
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(bottom: kIsWeb ? bottomInset : 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.measurementTimeSeriesTimestamp,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        LocalDateTimeCodec.formatDateTime(_timestamp),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_calendar),
                      onPressed: _pickTimestamp,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const spacing = 10.0;
                    final maxWidth = constraints.maxWidth;
                    final columns = maxWidth < 420
                        ? 1
                        : maxWidth < 640
                            ? 2
                            : 3;

                    final boxes =
                        _activeOptions.map(_buildInputBox).toList();

                    if (columns == 1) {
                      return Column(
                        children: boxes
                            .map((w) => Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: spacing),
                                  child: w,
                                ))
                            .toList(),
                      );
                    }

                    final itemWidth =
                        (maxWidth - spacing * (columns - 1)) / columns;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: boxes
                          .map((w) => SizedBox(width: itemWidth, child: w))
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context)!.cancel),
        ),
        ElevatedButton(
          onPressed:
              (_hasAtLeastOneValue && !_hasErrors) ? _submit : null,
          child: Text(AppLocalizations.of(context)!.confirm),
        ),
      ],
    );

    return kIsWeb
        ? MediaQuery(
            data: MediaQuery.of(context).copyWith(viewInsets: EdgeInsets.zero),
            child: dialog,
          )
        : dialog;
  }
}


class MeasurementTimeSeriesFieldReadable extends ReadableFieldWidget {
  final List<String> options;
  final List<String> value;

  MeasurementTimeSeriesFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required this.options,
    required this.value,
  });

  @override
  Widget buildFieldWidget(BuildContext context) {

    final Map<String, String> typeNameMap = {};
    for (final opt in options) {
      try {
        final decoded = json.decode(opt) as Map<String, dynamic>;
        final t = decoded['Type']?.toString() ?? '';
        final n = decoded['Name']?.toString() ?? t;
        if (t.isNotEmpty) typeNameMap[t] = n;
      } catch (_) {}
    }

    final List<Map<String, String>> entries =
        value.map<Map<String, String>>((entry) {
      try {
        final decoded = json.decode(entry) as Map<String, dynamic>;
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      } catch (_) {
        return <String, String>{};
      }
    }).where((e) => e.isNotEmpty).toList();

    if (entries.isEmpty) {
      return buildBaseFieldWidget(
        context,
        Text(
          AppLocalizations.of(context)!.measurementTimeSeriesNoEntries,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
        ),
      );
    }

    final types = entries.map((e) => e['Type'] ?? '').toSet().toList();

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MeasurementTimeSeriesChart(
          entries: entries,
          typeNameMap: typeNameMap,
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            const SizedBox(width: 11),
            Expanded(
              flex: 3,
              child: Text(
                AppLocalizations.of(context)!.measurementTimeSeriesTimestamp,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                AppLocalizations.of(context)!.measurementTimeSeriesType,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                AppLocalizations.of(context)!.measurementTimeSeriesValue,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const Divider(height: 8),

        ...entries.map((e) {
          final ts = e['Timestamp'] ?? '';
          final type = e['Type'] ?? '';
          final val = e['Value'] ?? '';
          final ti = types.indexOf(type);
          final typeColor =
              ti >= 0 ? _kLineColors[ti % _kLineColors.length] : Colors.blueGrey;

          final formattedTs = LocalDateTimeCodec.displayDateTime(ts);

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 20,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: typeColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    formattedTs,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    typeNameMap[type] ?? type,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    val,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}
