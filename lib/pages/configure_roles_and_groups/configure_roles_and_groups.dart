import 'package:app/components/permissions_and_groups.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/src/role-checker/role.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:app/components/nav_bar.dart';
import 'package:app/components/notification_bar.dart';
import 'package:app/components/base_dialog.dart';
import 'package:app/src/role-checker/group.dart';
import 'package:app/src/role-checker/role_selection_table.dart';
import 'package:app/components/base_info_dialog.dart';
import 'package:app/components/dialog_helper.dart';
import 'package:app/src/role-checker/member_edit_dialog.dart';
import 'package:app/src/role-checker/permission_table.dart';

class ConfigureRolesAndGroupsPage extends StatefulWidget {
  const ConfigureRolesAndGroupsPage({super.key});

  @override
  State<ConfigureRolesAndGroupsPage> createState() => _ConfigureRolesAndGroupsPageState();
}

class _ConfigureRolesAndGroupsPageState extends State<ConfigureRolesAndGroupsPage> {
  final TextEditingController textController = TextEditingController();
  final TextEditingController newApplicationRoleNameController = TextEditingController();
  final PermissionAndGroupHandler permissionAndGroupHandler = PermissionAndGroupHandler();
  bool isLoading = false;
  List<Group> groups = [];
  List<Role> applicationRoles = [];

  @override
  void initState() {
    super.initState();
    loadGroupsAndUser();
  }

