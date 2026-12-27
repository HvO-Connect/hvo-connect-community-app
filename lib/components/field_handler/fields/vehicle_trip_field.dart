import 'dart:convert';
import 'package:app/components/app_time_picker.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/category_handler/vehicle_trip.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/options_list_editor.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/notifier/online_status_notifier.dart';
import 'package:app/components/toggle_button.dart';
import 'package:app/components/user_group_loader.dart';
import 'package:app/components/vehicle_handler.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/vehicle.dart';
import 'package:app/components/inherited_vehicle_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class VehicleTripValue {
  String vehicleId;
  String vehicleLabel;
  String start;
  String end;
  String usageStart;
  String usageEnd;
  String purpose;
  String driverName;
  String driverUserId;
  String coDriverName;
  String coDriverUserId;

  VehicleTripValue({
    this.vehicleId = '',
    this.vehicleLabel = '',
    this.start = '',
    this.end = '',
    this.usageStart = '',
    this.usageEnd = '',
    this.purpose = '',
    this.driverName = '',
    this.driverUserId = '',
    this.coDriverName = '',
    this.coDriverUserId = '',
  });

  factory VehicleTripValue.fromValueList(List<String> list) {
    final result = VehicleTripValue();
    for (final raw in list) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final type = (map['Type'] ?? '').toString();
        final value = (map['Value'] ?? '').toString().trim();
        switch (type) {
          case 'VehicleId':
            result.vehicleId = value;
            break;
          case 'VehicleLabel':
            result.vehicleLabel = value;
            break;
          case 'Start':
            result.start = value;
            break;
          case 'End':
            result.end = value;
            break;
          case 'UsageStart':
            result.usageStart = value;
            break;
          case 'UsageEnd':
            result.usageEnd = value;
            break;
          case 'Purpose':
            result.purpose = value;
            break;
          case 'DriverName':
            result.driverName = value;
            break;
          case 'DriverUserId':
            result.driverUserId = value;
            break;
          case 'CoDriverName':
            result.coDriverName = value;
            break;
          case 'CoDriverUserId':
            result.coDriverUserId = value;
            break;
        }
      } catch (_) {}
    }
    return result;
  }

  static String _encode(String type, String value) => jsonEncode({'Type': type, 'Value': value});

  List<String> toValueList() {
    final list = <String>[
      _encode('VehicleId', vehicleId),
      _encode('VehicleLabel', vehicleLabel),
      _encode('Start', start),
      _encode('End', end),
      _encode('UsageStart', usageStart),
      _encode('UsageEnd', usageEnd),
      _encode('Purpose', purpose),
      _encode('DriverName', driverName),
      _encode('CoDriverName', coDriverName),
    ];
    if (driverUserId.isNotEmpty) list.add(_encode('DriverUserId', driverUserId));
    if (coDriverUserId.isNotEmpty) list.add(_encode('CoDriverUserId', coDriverUserId));
    return list;
  }
}

class VehicleTripFieldTemplate extends TemplateField {
  List<String> options;

  bool presetPurposes;

  VehicleTripFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
  })  : presetPurposes = options.isNotEmpty,
        super(type: 'VehicleTrip');

  List<String> get savedOptions => presetPurposes ? cleanTemplateOptions(options) : const [];

  @override
  Map<String, dynamic> toJson() {
    final saved = savedOptions;
    return {
      'ID': id,
      'Name': name,
      'Type': type,
      'Mandatory': true,
      'AbleToDeactivateMandatory': false,
      'Options': saved.isEmpty ? null : saved,
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.protocolTemplateFieldVehicleTripInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ToggleButton(
              key: const ValueKey('vehicleTripPresetPurposes'),
              label: l10n.vehicleTripPresetPurposes,
              isActive: presetPurposes,
              onPressed: () => setState(() => presetPurposes = !presetPurposes),
            ),
            if (presetPurposes) ...[
              Text(
                l10n.vehicleTripPresetPurposesInfo,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.blueGrey),
              ),
              const SizedBox(height: 8),
              OptionsListEditor(
                options: options,
                markInvalid: true,
                onChanged: (updated) => options = updated,
              ),
            ],
          ],
        );
      },
    );
  }
}

class VehicleTripFieldFillable extends FillableFieldWidget {
  final String groupId;
  VehicleTripValue vehicleTripValue;

