import 'package:app/components/category_handler/category.dart';
import 'package:app/components/field_handler/parser/category_field_parser.dart';
import 'package:app/components/field_handler/parser/readable_field_parser.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';

class CategoryFieldBuilder {
  final List<dynamic> protocolElements;
  final List<dynamic> templateElements;

  CategoryFieldBuilder({
    required this.protocolElements,
    required this.templateElements,
  });

  List<ReadableFieldWidget> buildReadableFields(Category category){
    return FieldReadableParser.parseReadableFieldsFromDynamic(
        protocolElements, templateElements, category);
  }

  List<FillableFieldWidget> buildFields(String templateId, String groupId, Category category) {
    return FieldFillableParser.parseFieldsFromDynamic(
        templateId, groupId, protocolElements, templateElements, category);
  }
}