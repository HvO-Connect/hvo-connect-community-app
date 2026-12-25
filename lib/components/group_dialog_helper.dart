import 'package:flutter/material.dart';
import 'package:app/components/permissions_and_groups.dart';
import 'package:app/components/vehicle_handler.dart';
import 'package:app/src/role-checker/role.dart';
import 'package:app/src/role-checker/role_selection_table.dart';
import 'package:app/src/role-checker/member_edit_dialog.dart';
import 'package:app/components/vehicle.dart';
import 'package:app/components/vehicle_management_table.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';

// Opens the role selection of a group.

Future<void> openRoleSelectionDialogForGroup(
    BuildContext context,
    PermissionAndGroupHandler handler,
    String groupId,
  ) async {
  final List<Role> groupRoles = await handler.getRolesForGroup(groupId, context);

  showUnfocusingDialog(
    context: context,
    builder: (context) {
      return BaseDialog(
        title: AppLocalizations.of(context)!.configureGroupsAndRolesAvailableRoles,
        content: RoleSelectionTable(
          groupId: groupId,
          groupRoles: groupRoles,
        ),
        onSave: () {
          Navigator.of(context).pop();
        },
        saveButtonText: AppLocalizations.of(context)!.okOption,
      );
    },
  );
}

Future<void> openVehicleManagementDialogForGroup(
    BuildContext context,
    String groupId,
  ) async {
  final vehicleHandler = VehicleHandler();
  List<Vehicle> groupVehicles = [];
  try {
    groupVehicles = await vehicleHandler.getVehiclesForGroup(groupId);
  } catch (e) {
    if (!context.mounted) return;
    ErrorNotification(
      AppLocalizations.of(context)!.vehicleLoadError,
      Icons.error_outline,
    ).show(context);
    return;
  }

  if (!context.mounted) return;
  showUnfocusingDialog(
    context: context,
    builder: (context) {
      return BaseDialog(
        title: AppLocalizations.of(context)!.vehicleManagementButton,
        content: VehicleManagementTable(
          groupId: groupId,
          vehicles: groupVehicles,
        ),
        onSave: () {
          Navigator.of(context).pop();
        },
        saveButtonText: AppLocalizations.of(context)!.okOption,
      );
    },
  );
}

Future<void> openUserSelectionDialogForGroup(
    BuildContext context,
    PermissionAndGroupHandler handler,
    String groupId,
  ) async {
  final List<Role> groupRoles = await handler.getRolesForGroup(groupId, context);

  showUnfocusingDialog(
    context: context,
    builder: (context) {
      return MemberEditDialog(
        groupId: groupId,
        groupRoles: groupRoles,
      );
    },
  );
}
