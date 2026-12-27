class TemplateInfo {
  final String id;
  final String? name;
  TemplateInfo({required this.id, this.name});

  factory TemplateInfo.fromTemplateOwner(Map<String, dynamic> j) {
    final id = j['id'] as String? ?? '';
    final name = j['name'] as String? ?? '';
    return TemplateInfo(id: id, name: name);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is TemplateInfo && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
