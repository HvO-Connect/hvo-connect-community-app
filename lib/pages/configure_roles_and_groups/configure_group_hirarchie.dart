import 'package:animated_tree_view/tree_view/tree_node.dart';
import 'package:animated_tree_view/tree_view/tree_view.dart';
import 'package:animated_tree_view/tree_view/widgets/expansion_indicator.dart';
import 'package:animated_tree_view/tree_view/widgets/indent.dart';
import 'package:flutter/material.dart';
import '../../components/archive_group_dialog.dart';
import '../../components/entity_card_widgets.dart';
import '../../components/group_hierarchy_settings_dialog.dart';
import '../../components/group_tree_view.dart';
import '../../components/http_request.dart';
import '../../components/input_confirmation_dialog.dart';
import '../../components/notification_bar.dart';
import '../../components/permissions_and_groups.dart';
import '../../components/role_widget.dart';
import 'package:app/components/help_links.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import '../../src/role-checker/group.dart';
import '../../src/role-checker/permission_table.dart';
import '../../components/user_group_loader.dart';

import 'package:app/components/group_dialog_helper.dart';

class ConfigureGroupHirarchiePage extends StatefulWidget {
  final List<Group> groups;
  const ConfigureGroupHirarchiePage({super.key, required this.groups});

  @override
  State<ConfigureGroupHirarchiePage> createState() => _ConfigureGroupHirarchiePageState();
}

class _ConfigureGroupHirarchiePageState extends State<ConfigureGroupHirarchiePage> {
  final PermissionAndGroupHandler permissionAndGroupHandler = PermissionAndGroupHandler();
  late TreeNode<GroupNodeData> tree;
  final _createGroupNamecontroller = TextEditingController();
  bool isLoading = false;
  List<Group> groups = [];
  late Map<String, GroupNodeData> groupMap;
  late Map<String, Set<String>> parentIndex;
  late Set<String> rootIds;

  void openRoleSelectionDialog(String groupId) async {
    if (!mounted) return;
    await openRoleSelectionDialogForGroup(context, permissionAndGroupHandler, groupId);
  }

  void openUserSelectionDialog(String groupId) async {
    if (!mounted) return;
    await openUserSelectionDialogForGroup(context, permissionAndGroupHandler, groupId);
  }

  void openVehicleManagementDialog(String groupId) async {
    if (!mounted) return;
    await openVehicleManagementDialogForGroup(context, groupId);
  }

  @override
  void initState() {
    super.initState();
    loadGroups();
  }