  final List<String> purposeOptions;

  VehicleTripFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
    required this.groupId,
    required this.vehicleTripValue,
    this.purposeOptions = const [],
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Value': vehicleTripValue.toValueList(),
      'DeactivateMandatory': deactivateMandatory,
    };
  }

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    return VehicleTripFieldFillableWidget(parent: this, onValueChange: onValueChange!);
  }
}

class _PersonPickerResult {
  final String name;
  final String? userId;
  const _PersonPickerResult({required this.name, this.userId});
}

Future<_PersonPickerResult?> _showPersonPickerDialog(
  BuildContext context, {
  required String title,
}) {
  final freeTextController = TextEditingController();
  final l10n = AppLocalizations.of(context)!;

  return showDialog<_PersonPickerResult>(
    context: context,
    builder: (dialogContext) {
      return FutureBuilder<List<Map<String, String>>>(
        future: UserGroupLoader().fetchUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data ?? [];

          final freeTextRow = Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  l10n.vehicleTripPersonPickerFreeTextLabel,
                  style: Theme.of(dialogContext).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: freeTextController,
                        decoration: const InputDecoration(border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        final name = freeTextController.text.trim();
                        if (name.isEmpty) return;
                        Navigator.of(dialogContext).pop(_PersonPickerResult(name: name));
                      },
                      child: Text(l10n.vehicleTripUseFreeTextNameButton),
                    ),
                  ],
                ),
              ],
            ),
          );

          return BaseDialog(
            title: title,
            content: <Widget>[
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.vehicleTripPersonPickerInfo,
                  style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              ...users.map((user) {
                final username = user['username'] ?? '';
                return ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(username),
                  onTap: () => Navigator.of(dialogContext).pop(
                    _PersonPickerResult(name: username, userId: user['id']),
                  ),
                );
              }),
              freeTextRow,
            ],
            enableSearch: users.isNotEmpty,
            searchCriteria: (widget, query) {
              if (widget is ListTile && widget.title != null) {
                final userTitle = (widget.title as Text).data ?? '';
                return userTitle.toLowerCase().contains(query.toLowerCase());
              }
              return true;
            },
            onClose: () => Navigator.of(dialogContext).pop(),
          );
        },
      );
    },
  );
}

Future<Vehicle?> _showVehiclePickerDialog(BuildContext context, List<Vehicle> vehicles, String groupId) {
  final l10n = AppLocalizations.of(context)!;

  return showDialog<Vehicle>(
    context: context,
    builder: (dialogContext) {
      return BaseDialog(
        title: l10n.vehicleTripSelectVehicleDialogTitle,
        content: vehicles.map((vehicle) {
          return ListTile(
            leading: Icon(
              vehicle.isAvailable ? Icons.directions_car : Icons.build,
              color: vehicle.isAvailable ? Colors.blueGrey : Colors.orange,
            ),
            title: Row(
              children: [
                Flexible(child: Text('${vehicle.fahrzeugkennung} · ${vehicle.kennzeichen}')),
                if (vehicle.isInheritedIn(groupId)) ...[
                  const SizedBox(width: 6),
                  const InheritedVehicleBadge(),
                ],
              ],
            ),
            subtitle: vehicle.isAvailable
                ? null
                : Text(l10n.vehicleStatusUnavailable, style: const TextStyle(color: Colors.orange)),
            onTap: () => Navigator.of(dialogContext).pop(vehicle),
          );
        }).toList(),
        onClose: () => Navigator.of(dialogContext).pop(),
      );
    },
  );
}

class VehicleTripFieldFillableWidget extends StatefulWidget {
  static const String safeDelimiter = "\u241EDELIM\u241E";
  final VehicleTripFieldFillable parent;
  final Function(String) onValueChange;

  const VehicleTripFieldFillableWidget({super.key, required this.parent, required this.onValueChange});

  @override
  State<VehicleTripFieldFillableWidget> createState() => _VehicleTripFieldFillableWidgetState();
}

class _VehicleTripFieldFillableWidgetState extends State<VehicleTripFieldFillableWidget> {
  final VehicleHandler _vehicleHandler = VehicleHandler();
  late final TextEditingController _startController;
  late final TextEditingController _endController;
  late final TextEditingController _purposeController;
  bool _loadingVehicles = false;
  bool _startOdometerMayBeStale = false;

