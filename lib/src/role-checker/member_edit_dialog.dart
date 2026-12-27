import 'package:app/components/system_user.dart';
import 'package:app/components/user_role_selection_table.dart';
import 'package:app/components/user_search_and_selection.dart';
import 'package:app/src/role-checker/role.dart';
import 'package:app/src/role-checker/user_data.dart';
import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/components/permissions_and_groups.dart';
import 'package:app/components/notification_bar.dart';

class MemberEditDialog extends StatefulWidget {
  final String groupId;
  final List<Role> groupRoles;

  const MemberEditDialog({
    super.key,
    required this.groupId,
    required this.groupRoles,
  });

  @override
  _MemberEditDialogState createState() => _MemberEditDialogState();
}

class _MemberEditDialogState extends State<MemberEditDialog> {
  final SystemUserHandler systemUser = SystemUserHandler();
  final TextEditingController userSearchController = TextEditingController();

  late List<Role> groupRoles;
  SystemUser? selectedUser;

  @override
  void initState() {
    super.initState();
    groupRoles = widget.groupRoles;
  }

  bool isUserInRole(Role role) {
    if (selectedUser == null) return false;
    return role.memberIds.contains(selectedUser!.id);
  }

  Future<void> toggleUserRole(Role role) async {
    if (selectedUser == null) return;
    bool success = false;
    if (isUserInRole(role)) {
      success = await PermissionAndGroupHandler().removeUserFromRole(
        context,
        widget.groupId,
        role.id,
        selectedUser!.id,
      );
      if (success) {
        setState(() {
          role.memberIds.remove(selectedUser!.id);
        });
      }
    } else {
      success = await PermissionAndGroupHandler().addUserToRole(
        context,
        widget.groupId,
        role.id,
        selectedUser!.id,
      );
      if (success) {
        setState(() {
          role.memberIds.add(selectedUser!.id);
        });
      }
    }
    if (!success) {
      ErrorNotification(
        AppLocalizations.of(context)!.errorPushingNewPermissionToGroup,
        Icons.error_outline,
      ).show(context);
    }
  }

  @override
  void dispose() {
    userSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseDialog(
      title: AppLocalizations.of(context)!.configureGroupsAndRolesEditUser,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 400),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.memberInfoForGroupEditor,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.blueGrey,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              if (selectedUser == null) ...[
                UserSearchAndSelect(
                  onUserSelected: (user) {
                    setState(() {
                      selectedUser = user;
                    });
                  },
                  groupId: widget.groupId,
                  forceReload: true,
                ),
              ]
              else ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Chip(
                            backgroundColor: Theme.of(context).cardTheme.color,
                            avatar: CircleAvatar(
                              child: Text(
                                selectedUser!.name.isNotEmpty
                                    ? selectedUser!.name[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            label: Text(
                              selectedUser!.name,
                              style: const TextStyle(fontSize: 16),
                              overflow: TextOverflow.ellipsis,
                            ),
                            deleteIcon: const Icon(Icons.clear, size: 18),
                            onDeleted: () {
                              setState(() {
                                selectedUser = null;
                                userSearchController.clear();
                              });
                            },
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            selectedUser = null;
                            userSearchController.clear();
                          });
                        },
                        child: Text(AppLocalizations.of(context)!.changeSelectedUserFromSystem),
                      ),
                    ],
                  ),
                ),
              const Divider(),
              ],
              if (selectedUser != null)
              UserRoleSelectionTable(
                roles: groupRoles,
                headerLabel: AppLocalizations.of(context)!
                    .configureGroupsAndRolesFirstColumn,
                isUserInRole: (role) =>
                    role.memberIds.contains(selectedUser?.id ?? ''),
                onToggleRole: (role) => toggleUserRole(role),
              ),
            ],
          ),
        ),
      ),
      onSave: () => Navigator.of(context).pop(),
      saveButtonText: AppLocalizations.of(context)!.okOption,
    );
  }
}

class ApplicationRoleMemberEditDialog extends StatefulWidget {
  final String roleId;
  final Role role;

  const ApplicationRoleMemberEditDialog({
    super.key,
    required this.roleId,
    required this.role,
  });

  @override
  _ApplicationRoleMemberEditDialogState createState() => _ApplicationRoleMemberEditDialogState();
}

class _ApplicationRoleMemberEditDialogState extends State<ApplicationRoleMemberEditDialog> {
  final SystemUserHandler systemUser = SystemUserHandler();
  final TextEditingController userSearchController = TextEditingController();

  late Role applicationRole;
  SystemUser? selectedUser;

  @override
  void initState() {
    super.initState();
    applicationRole = widget.role;

  }

  bool isUserInRole(Role role) {
    if (selectedUser == null) return false;
    return role.memberIds.contains(selectedUser!.id);
  }

  Future<void> toggleUserInApplicationRole(Role role) async {
    if (selectedUser == null) return;
    final alreadyInRole = isUserInRole(role);
    bool success = false;

    if (alreadyInRole) {
      success = await PermissionAndGroupHandler().removeUserFromApplicationRole(
        context,
        widget.roleId,
        selectedUser!.id,
      );
      if (success) {
        setState(() {
          role.memberIds.remove(selectedUser!.id);
        });
      }
    } else {
      success = await PermissionAndGroupHandler().addUserToApplicationRole(
        context,
        widget.roleId,
        selectedUser!.id,
      );
      if (success) {
        setState(() {
          role.memberIds.add(selectedUser!.id);
        });
      }
    }

    if (!success) {
      ErrorNotification(
        AppLocalizations.of(context)!.errorPushingNewPermissionToGroup,
        Icons.error_outline,
      ).show(context);
    }
  }

  @override
  void dispose() {
    userSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseDialog(
      title: AppLocalizations.of(context)!.configureGroupsAndRolesEditUser,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 400),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (selectedUser == null) ...[
                UserSearchAndSelect(
                  onUserSelected: (user) {
                    setState(() {
                      selectedUser = user;
                    });
                  },
                  roleId: widget.roleId,
                  forceReload: true,
                ),
              ]
              else ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(
                        backgroundColor: Theme.of(context).cardTheme.color,
                        avatar: CircleAvatar(
                          child: Text(
                            selectedUser!.name.isNotEmpty
                                ? selectedUser!.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        label: Text(
                          selectedUser!.name,
                          style: const TextStyle(fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                        deleteIcon: const Icon(Icons.clear, size: 18),
                        onDeleted: () {
                          setState(() {
                            selectedUser = null;
                            userSearchController.clear();
                          });
                        },
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            selectedUser = null;
                            userSearchController.clear();
                          });
                        },
                        child: Text(AppLocalizations.of(context)!.changeSelectedUserFromSystem),
                      ),
                    ],
                  ),
                ),
                const Divider(),
              ],
              if (selectedUser != null)
              UserRoleSelectionTable(
                roles: [applicationRole],
                headerLabel: AppLocalizations.of(context)!
                    .configureGroupsAndRolesFirstColumn,
                isUserInRole: (role) =>
                    role.memberIds.contains(selectedUser?.id ?? ''),
                onToggleRole: (role) => toggleUserInApplicationRole(role),
              ),
            ],
          ),
        ),
      ),
      onSave: () => Navigator.of(context).pop(),
      saveButtonText: AppLocalizations.of(context)!.okOption,
    );
  }
}
