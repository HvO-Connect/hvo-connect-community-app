class HiOrgGroup {
  final String name;
  bool cannotSeeOtherGroups;
  bool cannotSeeOtherGroupsEvenWithAdvancedPermissions;

  HiOrgGroup({
    required this.name,
    required this.cannotSeeOtherGroups,
    required this.cannotSeeOtherGroupsEvenWithAdvancedPermissions,
  });

  factory HiOrgGroup.fromJson(Map<String, dynamic> json) {
    return HiOrgGroup(
      name: json['name'] as String,
      cannotSeeOtherGroups: json['cannotSeeOtherGroups'] as bool,
      cannotSeeOtherGroupsEvenWithAdvancedPermissions: json['cannotSeeOtherGroupsEvenWithAdvancedPermissions'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'cannotSeeOtherGroups': cannotSeeOtherGroups,
      'cannotSeeOtherGroupsEvenWithAdvancedPermissions': cannotSeeOtherGroupsEvenWithAdvancedPermissions,
    };
  }
}