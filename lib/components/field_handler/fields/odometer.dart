import 'dart:convert';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:app/components/http_request.dart';
import '../../toggle_button.dart';

class OdometerFieldTemplate extends TemplateField {
  List<String> options;

  OdometerFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
  }) : super(type: 'Odometer');

  @override
  Map<String, dynamic> toJson() {
    final cleanedOptions = options
        .map((o) => o.trim())
        .where((o) => o.isNotEmpty)
        .toList();

    return {
      'ID': id,
      'Name': name,
      'Type': type,
      'Mandatory': true,
      'AbleToDeactivateMandatory': false,
      'Options': cleanedOptions,
    };
  }

  @override
  Widget buildFieldEditor(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setState) {
        final l10n = AppLocalizations.of(context)!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.protocolTemplateFieldsBasic,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: l10n.protocolTemplateFieldWidgetName,
                border: const OutlineInputBorder(),
              ),
              controller: nameController,
              onChanged: (value) {
                setState(() {
                  nameController.text = value.trimLeft();
                  nameController.selection = TextSelection.collapsed(
                    offset: nameController.text.length,
                  );
                });
              },
            ),
            const SizedBox(height: 4),
            ToggleButton(
              label: l10n.mandatory,
              isActive: true,
              onPressed: () {},
            ),
            const SizedBox(height: 4),
            Text(
              l10n.protocolTemplateFieldsAdvanced,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            buildExtraFields(context),
          ],
        );
      },
    );
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    final controllers =
        options.map((o) => TextEditingController(text: o)).toList();

    return StatefulBuilder(
      builder: (context, setState) {
        void updateOptions() {
          options = controllers.map((c) => c.text).toList();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldOdometerInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(context)!.protocolTemplateFieldsOptions),
            const SizedBox(height: 4),
            ...controllers.asMap().entries.map((entry) {
              final index = entry.key;
              final controller = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          labelText:
                              '${AppLocalizations.of(context)!.protocolTemplateFieldsOption} ${index + 1}',
                          border: const OutlineInputBorder(),
                        ),
                        controller: controller,
                        onChanged: (_) => setState(updateOptions),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() {
                          controllers.removeAt(index);
                          updateOptions();
                        });
                      },
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 4),
            ElevatedButton(
              onPressed: () => setState(() {
                controllers.add(TextEditingController());
                updateOptions();
              }),
              child: Text(
                  AppLocalizations.of(context)!.protocolTemplateFieldsAddOptions),
            ),
          ],
        );
      },
    );
  }
}

class OdometerValue {
  String vehicle;
  String start;
  String end;

  OdometerValue({this.vehicle = '', this.start = '', this.end = ''});

  factory OdometerValue.fromValueList(List<String> list) {
    String vehicle = '';
    String start = '';
    String end = '';
    for (final raw in list) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final type = map['Type'] as String? ?? '';
        final val = (map['Value'] as String? ?? '').trim();
        if (type == 'Vehicle') vehicle = val;
        if (type == 'Start') start = val;
        if (type == 'End') end = val;
      } catch (_) {}
    }
    return OdometerValue(vehicle: vehicle, start: start, end: end);
  }

  List<String> toValueList() => [
        jsonEncode({'Type': 'Vehicle', 'Value': vehicle}),
        jsonEncode({'Type': 'Start', 'Value': start}),
        jsonEncode({'Type': 'End', 'Value': end}),
      ];
}

class OdometerFieldFillable extends FillableFieldWidget {
  final List<String> options;
  final String templateId;
  OdometerValue odometerValue;

  OdometerFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
    required this.options,
    required this.templateId,
    required this.odometerValue,
  });

  @override
  Map<String, dynamic> toJson() {
    final values = odometerValue.toValueList();
    return {
      'ID': id,
      'Value': values,
      'DeactivateMandatory': deactivateMandatory,
    };
  }

  @override
  Widget buildFieldWidget(BuildContext context,
      [Function(String)? onValueChange]) {
    return OdometerFieldFillableWidget(parent: this, onValueChange: onValueChange!);
  }
}

class OdometerFieldFillableWidget extends StatefulWidget {
  static const String safeDelimiter = "\u241EDELIM\u241E";
  final OdometerFieldFillable parent;
  final Function(String) onValueChange;

  const OdometerFieldFillableWidget({super.key, required this.parent, required this.onValueChange});

  @override
  State<OdometerFieldFillableWidget> createState() => _OdometerFieldFillableWidgetState();
}

class _OdometerFieldFillableWidgetState extends State<OdometerFieldFillableWidget> {
  late final TextEditingController _startController;
  late final TextEditingController _endController;
  bool _loadingLastReading = false;
  bool _initialFetchDone = false;

