import 'package:app/components/category_handler/category.dart';
import 'package:flutter/cupertino.dart';
import 'field_card_style.dart';

abstract class BaseFieldWidget {
  Category category;
  String id;
  String name;
  bool mandatory;
  bool deactivateMandatory;
  bool mandatoryDeactivatedByRuleset;

  BaseFieldWidget({
    required this.category,
    required this.id,
    required this.name,
    required this.mandatory,
    required this.deactivateMandatory,
    this.mandatoryDeactivatedByRuleset = false,
  });

  bool get effectiveDeactivateMandatory {
    return deactivateMandatory || mandatoryDeactivatedByRuleset;
  }

  // Status times keep some entries mandatory even while deactivated.
  Color? mandatoryStatusColor(FieldCardPalette palette) {
    if (!mandatory) return null;

    final field = category.elements.firstWhere(
      (element) => element.id == id,
      orElse: () => throw Exception("Field $id not found in category"),
    );

    if (effectiveDeactivateMandatory && field.type != 'StatusTimes') {
      return palette.deactivatedBar;
    }

    return category.isMandatoryFieldMissing(field)
        ? palette.missingBar
        : palette.filledBar;
  }

  Widget buildFieldWidget(BuildContext context);
}
