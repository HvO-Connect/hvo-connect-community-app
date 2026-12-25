import 'package:flutter/material.dart';
import 'package:app/components/app_time_picker.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';

class TimeFieldTemplate extends TemplateField {
  TimeFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
  }) : super(type: 'Time');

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
          AppLocalizations.of(context)!.protocolTemplateFieldTimeInfo,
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

class TimeFieldFillable extends FillableFieldWidget {
  String value;

  TimeFieldFillable({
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
    return StatefulBuilder(
      builder: (context, setState) {
        final fieldContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                  value.isEmpty
                      ? AppLocalizations.of(context)!.protocolFillableFieldTimeNoSelection
                      :  LocalDateTimeCodec.displayTime(value),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.normal,),
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                ),
                ),
                const SizedBox(width: 6),
                ElevatedButton(
                  onPressed: () async {
                    final timeOfDay = await showAppTimePicker(
                      context,
                      initialTime: TimeOfDay.now(),
                    );

                    if (timeOfDay != null) {
                      final now = DateTime.now();
                      final selectedTime = DateTime(
                        now.year,
                        now.month,
                        now.day,
                        timeOfDay.hour,
                        timeOfDay.minute,
                      );

                      setState(() {
                        value = LocalDateTimeCodec.encodeDateTime(selectedTime);
                        onValueChange!(LocalDateTimeCodec.encodeTime(selectedTime));
                      });
                    }
                  },
                  style: ElevatedButton.styleFrom(
                  ),
                  child: Text(AppLocalizations.of(context)!.protocolFillableFieldTimeSetButton),
                ),
              ],
            ),
          ],
        );

        return buildBaseFieldWidget(context, fieldContent);
      },
    );
  }
}

class TimeFieldReadable extends ReadableFieldWidget {
  final String value;

  TimeFieldReadable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.deactivateMandatory,
    required super.mandatoryDeactivatedByRuleset,
    required this.value,
  });

  String formatTime(String value) => LocalDateTimeCodec.displayTime(value);


  @override
  Widget buildFieldWidget(BuildContext context) {

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              formatTime(value),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ],
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}