  String? _discardedPurpose;

  late final List<String> _purposeOptions = cleanTemplateOptions(widget.parent.purposeOptions);

  @override
  void initState() {
    super.initState();
    final value = widget.parent.vehicleTripValue;
    if (value.purpose.trim().isNotEmpty && !vehicleTripPurposeAllowed(value.purpose, _purposeOptions)) {
      _discardedPurpose = value.purpose.trim();
      value.purpose = '';
    } else if (_purposeOptions.isNotEmpty) {
      value.purpose = value.purpose.trim();
    }
    _startController = TextEditingController(text: value.start);
    _endController = TextEditingController(text: value.end);
    _purposeController = TextEditingController(text: value.purpose);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onValueChange(value.toValueList().join(VehicleTripFieldFillableWidget.safeDelimiter));
    });
  }

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  void _emitChange() {
    widget.onValueChange(
      widget.parent.vehicleTripValue.toValueList().join(VehicleTripFieldFillableWidget.safeDelimiter),
    );
  }

  Future<void> _pickVehicle() async {
    final l10n = AppLocalizations.of(context)!;

    setState(() => _loadingVehicles = true);
    List<Vehicle> vehicles = [];
    try {
      vehicles = await _vehicleHandler.getCachedVehiclesForGroup(widget.parent.groupId);
    } catch (_) {
      // Ignored on purpose.
    } finally {
      if (mounted) setState(() => _loadingVehicles = false);
    }

    if (!mounted) return;
    if (vehicles.isEmpty) {
      ErrorNotification(l10n.vehicleTripNoVehiclesAvailable, Icons.error_outline).show(context);
      return;
    }

    final selected = await _showVehiclePickerDialog(context, vehicles, widget.parent.groupId);
    if (selected == null) return;

    if (!mounted) return;

    var vehicleForOdometer = selected;
    var odometerIsFresh = false;
    setState(() => _loadingVehicles = true);
    try {
      vehicleForOdometer = await _vehicleHandler.getVehicleById(selected.id, groupId: widget.parent.groupId);
      odometerIsFresh = true;
    } catch (_) {
      if (mounted) {
        final stillLooksOnline = Provider.of<OnlineStatusNotifier>(context, listen: false).isOnline;
        if (stillLooksOnline) {
          ErrorNotification(l10n.vehicleTripOdometerRefreshError, Icons.error_outline).show(context);
        }
      }
    } finally {
      if (mounted) setState(() => _loadingVehicles = false);
    }

    if (!mounted) return;

    setState(() {
      widget.parent.vehicleTripValue.vehicleId = selected.id;
      widget.parent.vehicleTripValue.vehicleLabel = '${selected.fahrzeugkennung} · ${selected.kennzeichen}';
      if (vehicleForOdometer.currentOdometerKm != null) {
        _startController.text = vehicleForOdometer.currentOdometerKm.toString();
        widget.parent.vehicleTripValue.start = _startController.text;
        _startOdometerMayBeStale = !odometerIsFresh;
      } else {
        _startController.clear();
        widget.parent.vehicleTripValue.start = '';
        _startOdometerMayBeStale = false;
      }
    });
    _emitChange();
  }

  Future<void> _pickPerson({required bool isCoDriver}) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await _showPersonPickerDialog(
      context,
      title: isCoDriver ? l10n.vehicleTripSelectCoDriverDialogTitle : l10n.vehicleTripSelectDriverDialogTitle,
    );
    if (result == null) return;

    setState(() {
      if (isCoDriver) {
        widget.parent.vehicleTripValue.coDriverName = result.name;
        widget.parent.vehicleTripValue.coDriverUserId = result.userId ?? '';
      } else {
        widget.parent.vehicleTripValue.driverName = result.name;
        widget.parent.vehicleTripValue.driverUserId = result.userId ?? '';
      }
    });
    _emitChange();
  }

  void _clearCoDriver() {
    setState(() {
      widget.parent.vehicleTripValue.coDriverName = '';
      widget.parent.vehicleTripValue.coDriverUserId = '';
    });
    _emitChange();
  }

  Future<void> _pickDateTime({required bool isEnd}) async {
    final value = widget.parent.vehicleTripValue;
    final current = isEnd ? value.usageEnd : value.usageStart;
    final initialDateTime =
        LocalDateTimeCodec.decodeDateTime(current) ?? DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selectedDate == null) return;

    if (!mounted) return;
    final selectedTime = await showAppTimePicker(
      context,
      initialTime: TimeOfDay.fromDateTime(initialDateTime),
    );
    if (selectedTime == null) return;

    final combined = LocalDateTimeCodec.encodeDateTime(DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    ));

    setState(() {
      if (isEnd) {
        value.usageEnd = combined;
      } else {
        value.usageStart = combined;
      }
    });
    _emitChange();
  }

  Widget _buildPersonRow(
    BuildContext context, {
    required String label,
    required String name,
    required String selectButtonLabel,
    required VoidCallback onSelect,
    VoidCallback? onClear,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        if (name.isEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.person_add),
              label: Text(selectButtonLabel),
              onPressed: onSelect,
            ),
          )
        else
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Chip(
                avatar: CircleAvatar(
                  child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?'),
                ),
                label: Text(name),
                onDeleted: onClear,
              ),
              TextButton(
                onPressed: onSelect,
                child: Text(l10n.changeSelectedUserFromSystem),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildPurposeDropdown(AppLocalizations l10n, VehicleTripValue value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          key: const ValueKey('vehicleTripPurposeDropdown'),
          initialValue: _purposeOptions.contains(value.purpose) ? value.purpose : null,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.vehicleTripPurposeLabel,
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final option in _purposeOptions)
              DropdownMenuItem(value: option, child: Text(option, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (selected) {
            if (selected == null) return;
            setState(() {
              value.purpose = selected;
              _discardedPurpose = null;
            });
            _emitChange();
          },
        ),
        if (_discardedPurpose != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: Colors.orange, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.vehicleTripPurposeNoLongerAvailable(_discardedPurpose!),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.orange[800]),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = widget.parent.vehicleTripValue;

    final startVal = int.tryParse(value.start);
    final endVal = int.tryParse(value.end);

    final usageInvalid = value.usageStart.isNotEmpty &&
        value.usageEnd.isNotEmpty &&
        (LocalDateTimeCodec.decodeDateTime(value.usageEnd)?.isBefore(LocalDateTimeCodec.decodeDateTime(value.usageStart) ?? DateTime(0)) ?? false);

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.vehicleTripVehicleLabel, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                value.vehicleLabel.isEmpty ? l10n.vehicleTripNoVehicleSelected : value.vehicleLabel,
                style: Theme.of(context).textTheme.bodyLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            ElevatedButton(
              onPressed: _loadingVehicles ? null : _pickVehicle,
              child: _loadingVehicles
                  ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(value.vehicleLabel.isEmpty ? l10n.vehicleTripSelectVehicleButton : l10n.vehicleTripChangeVehicleButton),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: TextField(
                controller: _startController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: l10n.vehicleTripStartLabel,
                  border: const OutlineInputBorder(),
                  suffixText: 'km',
                ),
                onChanged: (v) {
                  setState(() {
                    value.start = v.trim();
                    _startOdometerMayBeStale = false;
                  });
                  _emitChange();
                },
              ),
            ),
          ],
        ),
        if (_startOdometerMayBeStale)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.vehicleTripOdometerMayBeStaleWarning,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.orange[800]),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        TextField(
          controller: _endController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: l10n.vehicleTripEndLabel,
            border: const OutlineInputBorder(),
            suffixText: 'km',
          ),
          onChanged: (v) {
            setState(() => value.end = v.trim());
            _emitChange();
          },
        ),
        if (startVal != null && endVal != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              endVal < startVal
                  ? l10n.odometerEndBeforeStart
                  : '${l10n.odometerDistance}: ${endVal - startVal} km',
              style: TextStyle(
                color: endVal < startVal ? Colors.red : Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '${l10n.vehicleTripUsageStartLabel}: '
                '${value.usageStart.isEmpty ? l10n.protocolFillableFieldDateTimePlaceholder : LocalDateTimeCodec.displayDateTime(value.usageStart)}',
              ),
            ),
            const SizedBox(width: 6),
            ElevatedButton(
              onPressed: () => _pickDateTime(isEnd: false),
              child: Text(l10n.protocolFillableFieldDateTimeSetButton),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '${l10n.vehicleTripUsageEndLabel}: '
                '${value.usageEnd.isEmpty ? l10n.protocolFillableFieldDateTimePlaceholder : LocalDateTimeCodec.displayDateTime(value.usageEnd)}',
              ),
            ),
            const SizedBox(width: 6),
            ElevatedButton(
              onPressed: () => _pickDateTime(isEnd: true),
              child: Text(l10n.protocolFillableFieldDateTimeSetButton),
            ),
          ],
        ),
        if (usageInvalid)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l10n.vehicleTripUsagePeriodInvalid, style: const TextStyle(color: Colors.red)),
          ),
        const SizedBox(height: 16),
        if (_purposeOptions.isEmpty)
          TextField(
            controller: _purposeController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: l10n.vehicleTripPurposeLabel,
              border: const OutlineInputBorder(),
            ),
            onChanged: (v) {
              value.purpose = v;
              _emitChange();
            },
          )
        else
          _buildPurposeDropdown(l10n, value),
        const SizedBox(height: 16),
        _buildPersonRow(
          context,
          label: l10n.vehicleTripDriverLabel,
          name: value.driverName,
          selectButtonLabel: l10n.vehicleTripSelectDriverButton,
          onSelect: () => _pickPerson(isCoDriver: false),
        ),
        const SizedBox(height: 12),
        _buildPersonRow(
          context,
          label: l10n.vehicleTripCoDriverLabel,
          name: value.coDriverName,
          selectButtonLabel: l10n.vehicleTripSelectCoDriverButton,
          onSelect: () => _pickPerson(isCoDriver: true),
          onClear: value.coDriverName.isNotEmpty ? _clearCoDriver : null,
        ),
      ],
    );

    return widget.parent.buildBaseFieldWidget(context, fieldContent, onValueChange: (s) => widget.onValueChange(s));
  }
}

