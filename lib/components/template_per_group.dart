import 'package:app/components/template_info.dart';

class TemplatesForGroup {
  final List<TemplateInfo> view;
  final List<TemplateInfo> evaluate;

  TemplatesForGroup({required this.view, required this.evaluate});

  factory TemplatesForGroup.fromJson(Map<String, dynamic> j) {
    final view = (j['view'] as List<dynamic>? ?? const [])
        .map((e) => TemplateInfo.fromTemplateOwner(e as Map<String, dynamic>))
        .toList();

    final eval = (j['evaluate'] as List<dynamic>? ?? const [])
        .map((e) => TemplateInfo.fromTemplateOwner(e as Map<String, dynamic>))
        .toList();

    return TemplatesForGroup(view: view, evaluate: eval);
  }
}
