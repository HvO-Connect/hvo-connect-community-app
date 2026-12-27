import 'package:app/components/role_widget.dart';
import 'package:flutter/material.dart';
import 'package:app/src/role-checker/permission_table.dart';
import 'package:app/src/role-checker/role.dart';
import 'package:app/components/permissions_and_groups.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/role_permission_selection_table.dart';

import '../../components/base_confirmation_dialog.dart';

class RoleSelectionTable extends StatefulWidget {
  final String groupId;
  final List<Role> groupRoles;

  const RoleSelectionTable({
    super.key,
    required this.groupId,
    required this.groupRoles
  });

  @override
  State<RoleSelectionTable> createState() => _RoleSelectionTableState();
}

class _RoleSelectionTableState extends State<RoleSelectionTable> {
  final permissionAndGroupHandler = PermissionAndGroupHandler();
  final TextEditingController newRoleNameController = TextEditingController();
  late List<Role> roles;

  @override
  void initState() {
    super.initState();
    roles = widget.groupRoles;
  }

  Future<void> createRole() async {
    final roleName = newRoleNameController.text.trim();
    if (roleName.isEmpty) {
      return;
    }

    final roleId = await permissionAndGroupHandler.postRoleForGroup(widget.groupId, roleName);
    if (roleId == "") {
      if (!mounted) return;
      ErrorNotification(
        AppLocalizations.of(context)!.errorPushingNewPermissionToGroup,
        Icons.error_outline,
      ).show(context);
    } else {
      setState(() {
        roles.add(Role(id: roleId ,name: roleName, permissions: [], memberIds: []));
      });
    }
    newRoleNameController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          AppLocalizations.of(context)!.permissionInfoForGroupEditor,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.blueGrey,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Column(
          children: roles.map((role) {
            return RoleCard(
              role: role,
              groupId: widget.groupId,
              permissionAndGroupHandler: permissionAndGroupHandler,
              onDeleted: () {
                setState(() {
                  roles.removeWhere((r) => r.id == role.id);
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: newRoleNameController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.configureGroupsAndRolesPostNewRolePlaceholder,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                FocusScope.of(context).unfocus();
                createRole();
              },
              child: Text(AppLocalizations.of(context)!.configureGroupsAndRolesAddRole),
            ),
          ],
        ),
      ],
    );
  }
}

class RoleCard extends StatefulWidget {
  final Role role;
  final String groupId;
  final PermissionAndGroupHandler permissionAndGroupHandler;
  final VoidCallback onDeleted;

  const RoleCard({super.key,
    required this.role,
    required this.groupId,
    required this.permissionAndGroupHandler,
    required this.onDeleted,
  });

  @override
  State<RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<RoleCard> {
  late List<Permission> rolePermissions;

  @override
  void initState() {
    super.initState();
    rolePermissions = List.from(widget.role.permissions);
  }

  Future<void> togglePermission(Permission permission) async {
    final bool isAssigned = rolePermissions.contains(permission);
    bool success = false;

    setState(() {
      if (isAssigned) {
        rolePermissions.remove(permission);
      } else {
        rolePermissions.add(permission);
      }
    });

      success = await widget.permissionAndGroupHandler.putRoleForGroup(
        widget.groupId,
        widget.role.id,
        rolePermissions,
        widget.role.name,
      );

    if (!success) {
      setState(() {
        if (isAssigned) {
          rolePermissions.add(permission);
        } else {
          rolePermissions.remove(permission);
        }
      });
      if (!mounted) return;
      ErrorNotification(
        AppLocalizations.of(context)!.errorPushingNewPermissionToGroup,
        Icons.error_outline,
      ).show(context);
    } else {
      setState(() {

      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        title: Row(
          children: [
            Expanded(child: Text(widget.role.name)),
            RoleWidget(requiredPermission: [Permission.deleteRole],
              blockContent: true,
              allPermissionsRequired: true,
              child: IconButton(
                icon: const Icon(Icons.delete, color: Colors.deepOrangeAccent),
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  minimumSize: const Size(24, 24),
                  padding: const EdgeInsets.only(right: 12),
                ),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => BaseConfirmationDialog(
                      title: AppLocalizations.of(context)!.deleteRoleFromGroupTitle,
                      content: AppLocalizations.of(context)!.deleteRoleFromGroupContent,
                      confirmText: AppLocalizations.of(context)!.yesOption,
                      cancelText: AppLocalizations.of(context)!.cancel,
                      onConfirm: () async {
                        final success = await widget.permissionAndGroupHandler
                            .removeRoleFromGroup(context, widget.groupId, widget.role.id);
                        Navigator.of(context).pop();
                        if (success) {
                          widget.onDeleted();
                        } else {
                          ErrorNotification(
                            AppLocalizations.of(context)!.deleteRoleFromGroupError,
                            Icons.error_outline,
                          ).show(context);
                        }
                      },
                      onCancel: () => Navigator.of(context).pop(),
                    ),
                  );
                },
              ),

            ),
          ],
        ),
        children: [
          RolePermissionSelectionTable(
            rolePermissions: rolePermissions,
            onTogglePermission: togglePermission,
            contextType: PermissionContext.group,
          ),
        ],
      ),
    );
  }
}

class ApplicationRoleSelectionTable extends StatefulWidget {
  final String roleId;
  final Role role;

  const ApplicationRoleSelectionTable({super.key, required this.roleId, required this.role});

  @override
  _ApplicationRoleSelectionTableState createState() => _ApplicationRoleSelectionTableState();
}

class _ApplicationRoleSelectionTableState extends State<ApplicationRoleSelectionTable> {
  final PermissionAndGroupHandler permissionAndGroupHandler = PermissionAndGroupHandler();
  late List<Permission> rolePermissions;

  @override
  void initState() {
    super.initState();
    rolePermissions = List.from(widget.role.permissions);
  }

  Future<void> togglePermission(Permission permission) async {
    final bool isAssigned = rolePermissions.contains(permission);
    bool success = false;
    setState(() {
      if (isAssigned) {
        rolePermissions.remove(permission);
      } else {
        rolePermissions.add(permission);
      }
    });
    success = await permissionAndGroupHandler.putRoleForApplication(
      widget.roleId,
      rolePermissions,
      widget.role.name,
    );
    if (!success) {
      setState(() {
        if (isAssigned) {
          rolePermissions.add(permission);
        } else {
          rolePermissions.remove(permission);
        }
      });
      ErrorNotification(
        AppLocalizations.of(context)!.errorPushingNewPermissionToGroup,
        Icons.error_outline,
      ).show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RolePermissionSelectionTable(
        rolePermissions: rolePermissions,
        onTogglePermission: togglePermission,
        contextType: PermissionContext.applicationWide,
      ),
    );
  }
}