class VehicleTripFieldReadable extends ReadableFieldWidget {
  final VehicleTripValue vehicleTripValue;

  VehicleTripFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required this.vehicleTripValue,
  });

  @override
  Widget buildFieldWidget(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = vehicleTripValue;

    String formatDateTime(String iso) {
      if (iso.isEmpty) return l10n.vehicleTripNotSpecified;
      return LocalDateTimeCodec.displayDateTime(iso);
    }

    final startVal = int.tryParse(value.start);
    final endVal = int.tryParse(value.end);
    final distance = (startVal != null && endVal != null && endVal >= startVal) ? '${endVal - startVal} km' : '-';

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _VehicleTripReadableRow(
          label: l10n.vehicleTripVehicleLabel,
          value: value.vehicleLabel.isEmpty ? l10n.vehicleTripNotSpecified : value.vehicleLabel,
        ),
        const SizedBox(height: 4),
        _VehicleTripReadableRow(
          label: l10n.vehicleTripStartLabel,
          value: value.start.isEmpty ? '-' : '${value.start} km',
        ),
        const SizedBox(height: 4),
        _VehicleTripReadableRow(
          label: l10n.vehicleTripEndLabel,
          value: value.end.isEmpty ? '-' : '${value.end} km',
        ),
        const SizedBox(height: 4),
        _VehicleTripReadableRow(label: l10n.odometerDistance, value: distance),
        const SizedBox(height: 4),
        _VehicleTripReadableRow(
          label: l10n.vehicleTripUsageStartLabel,
          value: formatDateTime(value.usageStart),
        ),
        const SizedBox(height: 4),
        _VehicleTripReadableRow(
          label: l10n.vehicleTripUsageEndLabel,
          value: formatDateTime(value.usageEnd),
        ),
        const SizedBox(height: 4),
        _VehicleTripReadableRow(
          label: l10n.vehicleTripPurposeLabel,
          value: value.purpose.isEmpty ? l10n.vehicleTripNotSpecified : value.purpose,
        ),
        const SizedBox(height: 4),
        _VehicleTripReadableRow(
          label: l10n.vehicleTripDriverLabel,
          value: value.driverName.isEmpty ? l10n.vehicleTripNotSpecified : value.driverName,
        ),
        if (value.coDriverName.isNotEmpty) ...[
          const SizedBox(height: 4),
          _VehicleTripReadableRow(label: l10n.vehicleTripCoDriverLabel, value: value.coDriverName),
        ],
      ],
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}

class _VehicleTripReadableRow extends StatelessWidget {
  final String label;
  final String value;
  const _VehicleTripReadableRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium)),
      ],
    );
  }
}
