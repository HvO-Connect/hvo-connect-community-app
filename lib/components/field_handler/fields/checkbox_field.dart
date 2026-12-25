import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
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
    super.mandatoryDeactivatedByRuleset,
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

        final fieldContent = _BigCheckbox(
          value: isChecked,
          onTap: () {
            setState(() {
              value = isChecked ? '' : 'true';
              onValueChange!(value);
            });
          },
        );

        return buildBaseFieldWidget(context, fieldContent);
      },
    );
  }
}

class _BigCheckbox extends StatelessWidget {
  final bool value;
  final VoidCallback? onTap;

  const _BigCheckbox({required this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 150);
    final color = value ? Colors.blueGrey : Colors.grey;

    return Semantics(
      checked: value,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: duration,
          width: double.infinity,
          height: 60,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            border: Border.all(color: color, width: 2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: AnimatedSwitcher(
            duration: duration,
            transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
            child: value
                ? const Icon(Icons.check_rounded, key: ValueKey(true), size: 40, color: Colors.blueGrey)
                : Container(
                    key: const ValueKey(false),
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey, width: 2),
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
          ),
        ),
      ),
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
    required super.mandatoryDeactivatedByRuleset,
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

