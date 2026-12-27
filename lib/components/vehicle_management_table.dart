import 'package:app/components/help_links.dart';
import 'package:app/components/http_request.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/components/system_user.dart';
import 'package:app/components/vehicle_handler.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:app/src/role-checker/user_data.dart';
import 'package:app/components/vehicle.dart';
import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/time/local_date_time.dart';

import 'base_confirmation_dialog.dart';
import 'input_confirmation_dialog.dart';

class VehicleManagementTable extends StatefulWidget {
  final String groupId;
  final List<Vehicle> vehicles;

  const VehicleManagementTable({
    super.key,
    required this.groupId,
    required this.vehicles,
  });

  @override
  State<VehicleManagementTable> createState() => _VehicleManagementTableState();
}

class _VehicleManagementTableState extends State<VehicleManagementTable> {
  final VehicleHandler vehicleHandler = VehicleHandler();
  final SystemUserHandler systemUserHandler = SystemUserHandler();
  final TextEditingController fahrzeugkennungController = TextEditingController();
  final TextEditingController kennzeichenController = TextEditingController();
  final TextEditingController initialOdometerController = TextEditingController();

  late List<Vehicle> vehicles;
  List<SystemUser> groupMembers = [];
  String? newResponsibleUserId;
  bool newIsSharedWithSubgroups = false;
  bool isCreating = false;

  @override
  void initState() {
    super.initState();
    vehicles = List.from(widget.vehicles);
    loadGroupMembers();
  }

  @override
  void dispose() {
    fahrzeugkennungController.dispose();
    kennzeichenController.dispose();
    initialOdometerController.dispose();
    super.dispose();
  }

  Future<void> loadGroupMembers() async {
    try {
      final members = await systemUserHandler.getUserAcrossSystem("", groupId: widget.groupId);
      if (!mounted) return;
      setState(() {
        groupMembers = members;
      });
    } catch (_) {
      // ignore – responsible-user dropdown simply stays empty
    }
  }

