import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';

import '../widgets/readable_field_widget.dart';

class CheckboxFieldTemplate extends TemplateField {

  CheckboxFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
  }) : super(type: 'Checkbox');

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Name': name,
      'Type': type,
      'Mandatory': mandatory,
      'AbleToDeactivateMandatory': ableToDeactivateMandatory,
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setState) {

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.protocolTemplateFieldCheckboxInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.blueGrey,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }
}

class CheckboxFieldFillable extends FillableFieldWidget {
  String value;

  CheckboxFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    this.value = '',
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'Value': value.isNotEmpty ? [value] : [],
      'DeactivateMandatory': deactivateMandatory,
    };
  }

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    return StatefulBuilder(
      builder: (context, setState) {
        final bool isChecked = value == 'true';

        final fieldContent = Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Checkbox(
              value: isChecked,
              onChanged: (checked) {
                setState(() {
                  value = checked == true ? 'true' : '';
                  onValueChange!(value);
                });
              },
            ),
          ],
        );

        return buildBaseFieldWidget(context, fieldContent);
      },
    );
  }
}

class CheckboxFieldReadable extends ReadableFieldWidget {
  final String value;

  CheckboxFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required this.value,
  });

  @override
  Widget buildFieldWidget(BuildContext context) {
    final bool isChecked = value == 'true';

    final fieldContent = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          isChecked ? Icons.check_box : Icons.check_box_outline_blank,
          color: isChecked ? Colors.green : Colors.grey,
        ),
      ],
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}

