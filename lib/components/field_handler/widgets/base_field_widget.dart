import 'package:app/components/category_handler/category.dart';
import 'package:flutter/cupertino.dart';

abstract class BaseFieldWidget {
  Category category;
  String id;
  String name;
  bool mandatory;
  bool deactivateMandatory;

  BaseFieldWidget({
    required this.category,
    required this.id,
    required this.name,
    required this.mandatory,
    required this.deactivateMandatory,
  });

  Widget buildFieldWidget(BuildContext context);
}
