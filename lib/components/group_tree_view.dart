import 'package:animated_tree_view/animated_tree_view.dart';

import '../src/role-checker/group.dart';

class GroupNodeData {
  final String id;
  final String name;
  final bool isArchived;
  final List<String> childIds;
  GroupNodeData({required this.id, required this.name, required this.isArchived, required this.childIds});
}

Map<String, GroupNodeData> buildGroupMap(List<Group> groups) {
  return {
    for (final g in groups)
      g.id: GroupNodeData(
        id: g.id,
        name: g.name,
        isArchived: g.isArchived ?? false,
        childIds: g.childIds,
      )
  };
}

Set<String> findRootGroups(Map<String, GroupNodeData> map) {
  final childs = map.values.expand((g) => g.childIds).toSet();
  return map.keys.where((id) => !childs.contains(id)).toSet();
}

// Builds the group tree and skips cycles.
TreeNode<GroupNodeData> buildTreeFromRoots(
    List<GroupNodeData> roots,
    Map<String, GroupNodeData> map,
    ) {
  final root = TreeNode<GroupNodeData>.root();
  final visited = <String>{};

  TreeNode<GroupNodeData> build(GroupNodeData data) {
    if (visited.contains(data.id)) {
      return TreeNode(key: data.id, data: data);
    }
    visited.add(data.id);
    final node = TreeNode<GroupNodeData>(key: data.id, data: data);
    for (final cid in data.childIds) {
      final child = map[cid];
      if (child != null) {
        node.add(build(child));
      }
    }
    return node;
  }

  for (final r in roots) {
    root.add(build(r));
  }
  return root;
}
