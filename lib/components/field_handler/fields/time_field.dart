import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:intl/intl.dart';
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

  String parseTime(String value) {
    if (value.contains('T')) {
      return value;
    } else {
      final now = DateTime.now();
      return '${now.toIso8601String().split('T').first}T$value';
    }
  }

  @override
  Widget buildFieldWidget(BuildContext context, [Function(String)? onValueChange]) {
    final DateFormat readableDateFormat = DateFormat('HH:mm');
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
                      :  readableDateFormat.format(DateTime.parse(parseTime(value))),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.normal,),
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                ),
                ),
                const SizedBox(width: 6),
                ElevatedButton(
                  onPressed: () async {
                    final timeOfDay = await showTimePicker(
                      context: context,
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
                      ).toIso8601String();

                      setState(() {
                        value = selectedTime;
                        onValueChange!(selectedTime.split('T').last);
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
    required this.value,
  });

  String formatTime(String value) {
    try {
      if (value.isNotEmpty) {
        DateTime dateTime = DateTime.parse("1970-01-01T$value");
        DateFormat formatter = DateFormat('HH:mm');
        return formatter.format(dateTime);
      }
      return "";
    } catch (e) {
      return "";
    }
  }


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

