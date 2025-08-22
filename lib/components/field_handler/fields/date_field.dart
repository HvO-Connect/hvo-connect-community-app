import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:intl/intl.dart';

import '../widgets/readable_field_widget.dart';

class DateFieldTemplate extends TemplateField {
  DateFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
  }) : super(type: 'Date');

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.protocolTemplateFieldDateInfo,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.blueGrey,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}


class DateFieldFillable extends FillableFieldWidget {
  String value;

  DateFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    this.value = "",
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
    final DateFormat readableDateFormat = DateFormat('yyyy-MM-dd');

    final fieldContent = StatefulBuilder(
      builder: (context, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    value.isEmpty
                        ? AppLocalizations.of(context)!.protocolFillableFieldDatePlaceholder
                        : readableDateFormat.format(DateTime.parse(value)),
                    style: Theme.of(context).textTheme.bodyLarge,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                  ),
                ),
                const SizedBox(width: 6),
                ElevatedButton(
                  onPressed: () async {
                    final selectedDate = await showDatePicker(
                      context: context,
                      initialDate: value.isNotEmpty
                          ? DateTime.parse(value)
                          : DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );

                    if (selectedDate != null) {
                      setState(() {
                        value = selectedDate.toIso8601String().split('T').first;
                        onValueChange!(value);
                      });
                    }
                  },
                  child: Text(AppLocalizations.of(context)!.protocolFillableFieldDateSetButton),
                ),
              ],
            ),
          ],
        );
      },
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}


class DateFieldReadable extends ReadableFieldWidget {
  final String value;

  DateFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required this.value,
  });

  @override
  Widget buildFieldWidget(BuildContext context) {
    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}