  Future<void> createVehicle() async {
    final loc = AppLocalizations.of(context)!;
    final fahrzeugkennung = fahrzeugkennungController.text.trim();
    final kennzeichen = kennzeichenController.text.trim();

    if (fahrzeugkennung.isEmpty) {
      ErrorNotification(loc.vehicleFahrzeugkennungRequired, Icons.error_outline).show(context);
      return;
    }
    if (kennzeichen.isEmpty) {
      ErrorNotification(loc.vehicleKennzeichenRequired, Icons.error_outline).show(context);
      return;
    }

    final initialOdometer = int.tryParse(initialOdometerController.text.trim());

    setState(() => isCreating = true);
    try {
      final vehicle = await vehicleHandler.createVehicle(
        widget.groupId,
        fahrzeugkennung: fahrzeugkennung,
        kennzeichen: kennzeichen,
        responsibleUserId: newResponsibleUserId,
        initialOdometerKm: initialOdometer,
        isSharedWithSubgroups: newIsSharedWithSubgroups,
      );
      if (!mounted) return;
      setState(() {
        vehicles.add(vehicle);
        fahrzeugkennungController.clear();
        kennzeichenController.clear();
        initialOdometerController.clear();
        newResponsibleUserId = null;
        newIsSharedWithSubgroups = false;
      });
    } on HttpException catch (e) {
      if (!mounted) return;
      ErrorNotification(
        e.statusCode == 403 ? loc.notEnoughPermissions : loc.vehicleCreateError,
        Icons.error_outline,
      ).show(context);
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(loc.vehicleCreateError, Icons.error_outline).show(context);
    } finally {
      if (mounted) setState(() => isCreating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Column(
      children: [
        Text(
          loc.vehicleManagementInfo,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.blueGrey,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        if (vehicles.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              loc.vehicleEmptyState,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          Column(
            children: vehicles.map((vehicle) {
              return VehicleCard(
                key: ValueKey(vehicle.id),
                vehicle: vehicle,
                groupMembers: groupMembers,
                vehicleHandler: vehicleHandler,
                onUpdated: (updated) {
                  setState(() {
                    final idx = vehicles.indexWhere((v) => v.id == updated.id);
                    if (idx != -1) vehicles[idx] = updated;
                  });
                },
                onArchived: () {
                  setState(() {
                    vehicles.removeWhere((v) => v.id == vehicle.id);
                  });
                },
              );
            }).toList(),
          ),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 8),
        RoleWidget(
          requiredPermission: [Permission.manageVehicles],
          blockContent: true,
          allPermissionsRequired: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.vehicleAddButton,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: fahrzeugkennungController,
                decoration: InputDecoration(
                  labelText: loc.vehicleFahrzeugkennungLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: kennzeichenController,
                decoration: InputDecoration(
                  labelText: loc.vehicleKennzeichenLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String?>(
                initialValue: newResponsibleUserId,
                decoration: InputDecoration(
                  labelText: loc.vehicleResponsibleUserLabel,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(loc.vehicleResponsibleUserNone),
                  ),
                  ...groupMembers.map(
                    (u) => DropdownMenuItem<String?>(value: u.id, child: Text(u.name)),
                  ),
                ],
                onChanged: (value) => setState(() => newResponsibleUserId = value),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: initialOdometerController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: loc.vehicleInitialOdometerLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(loc.vehicleSharedWithSubgroupsLabel),
                subtitle: Text(loc.vehicleSharedWithSubgroupsHint),
                value: newIsSharedWithSubgroups,
                onChanged: (value) => setState(() => newIsSharedWithSubgroups = value),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: isCreating ? null : createVehicle,
                  child: isCreating
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(loc.vehicleAddButton),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class VehicleCard extends StatefulWidget {
  final Vehicle vehicle;
  final List<SystemUser> groupMembers;
  final VehicleHandler vehicleHandler;
  final ValueChanged<Vehicle> onUpdated;
  final VoidCallback onArchived;

  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.groupMembers,
    required this.vehicleHandler,
    required this.onUpdated,
    required this.onArchived,
  });

  @override
  State<VehicleCard> createState() => _VehicleCardState();
}

class _VehicleCardState extends State<VehicleCard> {
  late TextEditingController fahrzeugkennungController;
  late TextEditingController kennzeichenController;
  final TextEditingController unavailableReasonController = TextEditingController();
  String? responsibleUserId;
  DateTime? nextMonthEndCheckDueDate;
  late bool isSharedWithSubgroups;
  bool isSaving = false;
  bool isArchiving = false;
  bool isTogglingAvailability = false;

  @override
  void initState() {
    super.initState();
    fahrzeugkennungController = TextEditingController(text: widget.vehicle.fahrzeugkennung);
    kennzeichenController = TextEditingController(text: widget.vehicle.kennzeichen);
    responsibleUserId = widget.vehicle.responsibleUserId;
    final due = widget.vehicle.nextMonthEndCheckDueDate;
    nextMonthEndCheckDueDate = LocalDateTimeCodec.decodeCalendarDate(due);
    isSharedWithSubgroups = widget.vehicle.isSharedWithSubgroups;
  }

  @override
  void dispose() {
    fahrzeugkennungController.dispose();
    kennzeichenController.dispose();
    unavailableReasonController.dispose();
    super.dispose();
  }

  String memberName(String? userId) {
    if (userId == null) return '';
    final match = widget.groupMembers.where((u) => u.id == userId);
    return match.isNotEmpty ? match.first.name : userId;
  }

  Future<void> saveVehicle() async {
    final loc = AppLocalizations.of(context)!;
    final fahrzeugkennung = fahrzeugkennungController.text.trim();
    final kennzeichen = kennzeichenController.text.trim();

    if (fahrzeugkennung.isEmpty) {
      ErrorNotification(loc.vehicleFahrzeugkennungRequired, Icons.error_outline).show(context);
      return;
    }
    if (kennzeichen.isEmpty) {
      ErrorNotification(loc.vehicleKennzeichenRequired, Icons.error_outline).show(context);
      return;
    }

    setState(() => isSaving = true);
    try {
      final updated = await widget.vehicleHandler.updateVehicle(
        widget.vehicle.id,
        fahrzeugkennung: fahrzeugkennung,
        kennzeichen: kennzeichen,
        responsibleUserId: responsibleUserId,
        nextMonthEndCheckDueDate: nextMonthEndCheckDueDate == null
            ? null
            : LocalDateTimeCodec.encodeDateTime(DateTime(nextMonthEndCheckDueDate!.year,
                nextMonthEndCheckDueDate!.month, nextMonthEndCheckDueDate!.day)),
        isSharedWithSubgroups: isSharedWithSubgroups,
      );
      widget.onUpdated(updated);
    } on HttpException catch (e) {
      if (!mounted) return;
      ErrorNotification(
        e.statusCode == 403 ? loc.notEnoughPermissions : loc.vehicleSaveError,
        Icons.error_outline,
      ).show(context);
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(loc.vehicleSaveError, Icons.error_outline).show(context);
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  Future<void> archiveVehicle() async {
    final loc = AppLocalizations.of(context)!;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => BaseConfirmationDialog(
        title: loc.vehicleArchiveConfirmationTitle,
        content: loc.vehicleArchiveConfirmationContent(contactForMessage()),
        confirmText: loc.confirm,
        cancelText: loc.cancel,
        onConfirm: () => Navigator.pop(context, true),
        onCancel: () => Navigator.pop(context, false),
      ),
    );
    if (confirm != true) return;

    setState(() => isArchiving = true);
    try {
      await widget.vehicleHandler.archiveVehicle(widget.vehicle.id);
      widget.onArchived();
    } on HttpException catch (e) {
      if (!mounted) return;
      ErrorNotification(
        e.statusCode == 403 ? loc.notEnoughPermissions : loc.vehicleArchiveError,
        Icons.error_outline,
      ).show(context);
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(loc.vehicleArchiveError, Icons.error_outline).show(context);
    } finally {
      if (mounted) setState(() => isArchiving = false);
    }
  }

  Future<void> markUnavailable() async {
    final loc = AppLocalizations.of(context)!;
    unavailableReasonController.clear();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => InputConfirmationDialog(
        title: loc.vehicleUnavailableReasonDialogTitle,
        content: loc.vehicleUnavailableReasonDialogContent,
        confirmText: loc.confirm,
        cancelText: loc.cancel,
        controller: unavailableReasonController,
        hintText: loc.vehicleUnavailableReasonHint,
        onConfirm: () => Navigator.pop(context, true),
        onCancel: () => Navigator.pop(context, false),
      ),
    );
    if (confirm != true) return;

    final reason = unavailableReasonController.text.trim();
    if (reason.isEmpty) {
      if (!mounted) return;
      ErrorNotification(loc.vehicleUnavailableReasonRequired, Icons.error_outline).show(context);
      return;
    }

    setState(() => isTogglingAvailability = true);
    try {
      final updated = await widget.vehicleHandler.markVehicleUnavailable(widget.vehicle.id, reason);
      widget.onUpdated(updated);
    } on HttpException catch (e) {
      if (!mounted) return;
      ErrorNotification(
        e.statusCode == 403 ? loc.notEnoughPermissions : loc.vehicleMarkUnavailableError,
        Icons.error_outline,
      ).show(context);
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(loc.vehicleMarkUnavailableError, Icons.error_outline).show(context);
    } finally {
      if (mounted) setState(() => isTogglingAvailability = false);
    }
  }

  Future<void> markAvailable() async {
    final loc = AppLocalizations.of(context)!;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => BaseConfirmationDialog(
        title: loc.vehicleMarkAvailableConfirmationTitle,
        content: loc.vehicleMarkAvailableConfirmationContent,
        confirmText: loc.confirm,
        cancelText: loc.cancel,
        onConfirm: () => Navigator.pop(context, true),
        onCancel: () => Navigator.pop(context, false),
      ),
    );
    if (confirm != true) return;

    setState(() => isTogglingAvailability = true);
    try {
      final updated = await widget.vehicleHandler.markVehicleAvailable(widget.vehicle.id);
      widget.onUpdated(updated);
    } on HttpException catch (e) {
      if (!mounted) return;
      ErrorNotification(
        e.statusCode == 403 ? loc.notEnoughPermissions : loc.vehicleMarkAvailableError,
        Icons.error_outline,
      ).show(context);
    } catch (e) {
      if (!mounted) return;
      ErrorNotification(loc.vehicleMarkAvailableError, Icons.error_outline).show(context);
    } finally {
      if (mounted) setState(() => isTogglingAvailability = false);
    }
  }

  // Server time as local date. Unreadable values are shown as sent.
  static String _serverDate(String raw) {
    final local = LocalDateTimeCodec.parseServerInstant(raw);
    return local == null ? raw : LocalDateTimeCodec.formatDate(local);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final vehicle = widget.vehicle;

    final availableResponsibleUsers = List<SystemUser>.from(widget.groupMembers);
    if (responsibleUserId != null && !availableResponsibleUsers.any((u) => u.id == responsibleUserId)) {
      availableResponsibleUsers.add(SystemUser(id: responsibleUserId!, name: responsibleUserId!));
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ExpansionTile(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${vehicle.fahrzeugkennung} · ${vehicle.kennzeichen}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                visualDensity: VisualDensity.compact,
                backgroundColor: vehicle.isAvailable
                    ? Colors.green.withValues(alpha: 0.15)
                    : Colors.orange.withValues(alpha: 0.2),
                label: Text(
                  vehicle.isAvailable
                      ? loc.vehicleStatusAvailable
                      : '${loc.vehicleStatusUnavailable}'
                        '${vehicle.unavailableReason != null ? ': ${vehicle.unavailableReason}' : ''}',
                  style: TextStyle(
                    color: vehicle.isAvailable ? Colors.green.shade800 : Colors.orange.shade900,
                  ),
                ),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RoleWidget(
              requiredPermission: [Permission.manageVehicles],
              blockContent: true,
              allPermissionsRequired: true,
              child: isTogglingAvailability
                  ? const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : Tooltip(
                      message: vehicle.isAvailable ? loc.vehicleMarkUnavailableTooltip : loc.vehicleMarkAvailableTooltip,
                      child: IconButton(
                        icon: Icon(
                          vehicle.isAvailable ? Icons.build : Icons.check_circle,
                          color: vehicle.isAvailable ? Colors.blueGrey : Colors.green,
                        ),
                        onPressed: vehicle.isAvailable ? markUnavailable : markAvailable,
                      ),
                    ),
            ),
            RoleWidget(
              requiredPermission: [Permission.manageVehicles],
              blockContent: true,
              allPermissionsRequired: true,
              child: isArchiving
                  ? const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : Tooltip(
                      message: loc.vehicleArchiveTooltip,
                      child: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
                        onPressed: archiveVehicle,
                      ),
                    ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: fahrzeugkennungController,
                  decoration: InputDecoration(
                    labelText: loc.vehicleFahrzeugkennungLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: kennzeichenController,
                  decoration: InputDecoration(
                    labelText: loc.vehicleKennzeichenLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  initialValue: responsibleUserId,
                  decoration: InputDecoration(
                    labelText: loc.vehicleResponsibleUserLabel,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(loc.vehicleResponsibleUserNone),
                    ),
                    ...availableResponsibleUsers.map(
                      (u) => DropdownMenuItem<String?>(value: u.id, child: Text(u.name)),
                    ),
                  ],
                  onChanged: (value) => setState(() => responsibleUserId = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(loc.vehicleSharedWithSubgroupsLabel),
                  subtitle: Text(loc.vehicleSharedWithSubgroupsHint),
                  value: isSharedWithSubgroups,
                  onChanged: (value) => setState(() => isSharedWithSubgroups = value),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${loc.vehicleNextMonthEndCheckLabel}: '
                        '${nextMonthEndCheckDueDate != null ? LocalDateTimeCodec.formatDate(nextMonthEndCheckDueDate!) : loc.vehicleNoDueDateSet}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    if (nextMonthEndCheckDueDate != null)
                      TextButton(
                        onPressed: () => setState(() => nextMonthEndCheckDueDate = null),
                        child: Text(loc.vehicleClearDueDateButton),
                      ),
                    ElevatedButton(
                      onPressed: () async {
                        final selectedDate = await showDatePicker(
                          context: context,
                          initialDate: nextMonthEndCheckDueDate ?? DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (selectedDate != null) {
                          setState(() => nextMonthEndCheckDueDate = selectedDate);
                        }
                      },
                      child: Text(loc.vehicleSetDueDateButton),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (vehicle.currentOdometerKm != null)
                  Text(
                    '${loc.vehicleCurrentOdometerLabel}: ${vehicle.currentOdometerKm} km',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (vehicle.lastMonthEndCheckAt != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${loc.vehicleLastMonthEndCheckLabel}: '
                      '${_serverDate(vehicle.lastMonthEndCheckAt!)}'
                      '${vehicle.lastMonthEndCheckByUserId != null ? ' (${memberName(vehicle.lastMonthEndCheckByUserId)})' : ''}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                if (!vehicle.isAvailable && vehicle.unavailableSince != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${loc.vehicleUnavailableSinceLabel}: '
                      '${_serverDate(vehicle.unavailableSince!)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: 12),
                RoleWidget(
                  requiredPermission: [Permission.manageVehicles],
                  blockContent: true,
                  allPermissionsRequired: true,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: isSaving
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(AppLocalizations.of(context)!.saveButton),
                      onPressed: isSaving ? null : saveVehicle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
