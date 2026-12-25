import 'package:flutter/material.dart';
import 'package:app/components/app_time_picker.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/time/local_date_time.dart';

import '../widgets/readable_field_widget.dart';

class DateTimeFieldTemplate extends TemplateField {
  DateTimeFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
  }) : super(type: 'DateTime');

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
          AppLocalizations.of(context)!.protocolTemplateFieldDateTimeInfo,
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


class DateTimeFieldFillable extends FillableFieldWidget {
  String value;

  DateTimeFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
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
                        ? AppLocalizations.of(context)!.protocolFillableFieldDateTimePlaceholder
                        : LocalDateTimeCodec.displayDateTime(value),
                    style: Theme.of(context).textTheme.bodyLarge,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                  ),
                ),
                const SizedBox(width: 6),
                ElevatedButton(
                  onPressed: () async {
                    final initialDateTime = LocalDateTimeCodec.decodeDateTime(value) ?? DateTime.now();

                    final selectedDate = await showDatePicker(
                      context: context,
                      initialDate: initialDateTime,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );
                    if (selectedDate == null) return;

                    if (!context.mounted) return;
                    final selectedTime = await showAppTimePicker(
                      context,
                      initialTime: TimeOfDay.fromDateTime(initialDateTime),
                    );
                    if (selectedTime == null) return;

                    final combined = LocalDateTimeCodec.encodeDateTime(DateTime(
                      selectedDate.year,
                      selectedDate.month,
                      selectedDate.day,
                      selectedTime.hour,
                      selectedTime.minute,
                    ));

                    setState(() {
                      value = combined;
                      onValueChange!(value);
                    });
                  },
                  child: Text(AppLocalizations.of(context)!.protocolFillableFieldDateTimeSetButton),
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


class DateTimeFieldReadable extends ReadableFieldWidget {
  final String value;

  DateTimeFieldReadable({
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
    final displayValue = LocalDateTimeCodec.displayDateTime(value);

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          displayValue,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}