  Future<void> loadGroups() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await permissionAndGroupHandler.getGroupsWithHierarchy(
        isStillNeeded: () => mounted,
      );
      setState(() {
        groups = response;
        groupMap  = buildGroupMap(groups);
        parentIndex = buildParentIndex(groupMap);
        rootIds = findRootGroups(groupMap);
        final roots = rootIds.map((id) => groupMap[id]!).toList();
        tree = buildTreeFromRoots(roots, groupMap);
      });
    } on RequestCancelledException {
      // Ignored on purpose.
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Adds the new group to the local tree.
  void insertGroupLocally(String parentId, Group newGroup) {
    groups.add(newGroup);

    groupMap[newGroup.id] = GroupNodeData(id: newGroup.id, name: newGroup.name, isArchived: newGroup.isArchived ?? false, childIds: []);

    parentIndex.putIfAbsent(newGroup.id, () => <String>{}).add(parentId);

    final parentNodeData = groupMap[parentId];
    if (parentNodeData != null) {
      if (!parentNodeData.childIds.contains(newGroup.id)) {
        parentNodeData.childIds.add(newGroup.id);
      }
    }

    rootIds = findRootGroups(groupMap);

    final parentTreeNode = findTreeNodeByKey(tree, parentId);
    if (parentTreeNode != null) {
      final childNode = TreeNode<GroupNodeData>(key: newGroup.id, data: groupMap[newGroup.id]);
      parentTreeNode.add(childNode);
      setState(() {

      });
    } else {
      rebuildTreeFromMap();
    }
  }

  TreeNode<GroupNodeData>? findTreeNodeByKey(TreeNode<GroupNodeData> rootNode, String key) {
    if (rootNode.key == key) return rootNode;
    for (final ch in rootNode.children.values) {
      final childNode = ch as TreeNode<GroupNodeData>;
      final found = findTreeNodeByKey(childNode, key);
      if (found != null) return found;
    }
    return null;
  }

  void rebuildTreeFromMap() {
    final roots = rootIds.map((id) => groupMap[id]!).toList();
    setState(() {
      tree = buildTreeFromRoots(roots, groupMap);
    });
  }

  Future<void> openAddChildDialog({required String parentId, required String name}) async {
    if (groups.isEmpty) {
      return;
    }

    List<Map<String, dynamic>> localGroups = [];
    try {
      localGroups = await UserGroupLoader().loadGroupsLocal();
    } catch (_) {
      localGroups = [];
    }

    await showDialog(
      context: context,
      builder: (context) {
        String? selectedExistingGroupId;
        bool isAttaching = false;

        return StatefulBuilder(
          builder: (context, setState) {
            final extraContent = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.existingGroupsTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (localGroups.isEmpty)
                  Text(AppLocalizations.of(context)!.noExistingGroupsFailureInfo, style: Theme.of(context).textTheme.bodySmall)
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: localGroups.map((g) {
                          final gid = g['id']?.toString() ?? '';
                          final gName = g['name']?.toString() ?? g['displayName']?.toString() ?? gid;
                          return RadioListTile<String>(
                            title: Text(gName),
                            value: gid,
                            // ignore: deprecated_member_use
                            groupValue: selectedExistingGroupId,
                            // ignore: deprecated_member_use
                            onChanged: (v) => setState(() => selectedExistingGroupId = v),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: (selectedExistingGroupId == null || isAttaching)
                            ? null
                            : () async {
                                setState(() {
                                  isAttaching = true;
                                });
                                try {
                                  final newGroup = await permissionAndGroupHandler.addExistingChildToExistingParentGroup(parentId, selectedExistingGroupId!);
                                  if (!mounted) return;
                                  Navigator.of(context).pop();
                                  _createGroupNamecontroller.clear();
                                  insertGroupLocally(parentId, newGroup);

                                  SuccessNotification(
                                    AppLocalizations.of(context)!.successAddingExistingGroupToAnother,
                                    Icons.check_circle_outline,
                                  ).show(context);
                                } catch (e) {
                                  if (mounted) {
                                    ErrorNotification(
                                      AppLocalizations.of(context)!.errorAddingExistingGroupToAnother,
                                      Icons.error_outline,
                                    ).show(context);
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() {
                                      isAttaching = false;
                                    });
                                  }
                                }
                              },
                        label: isAttaching
                            ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : Text(AppLocalizations.of(context)!.addExistingChildGroupToAnotherButton),
                        icon: const Icon(Icons.add_box),
                      ),
                    ),
                  ],
                ),
              ],
            );

            return InputConfirmationDialog(
              title: AppLocalizations.of(context)!.addChildGroupFirst + name,
              confirmText: AppLocalizations.of(context)!.saveNewGroupButton,
              cancelText: AppLocalizations.of(context)!.cancel,
              onConfirm: () async {
                try {
                  final value = _createGroupNamecontroller.text.trim();
                  if (value.isEmpty) return;
                  final newGroup = await permissionAndGroupHandler.createChildAndAddToExistingGroup(parentId, value);
                  if (!mounted) return;
                  Navigator.of(context).pop();
                  _createGroupNamecontroller.clear();

                  insertGroupLocally(parentId, newGroup);
                } catch (e) {
                  if (mounted) {
                    ErrorNotification(
                      AppLocalizations.of(context)!.errorAddingExistingGroupToAnother,
                      Icons.error_outline,
                    ).show(context);
                  }
                }
              },
              onCancel: () {
                Navigator.of(context).pop();
                _createGroupNamecontroller.clear();
              },
              controller: _createGroupNamecontroller,
              extraContent: extraContent,

            );
          },
        );
      },
    );
  }

  Future<void> openGroupSettings({required String currentGroupId, required String childId}) async {
    final parent = groups.firstWhere((g) => g.id == currentGroupId);

    await showDialog(
      context: context,
      builder: (_) => GroupHierarchySettingsDialog(
        parent: parent,
        currentGroupId: childId,
        allGroups: groups,
      ),
    );
  }

  Map<String, Set<String>> buildParentIndex(Map<String, GroupNodeData> map) {
    final parentsOf = <String, Set<String>>{};
    for (final g in map.values) {
      for (final cid in g.childIds) {
        parentsOf.putIfAbsent(cid, () => <String>{}).add(g.id);
      }
    }
    return parentsOf;
  }

  @override
  Widget build(BuildContext context) {
    return RoleWidget(
      requiredPermission: [
        Permission.editHierarchy
      ],
      allPermissionsRequired: true,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.groupsHirarchieButton,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : Padding(
              padding: const EdgeInsets.all(16),
              child: TreeView.simple<GroupNodeData>(
                tree: tree,
                showRootNode: false,
                shrinkWrap: true,
                indentation: const Indentation(
                  style: IndentStyle.squareJoint,
                  width: 16,
                  color: Colors.black26,
                ),
                expansionBehavior: ExpansionBehavior.snapToTop,
                expansionIndicatorBuilder: (context, node) =>
                    ChevronIndicator.rightDown(tree: node),
                builder: (context, node) {
                  final d = node.data;
                  if (d == null) return const SizedBox.shrink();
                  final currentId = d.id;
                  final parentIdFromTree = node.parent?.key;
                  final parentsFromIndex = parentIndex[currentId] ?? const <String>{};
                  final isDomainRoot = rootIds.contains(currentId);
                  final parentId = parentsFromIndex.length == 1 ? parentsFromIndex.first : parentIdFromTree;

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              EntityIconBadge(icon: Icons.groups_rounded, muted: d.isArchived),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    text: d.name,
                                    children: d.isArchived
                                        ? [
                                            TextSpan(
                                              text: ' - ${AppLocalizations.of(context)!.groupIsArchived}',
                                              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey),
                                            )
                                          ]
                                        : const [],
                                  ),
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: d.isArchived ? Colors.grey : null,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  softWrap: false,
                                ),
                              ),
                              if (!d.isArchived)
                                RoleWidget(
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
                                          groupId: d.id,
                                          title: AppLocalizations.of(context)!.archiveGroupConfirmationTitle,
                                          content: AppLocalizations.of(context)!.archiveGroupConfirmationContent(contactForMessage()));

                                      if (!success || !mounted) return;

                                      await loadGroups();
                                    },
                                  ),
                                ),
                            ],
                          ),
                          if (!d.isArchived) const SizedBox(height: 8),
                          if (!d.isArchived)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CardActionButton(
                                      icon: Icons.person_add,
                                      tooltip: AppLocalizations.of(context)!.configureGroupsAndRolesAddMember,
                                      onPressed: () => openUserSelectionDialog(d.id),
                                    ),
                                    CardActionButton(
                                      icon: Icons.admin_panel_settings,
                                      tooltip: AppLocalizations.of(context)!.configureGroupsAndRolesEditRoles,
                                      onPressed: () => openRoleSelectionDialog(d.id),
                                    ),
                                    if (!isDomainRoot)
                                      CardActionButton(
                                        icon: Icons.forward,
                                        tooltip: AppLocalizations.of(context)!.groupHierarchySettingsButton,
                                        onPressed: () => openGroupSettings(currentGroupId: parentId!, childId: d.id),
                                      ),
                                    RoleWidget(
                                      requiredPermission: [Permission.manageVehicles],
                                      blockContent: true,
                                      allPermissionsRequired: true,
                                      child: CardActionButton(
                                        icon: Icons.directions_car,
                                        tooltip: AppLocalizations.of(context)!.vehicleManagementButton,
                                        onPressed: () => openVehicleManagementDialog(d.id),
                                      ),
                                    ),
                                    RoleWidget(
                                      requiredPermission: [Permission.createGroup],
                                      blockContent: true,
                                      child: CardActionButton(
                                        icon: Icons.add_box_rounded,
                                        tooltip: AppLocalizations.of(context)!.addChildGroupFirst,
                                        onPressed: () => openAddChildDialog(parentId: d.id, name: d.name),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                 },
              ),
            ),
          ),
        ),
      ),
    );
  }
}










