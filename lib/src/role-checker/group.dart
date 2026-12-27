class Group {
  final String name;
  final String id;
  final bool? isArchived;
  final List<ParentLinkDTO>? parents;
  final List<ChildLinkDTO> children;

  Group({
    required this.name,
    required this.id,
    bool? isArchived,
    List<ParentLinkDTO>? parents,
    List<ChildLinkDTO>? children,
  })  : isArchived = isArchived ?? false,
        parents = parents ?? [],
        children = children ?? [];

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      name: json['name'] as String,
      id: json['id'] as String,
      isArchived: json['isArchived'] as bool,
      parents: (json['parents'] as List? ?? [])
          .map((e) => ParentLinkDTO.fromJson(e as Map<String, dynamic>))
          .toList(),
      children: (json['children'] as List? ?? [])
          .map((e) => ChildLinkDTO.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
  List<String> get childIds => children.map((c) => c.childId).toList();
}

class ChildLinkDTO {
  final String childId;
  final List<String> allowedTemplateIdsToEvaluate;
  final List<String> allowedTemplateIdsToView;

  ChildLinkDTO({
    required this.childId,
    required this.allowedTemplateIdsToEvaluate,
    required this.allowedTemplateIdsToView,
  });

  factory ChildLinkDTO.fromJson(Map<String, dynamic> j) => ChildLinkDTO(
    childId: j['childId'] as String,
    allowedTemplateIdsToEvaluate: (j['allowedTemplateIdsToEvaluate'] as List? ?? [])
        .map((e) => e.toString()).toList(),
    allowedTemplateIdsToView: (j['allowedTemplateIdsToView'] as List? ?? [])
        .map((e) => e.toString()).toList(),
  );
}

class ParentLinkDTO {
  final String parentId;
  final List<String> allowedTemplateIdsToEvaluate;
  final List<String> allowedTemplateIdsToView;

  ParentLinkDTO({
    required this.parentId,
    required this.allowedTemplateIdsToEvaluate,
    required this.allowedTemplateIdsToView,
  });

  factory ParentLinkDTO.fromJson(Map<String, dynamic> j) => ParentLinkDTO(
    parentId: j['parentId'] as String,
    allowedTemplateIdsToEvaluate: (j['allowedTemplateIdsToEvaluate'] as List? ?? [])
        .map((e) => e.toString()).toList(),
    allowedTemplateIdsToView: (j['allowedTemplateIdsToView'] as List? ?? [])
        .map((e) => e.toString()).toList(),
  );
}