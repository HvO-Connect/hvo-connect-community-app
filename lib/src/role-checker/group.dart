class Group {
  final String name;
  final String id;

  Group({required this.name, required this.id});

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      name: json['name'] as String,
      id: json['id'] as String,
    );
  }
}
