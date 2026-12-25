import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/time/local_date_time.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';

import '../widgets/readable_field_widget.dart';

class TimestampFieldTemplate extends TemplateField {
  TimestampFieldTemplate({
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
  }) : super(type: 'Timestamp');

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
          AppLocalizations.of(context)!.protocolTemplateFieldTimestampInfo,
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

class TimestampFieldFillable extends FillableFieldWidget {
  String value;

  TimestampFieldFillable({
    required super.category,
    required super.id,
    required super.name,
    required super.mandatory,
    required super.ableToDeactivateMandatory,
    super.deactivateMandatory,
    super.mandatoryDeactivatedByRuleset,
    required this.value,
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
                Flexible(
                  child: Text(
                    value.isEmpty
                        ? AppLocalizations.of(context)!.protocolFillableFieldTimestampPlaceholder
                        : LocalDateTimeCodec.displayDateTime(value, seconds: true),
                    style: Theme.of(context).textTheme.bodyLarge,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                ElevatedButton(
                  onPressed: () {
                    final now = LocalDateTimeCodec.encodeDateTime(DateTime.now());
                    setState(() {
                      value = now;
                      onValueChange!(value);
                    });
                  },
                  child: Text(AppLocalizations.of(context)!.protocolFillableFieldTimestampSetButton),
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


class TimestampFieldReadable extends ReadableFieldWidget {
  final String value;

  TimestampFieldReadable({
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

    final fieldContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                value.isEmpty
                    ? AppLocalizations.of(context)!.protocolFillableFieldTimestampPlaceholder
                    : LocalDateTimeCodec.displayDateTime(value, seconds: true),
                style: Theme.of(context).textTheme.bodyMedium,
                softWrap: true,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}