  Future<void> loadGroupsAndUser() async {
    setState(() {
      isLoading = true;
    });

    try {
      groups = await permissionAndGroupHandler.getGroups();
      applicationRoles = await permissionAndGroupHandler.getRolesForApplication();
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> handleCreateApplicationRole() async {
    final applicationRoleName = newApplicationRoleNameController.text.trim();
    if (applicationRoleName.isEmpty) {
      return;
    }

    final success = await permissionAndGroupHandler.postRoleForApplication(applicationRoleName);
    if (success) {
      final updatedApplicationRoles = await permissionAndGroupHandler.getRolesForApplication();
      setState(() {
        applicationRoles = updatedApplicationRoles;
      });
    } else {
      if (!mounted) return;
      ErrorNotification(
        AppLocalizations.of(context)!.errorPushingNewPermissionToGroup,
        Icons.error_outline,
      ).show(context);
    }
    newApplicationRoleNameController.clear();
  }

  @override
  void dispose() {
    newApplicationRoleNameController.dispose();
    super.dispose();
  }

  void handleCreateGroup() async {
    final groupName = textController.text.trim();
    if (groupName.isEmpty) {
      return;
    }

    final success = await permissionAndGroupHandler.postGroup(groupName);
    if (success) {
      final updatedGroups = await permissionAndGroupHandler.getGroups();
      setState(() {
        groups = updatedGroups;
      });
    } else {
      if (!mounted) return;
      ErrorNotification(
        AppLocalizations.of(context)!.errorPushingNewGroup,
        Icons.error_outline,
      ).show(context);
    }
  }

  void openRoleSelectionDialog(String groupId, BuildContext context) async {
    final List<Role> groupRoles = await permissionAndGroupHandler.getRolesForGroup(groupId, context);


      if (mounted) {
        showUnfocusingDialog(
          context: context,
          builder: (context) {
            return BaseDialog(
              title: AppLocalizations.of(context)!.configureGroupsAndRolesAvailableRoles,
              content: RoleSelectionTable(
                groupId: groupId,
                groupRoles: groupRoles
                ),
              onSave: () {
                Navigator.of(context).pop();
              },
              saveButtonText: AppLocalizations.of(context)!.okOption,
            );
          },
        );
      }
  }

  void openUserSelectionDialog(String groupId) async {
    final List<Role> groupRoles = await permissionAndGroupHandler.getRolesForGroup(groupId, context);

    if (mounted) {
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
  }

  void openApplicationPermissionSelectionDialog(String roleId, BuildContext context) async {
    final Role role = await permissionAndGroupHandler.getPermissionsForApplicationRole(roleId, context);
    if (mounted) {
      showUnfocusingDialog(
        context: context,
        builder: (context) {
          return BaseDialog(
            title: AppLocalizations.of(context)!.configureGroupsAndRolesAvailableRoles,
            content: ApplicationRoleSelectionTable(
              roleId: roleId,
              role: role,
            ),
            onSave: () {
              Navigator.of(context).pop();
            },
            saveButtonText: AppLocalizations.of(context)!.okOption,
          );
        },
      );
    }

  }

  void openApplicationRoleUserSelectionDialog(String roleId, BuildContext context) async {
    final Role role = await permissionAndGroupHandler.getPermissionsForApplicationRole(roleId, context);
    if (mounted) {
      showUnfocusingDialog(
        context: context,
        builder: (context) {
          return ApplicationRoleMemberEditDialog(
            roleId: roleId,
            role: role
          );
        },
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return RoleWidget(
        requiredPermission: [Permission.createRole, Permission.manageGroup, Permission.createGroup],
        allPermissionsRequired: false,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.profileConfigureGroupsAndRolesButton,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.configureGroupsAndRolesGroupHeader,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  groups.isEmpty
                      ? const SizedBox.shrink()
                      : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 16),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 500),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const ClampingScrollPhysics(),
                          itemCount: groups.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 1),
                          itemBuilder: (context, index) {
                            final group = groups[index];
                            return Card(
                              child: ExpansionTile(
                                title: Text(group.name),
                                trailing: const Icon(Icons.expand_more),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: LayoutBuilder(
                                      builder: (context, constraints) {
                                        if (constraints.maxWidth < 400) {
                                          return Column(
                                            crossAxisAlignment: CrossAxisAlignment.stretch,
                                            children: [
                                              ElevatedButton(
                                                onPressed: () {
                                                  openUserSelectionDialog(group.id);
                                                },
                                                child: Text(AppLocalizations.of(context)!.configureGroupsAndRolesAddMember),
                                              ),
                                              const SizedBox(height: 8),
                                              ElevatedButton(
                                                onPressed: () {
                                                  openRoleSelectionDialog(group.id, context);
                                                },
                                                child: Text(AppLocalizations.of(context)!.configureGroupsAndRolesEditRoles),
                                              ),
                                            ],
                                          );
                                        } else {
                                          return Wrap(
                                            spacing: 16,
                                            runSpacing: 16,
                                            alignment: WrapAlignment.spaceEvenly,
                                            children: [
                                              Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    AppLocalizations.of(context)!.configureGroupsAndRolesUserHeaderSpecific,
                                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  ElevatedButton(
                                                    onPressed: () {
                                                      openUserSelectionDialog(group.id);
                                                    },
                                                    child: Text(AppLocalizations.of(context)!.configureGroupsAndRolesAddMember),
                                                  ),
                                                ],
                                              ),
                                              Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    AppLocalizations.of(context)!.configureGroupsAndRolesGroupHeaderSpecific,
                                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  ElevatedButton(
                                                    onPressed: () {
                                                      openRoleSelectionDialog(group.id, context);
                                                    },
                                                    child: Text(AppLocalizations.of(context)!.configureGroupsAndRolesEditRoles),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  RoleWidget(
                      requiredPermission: [Permission.createGroup],
                      blockContent: true,
                      onlyApplicationPermissions: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: textController,
                                  decoration: InputDecoration(
                                    labelText: AppLocalizations.of(context)!.configureGroupsAndRolesPostNewGroupPlaceholder,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () async {
                                  FocusScope.of(context).unfocus();
                                  handleCreateGroup();
                                  textController.clear();
                                },
                                child: Text(AppLocalizations.of(context)!.configureGroupsAndRolesPostNewGroupButton),
                              ),
                            ],
                          ),
                        ],
                      )
                  ),

                  RoleWidget(
                      requiredPermission: [Permission.createRole],
                      blockContent: true,
                      allPermissionsRequired: true,
                      onlyApplicationPermissions: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  AppLocalizations.of(context)!.applicationRolesTitle,
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              InfoIconButton(
                                dialogTitle: AppLocalizations.of(context)!.applicationRolesTitle,
                                dialogContent: AppLocalizations.of(context)!.applicationRolesInfo,
                                confirmText: AppLocalizations.of(context)!.okOption,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 500),
                            child: ListView.separated(
                              shrinkWrap: true,
                              physics: const ClampingScrollPhysics(),
                              itemCount: applicationRoles.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final role = applicationRoles[index];
                                return Card(
                                  child: ExpansionTile(
                                    title: Text(role.name),
                                    trailing: const Icon(Icons.expand_more),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: LayoutBuilder(
                                          builder: (context, constraints) {
                                            if (constraints.maxWidth < 400) {
                                              return Column(
                                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                                children: [
                                                  ElevatedButton(
                                                    onPressed: () {
                                                      openApplicationRoleUserSelectionDialog(role.id, context);
                                                    },
                                                    child: Text(AppLocalizations.of(context)!.configureGroupsAndRolesAddMember),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  ElevatedButton(
                                                    onPressed: () {
                                                      openApplicationPermissionSelectionDialog(role.id, context);
                                                    },
                                                    child: Text(AppLocalizations.of(context)!.configureGroupsAndRolesEditRoles),
                                                  ),
                                                ],
                                              );
                                            } else {
                                              return Wrap(
                                                spacing: 16,
                                                runSpacing: 16,
                                                alignment: WrapAlignment.spaceEvenly,
                                                children: [
                                                  Column(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        AppLocalizations.of(context)!.configureGroupsAndRolesUserHeaderSpecific,
                                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                                      ),
                                                      const SizedBox(height: 8),
                                                      ElevatedButton(
                                                        onPressed: () {
                                                          openApplicationRoleUserSelectionDialog(role.id, context);
                                                        },
                                                        child: Text(AppLocalizations.of(context)!.configureGroupsAndRolesAddMember),
                                                      ),
                                                    ],
                                                  ),
                                                  Column(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        AppLocalizations.of(context)!.configureGroupsAndRolesGroupHeaderSpecific,
                                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                                      ),
                                                      const SizedBox(height: 8),
                                                      ElevatedButton(
                                                        onPressed: () {
                                                          openApplicationPermissionSelectionDialog(role.id, context);
                                                        },
                                                        child: Text(AppLocalizations.of(context)!.configureGroupsAndRolesEditRoles),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              );
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          RoleWidget(
                              requiredPermission: [Permission.createRole],
                              onlyApplicationPermissions: true,
                              blockContent: true,
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 16),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            controller: newApplicationRoleNameController,
                                            decoration: InputDecoration(
                                              labelText: AppLocalizations.of(context)!.configureGroupsAndRolesPostNewRolePlaceholder,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton(
                                          onPressed: () async {
                                            FocusScope.of(context).unfocus();
                                            await handleCreateApplicationRole();
                                          },
                                          child: Text(AppLocalizations.of(context)!.configureGroupsAndRolesAddRole),
                                        ),
                                      ],
                                    ),
                                  ],
                              )
                          ),
                        ],
                      )
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: const NavBar(),
        ),
    );
  }

}