  @override
  void initState() {
    super.initState();
    _startController = TextEditingController(text: widget.parent.odometerValue.start);
    _endController = TextEditingController(text: widget.parent.odometerValue.end);
    _initializeValueFromOptions();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(widget.parent.odometerValue.toValueList().join(OdometerFieldFillableWidget.safeDelimiter));
      if (!_initialFetchDone && widget.parent.odometerValue.vehicle.isNotEmpty) {
        _initialFetchDone = true;
        _fetchLastReading(widget.parent.odometerValue.vehicle);
      }
    });
  }

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  void _initializeValueFromOptions() {
    if (widget.parent.odometerValue.vehicle.isEmpty && widget.parent.options.length == 1) {
      widget.parent.odometerValue.vehicle = widget.parent.options.first;
    }
    _startController.text = widget.parent.odometerValue.start;
    _endController.text = widget.parent.odometerValue.end;
  }

  Future<void> _fetchLastReading(String vehicle) async {
    final isFilled = widget.parent.odometerValue.start.isNotEmpty;
    final isOnline = Provider.of<OnlineStatusNotifier>(context, listen: false).isOnline;
    if (!isOnline || isFilled) return;

    setState(() { _loadingLastReading = true; });
    try {
      final response = await HttpRequest().sendRequest(
        method: HttpMethod.GET,
        endpoint: '/odometer/last?templateId=${Uri.encodeComponent(widget.parent.templateId)}&vehicle=${Uri.encodeComponent(vehicle)}',
        context: context,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final lastEnd = data['value']?.toString() ?? '';
        setState(() {
          widget.parent.odometerValue.start = lastEnd;
          _startController.text = lastEnd;
        });
        widget.onValueChange(widget.parent.odometerValue.toValueList().join(OdometerFieldFillableWidget.safeDelimiter));
      }
    } catch (_) {}
    finally {
      setState(() { _loadingLastReading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final options = widget.parent.options;

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          decoration: InputDecoration(
            labelText: l10n.odometerVehicleLabel,
            border: const OutlineInputBorder(),
          ),
          initialValue: widget.parent.odometerValue.vehicle.isEmpty ? null : widget.parent.odometerValue.vehicle,
          hint: Text(l10n.odometerVehiclePlaceholder),
          items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
          onChanged: (selected) {
            if (selected == null) return;
            setState(() {
              widget.parent.odometerValue.vehicle = selected;
            });
            widget.onValueChange(widget.parent.odometerValue.toValueList().join(OdometerFieldFillableWidget.safeDelimiter));
            _fetchLastReading(selected);
          },
        ),
        const SizedBox(height: 12),

        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: TextField(
                controller: _startController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: l10n.odometerStartLabel,
                  border: const OutlineInputBorder(),
                  suffixText: 'km',
                ),
                enabled: !_loadingLastReading,
                onChanged: (v) {
                  setState(() {
                    widget.parent.odometerValue.start = v.trim();
                  });
                  widget.onValueChange(widget.parent.odometerValue.toValueList().join(OdometerFieldFillableWidget.safeDelimiter));
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _endController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: l10n.odometerEndLabel,
            border: const OutlineInputBorder(),
            suffixText: 'km',
          ),
          onChanged: (v) {
            setState(() {
              widget.parent.odometerValue.end = v.trim();
            });
            widget.onValueChange(widget.parent.odometerValue.toValueList().join(OdometerFieldFillableWidget.safeDelimiter));
          },
        ),
        Builder(builder: (context) {
          final startVal = int.tryParse(widget.parent.odometerValue.start);
          final endVal = int.tryParse(widget.parent.odometerValue.end);
          if (startVal == null || endVal == null) return const SizedBox.shrink();
          if (endVal < startVal) {
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.odometerEndBeforeStart,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.red,
                    ),
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${l10n.odometerDistance}: ${endVal - startVal} km',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
            ),
          );
        }),
      ],
    );

    return widget.parent.buildBaseFieldWidget(context, fieldContent, onValueChange: (s) => widget.onValueChange(s));
  }
}

class OdometerFieldReadable extends ReadableFieldWidget {
  final List<String> options;
  final OdometerValue odometerValue;

  OdometerFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required this.options,
    required this.odometerValue,
  });

  @override
  Widget buildFieldWidget(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ov = odometerValue;

    final startVal = int.tryParse(ov.start);
    final endVal = int.tryParse(ov.end);
    final distance = (startVal != null && endVal != null && endVal >= startVal)
        ? '${endVal - startVal} km'
        : '-';

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _OdometerReadableRow(
            label: l10n.odometerVehicleLabel,
            value: ov.vehicle.isEmpty ? '-' : ov.vehicle),
        const SizedBox(height: 4),
        _OdometerReadableRow(
            label: l10n.odometerStartLabel,
            value: ov.start.isEmpty ? '-' : '${ov.start} km'),
        const SizedBox(height: 4),
        _OdometerReadableRow(
            label: l10n.odometerEndLabel,
            value: ov.end.isEmpty ? '-' : '${ov.end} km'),
        const SizedBox(height: 4),
        _OdometerReadableRow(label: l10n.odometerDistance, value: distance),
      ],
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}

class _OdometerReadableRow extends StatelessWidget {
  final String label;
  final String value;
  const _OdometerReadableRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        Text(value, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

