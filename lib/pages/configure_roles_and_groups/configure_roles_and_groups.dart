import 'package:app/components/help_links.dart';
import 'package:app/components/app_logger.dart';
import 'package:app/components/archive_group_dialog.dart';
import 'package:app/components/entity_card_widgets.dart';
import 'package:app/components/http_request.dart';
import 'package:app/components/permissions_and_groups.dart';
import 'package:app/components/role_widget.dart';
import 'package:app/pages/configure_roles_and_groups/configure_group_hirarchie.dart';
import 'package:app/src/role-checker/role.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/src/secure_store.dart';
import 'package:flutter/foundation.dart';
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
import 'package:openid_client/openid_client.dart';
import 'package:app/components/group_dialog_helper.dart';
import '../../components/base_confirmation_dialog.dart';
import '../../components/hiorg_group.dart';
import '../../src/auth/authenticator.dart';
import 'package:app/src/pages/system_export_page.dart';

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
  String? authProviderId;
  List<HiOrgGroup> hiOrgGroups = [];
  bool isLoadingHiOrgGroups = false;
  bool isSavingHiOrgGroups = false;

  final TextEditingController groupSearchController = TextEditingController();
  final TextEditingController roleSearchController = TextEditingController();
  String _groupSearchQuery = '';
  String _roleSearchQuery = '';
  bool _hideArchivedGroups = true;

  List<Group> get _filteredGroups {
    Iterable<Group> result = groups;
    if (_hideArchivedGroups) {
      result = result.where((g) => !(g.isArchived ?? false));
    }
    if (_groupSearchQuery.isNotEmpty) {
      final query = _groupSearchQuery.toLowerCase();
      result = result.where((g) => g.name.toLowerCase().contains(query));
    }
    return result.toList();
  }

  List<Role> get _filteredApplicationRoles {
    if (_roleSearchQuery.isEmpty) return applicationRoles;
    final query = _roleSearchQuery.toLowerCase();
    return applicationRoles.where((r) => r.name.toLowerCase().contains(query)).toList();
  }

  @override
  void initState() {
    super.initState();
    loadGroupsAndUser();
    initializeAuthAndHiOrg();
  }

  Future<void> initializeAuthAndHiOrg() async {
    await loadAuthProvider();
    await loadHiOrgGroups();
  }

  Future<void> loadAuthProvider() async {
    final provider = await SecureStore.read(key: "authProviderId");
    setState(() {
      authProviderId = provider;
    });
  }

  Future<void> loadHiOrgGroups() async {
    if (authProviderId != 'hiorg') return;

    setState(() {
      isLoadingHiOrgGroups = true;
    });

    try {
      final groups = await permissionAndGroupHandler.getHiOrgGroups();
      setState(() {
        hiOrgGroups = groups;
      });
    } finally {
      setState(() {
        isLoadingHiOrgGroups = false;
      });
    }
  }

  Future<void> saveHiOrgGroups() async {
    setState(() {
      isSavingHiOrgGroups = true;
    });

    try {
      final success = await permissionAndGroupHandler.postHiOrgGroups(hiOrgGroups);
      if (mounted) {
        if (success) {
          InfoNotification(
            AppLocalizations.of(context)!.savedHiOrgDataSuccessfully,
          ).show(context);
        } else {
          ErrorNotification(
            AppLocalizations.of(context)!.errorSavingHiOrgData,
          ).show(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ErrorNotification(
          AppLocalizations.of(context)!.errorSavingHiOrgData,
        ).show(context);
      }
    } finally {
      setState(() {
        isSavingHiOrgGroups = false;
      });
    }
  }

  Future<void> loadGroupsAndUser() async {
    setState(() {
      isLoading = true;
    });

    try {
      groups = await permissionAndGroupHandler.getGroups(isStillNeeded: () => mounted);
      applicationRoles = await permissionAndGroupHandler.getRolesForApplication(isStillNeeded: () => mounted);
    } on OpenIdException catch(_) {
      if (!mounted) return;
    } on RequestCancelledException {
      // Ignored on purpose.
    } catch(e) {
      if (!mounted) return;
      AppLogger.e("Error loading groups and users: $e");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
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
    groupSearchController.dispose();
    roleSearchController.dispose();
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
    if (!mounted) return;
    await openRoleSelectionDialogForGroup(context, permissionAndGroupHandler, groupId);
  }

  void openUserSelectionDialog(String groupId) async {
    if (!mounted) return;
    await openUserSelectionDialogForGroup(context, permissionAndGroupHandler, groupId);
  }

  void openVehicleManagementDialog(String groupId, BuildContext context) async {
    if (!mounted) return;
    await openVehicleManagementDialogForGroup(context, groupId);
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

  Widget _buildSearchField({
    required TextEditingController controller,
    required String label,
    required ValueChanged<String> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.search),
          border: const OutlineInputBorder(),
          isDense: true,
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
        ),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildEntityGrid<T>({
    required List<T> items,
    required Widget Function(T item) itemBuilder,
    required Widget createRow,
  }) {
    const spacing = 12.0;
    const minTileWidth = 280.0;
    const maxColumns = 3;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final columns = (((maxWidth + spacing) / (minTileWidth + spacing)).floor()).clamp(1, maxColumns);
        final tileWidth = columns == 1 ? maxWidth : (maxWidth - spacing * (columns - 1)) / columns;
        final hasItems = items.isNotEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasItems)
              Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final item in items) SizedBox(width: tileWidth, child: itemBuilder(item)),
                ],
              ),
            if (hasItems) const SizedBox(height: spacing * 3),
            createRow,
          ],
        );
      },
    );
  }

  Widget _buildGroupsTab(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).viewPadding.bottom + 100,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.configureGroupsAndRolesGroupHeader,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              RoleWidget(
                  requiredPermission: [Permission.editHierarchy],
                  blockContent: true,
                  allPermissionsRequired: true,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.push(context,
                          MaterialPageRoute(builder: (context) => ConfigureGroupHirarchiePage(groups: groups,)));
                    },
                    label: Text(AppLocalizations.of(context)!.groupsHirarchieButton),
                    icon: const Icon(Icons.account_tree_rounded),
                  ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(
              AppLocalizations.of(context)!.hideArchivedGroupsLabel,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            value: _hideArchivedGroups,
            onChanged: (value) => setState(() => _hideArchivedGroups = value),
          ),
          if (groups.length > 5)
            _buildSearchField(
              controller: groupSearchController,
              label: AppLocalizations.of(context)!.search,
              onChanged: (value) => setState(() => _groupSearchQuery = value),
            ),
          _buildEntityGrid<Group>(
            items: _filteredGroups,
            createRow: RoleWidget(
                requiredPermission: [Permission.createGroup],
                blockContent: true,
                onlyApplicationPermissions: true,
                child: Row(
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
              ),
              itemBuilder: (group) {
                return _EntityListCard(
                  leadingIcon: Icons.groups_rounded,
                  name: group.name,
                  isArchived: group.isArchived!,
                  tags: [
                    if (group.isArchived!) StatusTag(AppLocalizations.of(context)!.groupIsArchived, muted: true),
                  ],
                  deleteAction: group.isArchived!
                      ? null
                      : RoleWidget(
                          requiredPermission: [Permission.deleteGroup, Permission.manageGroup],
                          blockContent: true,
                          allPermissionsRequired: true,
                          child: CardActionButton(
                            icon: Icons.delete,
                            tooltip: AppLocalizations.of(context)!.deleteButton,
                            danger: true,
                            onPressed: () async {
                              final success = await ArchiveGroupDialog.confirmAndArchiveGroup(
                                  context: context,
                                  handler: permissionAndGroupHandler,
                                  groupId: group.id,
                                  title: AppLocalizations.of(context)!.archiveGroupConfirmationTitle,
                                  content: AppLocalizations.of(context)!.archiveGroupConfirmationContent(contactForMessage()));

                              if (!success || !mounted) return;

                              setState(() {
                                final idx = groups.indexWhere((g) => g.id == group.id);
                                if (idx == -1) return;
                                groups.removeAt(idx);
                              });
                            },
                          ),
                        ),
                  actions: [
                    CardActionButton(
                      icon: Icons.person_add,
                      tooltip: AppLocalizations.of(context)!.configureGroupsAndRolesAddMember,
                      onPressed: group.isArchived! ? null : () => openUserSelectionDialog(group.id),
                    ),
                    CardActionButton(
                      icon: Icons.admin_panel_settings,
                      tooltip: AppLocalizations.of(context)!.configureGroupsAndRolesEditRoles,
                      onPressed: group.isArchived! ? null : () => openRoleSelectionDialog(group.id, context),
                    ),
                    RoleWidget(
                      requiredPermission: [Permission.manageVehicles],
                      blockContent: true,
                      allPermissionsRequired: true,
                      child: CardActionButton(
                        icon: Icons.directions_car,
                        tooltip: AppLocalizations.of(context)!.vehicleManagementButton,
                        onPressed: group.isArchived! ? null : () => openVehicleManagementDialog(group.id, context),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildRolesTab(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).viewPadding.bottom + 100,
      ),
      child: RoleWidget(
          requiredPermission: [Permission.createRole],
          blockContent: true,
          allPermissionsRequired: true,
          onlyApplicationPermissions: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              if (applicationRoles.length > 5)
                _buildSearchField(
                  controller: roleSearchController,
                  label: AppLocalizations.of(context)!.search,
                  onChanged: (value) => setState(() => _roleSearchQuery = value),
                ),
              _buildEntityGrid<Role>(
                  items: _filteredApplicationRoles,
                  createRow: RoleWidget(
                    requiredPermission: [Permission.createRole],
                    onlyApplicationPermissions: true,
                    blockContent: true,
                    child: Row(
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
                  ),
                  itemBuilder: (role) {
                    return _EntityListCard(
                      leadingIcon: Icons.badge_rounded,
                      name: role.name,
                      deleteAction: role.name == "Default_ApplicationRole"
                          ? null
                          : RoleWidget(
                              requiredPermission: [Permission.deleteRole],
                              blockContent: true,
                              allPermissionsRequired: true,
                              onlyApplicationPermissions: true,
                              child: CardActionButton(
                                icon: Icons.delete,
                                tooltip: AppLocalizations.of(context)!.deleteButton,
                                danger: true,
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (_) => BaseConfirmationDialog(
                                      title: AppLocalizations.of(context)!.deleteRoleFromGroupTitle,
                                      content: AppLocalizations.of(context)!.deleteRoleFromGroupContent,
                                      confirmText: AppLocalizations.of(context)!.yesOption,
                                      cancelText: AppLocalizations.of(context)!.cancel,
                                      onConfirm: () async {
                                        final success = await permissionAndGroupHandler.removeRoleFromSystem(context, role.id);
                                        Navigator.of(context).pop();
                                        if (success) {
                                          setState(() {
                                            applicationRoles.removeWhere((r) => r.id == role.id);
                                          });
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
                      actions: [
                        CardActionButton(
                          icon: Icons.person_add,
                          tooltip: AppLocalizations.of(context)!.configureGroupsAndRolesAddMember,
                          onPressed: () => openApplicationRoleUserSelectionDialog(role.id, context),
                        ),
                        CardActionButton(
                          icon: Icons.security,
                          tooltip: AppLocalizations.of(context)!.configureGroupsAndRolesEditRoles,
                          onPressed: () => openApplicationPermissionSelectionDialog(role.id, context),
                        ),
                      ],
                    );
                  },
                ),
            ],
          )
      ),
    );
  }

  Widget _buildHiOrgTab(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).viewPadding.bottom + 100,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RoleWidget(
              requiredPermission: [Permission.manageGroup],
              blockContent: true,
              allPermissionsRequired: true,
              onlyApplicationPermissions: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.hiOrgConfigTitle,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      InfoIconButton(
                        dialogTitle: AppLocalizations.of(context)!.hiOrgConfigTitle,
                        dialogContent: AppLocalizations.of(context)!.hiOrgConfigInfo,
                        confirmText: AppLocalizations.of(context)!.okOption,
                        link: 'https://info.hiorg-server.de/2020/02/schon-gewusst-sichtbarkeit-bei-eingeschraenkten-gruppen/',
                        linkText: AppLocalizations.of(context)!.hiOrgConfigInfoLinkText,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  isLoadingHiOrgGroups
                      ? const Center(child: CircularProgressIndicator())
                      : hiOrgGroups.isEmpty
                      ? Center(
                    child: Text(
                      AppLocalizations.of(context)!.noHiOrgDataAvailable,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                      : Column(
                    children: [
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: hiOrgGroups.length,
                        itemBuilder: (context, index) {
                          final group = hiOrgGroups[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                                    child: Text(
                                      group.name,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  SwitchListTile(
                                    title: Text(
                                      AppLocalizations.of(context)!.hiOrgCannotSeeOtherGroupsLabel,
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                    subtitle: Text(
                                      group.cannotSeeOtherGroups
                                          ? AppLocalizations.of(context)!.hiOrgCannotSeeOtherGroups
                                          : AppLocalizations.of(context)!.hiOrgCanSeeOtherGroups,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    value: group.cannotSeeOtherGroups,
                                    onChanged: (value) {
                                      setState(() {
                                        hiOrgGroups[index].cannotSeeOtherGroups = value;
                                      });
                                    },
                                  ),
                                  SwitchListTile(
                                    title: Text(
                                      AppLocalizations.of(context)!.hiOrgCannotSeeOtherGroupsEvenWithAdvancedPermissionsLabel,
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                    subtitle: Text(
                                      group.cannotSeeOtherGroupsEvenWithAdvancedPermissions
                                          ? AppLocalizations.of(context)!.hiOrgCannotSeeOtherGroupsEvenWithAdvancedPermissions
                                          : AppLocalizations.of(context)!.hiOrgCanSeeOtherGroupsEvenWithAdvancedPermissions,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    value: group.cannotSeeOtherGroupsEvenWithAdvancedPermissions,
                                    onChanged: (value) {
                                      setState(() {
                                        hiOrgGroups[index].cannotSeeOtherGroupsEvenWithAdvancedPermissions = value;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isSavingHiOrgGroups ? null : saveHiOrgGroups,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          child: isSavingHiOrgGroups
                              ? const SizedBox(
                            height: 10,
                            width: 10,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                              : Text(AppLocalizations.of(context)!.saveButton),
                        ),
                      ),
                    ],
                  ),
                ],
              )
          ),
          if (!kIsWeb)...[
            RoleWidget(
                requiredPermission: [Permission.manageGroup],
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
                            'HiOrg neu konfigurieren',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        InfoIconButton(
                          dialogTitle: AppLocalizations.of(context)!.hiOrgReconfigureTitle,
                          dialogContent: AppLocalizations.of(context)!.hiOrgReconfigureContent,
                          confirmText: AppLocalizations.of(context)!.okOption,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => BaseConfirmationDialog(
                              title: AppLocalizations.of(context)!.hiOrgReconfigureTitle,
                              content: AppLocalizations.of(context)!.hiOrgReconfigureContentButton,
                              confirmText: AppLocalizations.of(context)!.hiOrgReconfigureAcceptButton,
                              cancelText: AppLocalizations.of(context)!.cancel,
                              onConfirm: () async {
                                Navigator.of(context).pop();
                                try {
                                  final ok = await AuthenticatorOpenID().runHiOrgReconnectFromSettings(context);
                                  if (!ok || !context.mounted) return;

                                  if (!context.mounted) return;
                                  await AuthenticatorOpenID().logout(context);
                                } catch (e) {
                                  if (!context.mounted) return;
                                  ErrorNotification(
                                    AppLocalizations.of(context)!.hiOrgReconfigurationFailed,
                                    Icons.error_outline,
                                  ).show(context);
                                }
                              },
                              onCancel: () => Navigator.of(context).pop(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[900],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Jetzt neu konfigurieren'),
                      ),
                    ),
                  ],
                )
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showHiOrgTab = authProviderId == 'hiorg';
    final tabs = <Tab>[
      Tab(text: AppLocalizations.of(context)!.configureGroupsAndRolesGroupHeader),
      Tab(text: AppLocalizations.of(context)!.applicationRolesTitle),
      if (showHiOrgTab) Tab(text: AppLocalizations.of(context)!.hiOrgConfigTitle),
    ];

    return RoleWidget(
        requiredPermission: [Permission.createRole, Permission.manageGroup, Permission.createGroup],
        allPermissionsRequired: false,
        child: DefaultTabController(
          length: tabs.length,
          child: Scaffold(
            extendBody: true,
            appBar: AppBar(
              title: Text(
                AppLocalizations.of(context)!.profileConfigureGroupsAndRolesButton,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              actions: [
                RoleWidget(
                  requiredPermission: [Permission.systemExport],
                  blockContent: true,
                  child: IconButton(
                    icon: const Icon(Icons.storage),
                    tooltip: 'System Export/Import',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const SystemExportPage()),
                      );
                    },
                  ),
                ),
              ],
              bottom: isLoading
                  ? null
                  : TabBar(
                      isScrollable: tabs.length > 2,
                      tabs: tabs,
                    ),
            ),
            body: isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    children: [
                      _buildGroupsTab(context),
                      _buildRolesTab(context),
                      if (showHiOrgTab) _buildHiOrgTab(context),
                    ],
                  ),
            bottomNavigationBar: const NavBar(),
          ),
        ),
    );
  }

}

class _EntityListCard extends StatelessWidget {
  final IconData leadingIcon;
  final String name;
  final bool isArchived;
  final List<Widget> tags;
  final Widget? deleteAction;
  final List<Widget> actions;

  const _EntityListCard({
    required this.leadingIcon,
    required this.name,
    this.isArchived = false,
    this.tags = const [],
    this.deleteAction,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedTextColor = theme.colorScheme.onSurface.withValues(alpha: 0.55);

    return Card(
      elevation: 1.5,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EntityIconBadge(icon: leadingIcon, muted: isArchived),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isArchived ? mutedTextColor : null,
                            ),
                          ),
                        ),
                      ),
                      for (final tag in tags) ...[
                        const SizedBox(width: 6),
                        tag,
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 40,
                    child: actions.isEmpty && deleteAction == null
                        ? null
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(mainAxisSize: MainAxisSize.min, children: actions),
                              ?deleteAction,
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

