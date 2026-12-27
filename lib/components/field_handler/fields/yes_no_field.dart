import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';

class YesNoFieldTemplate extends TemplateField {
  final String? yesLabel;
  final String? noLabel;
  List<String> options;

  YesNoFieldTemplate({
    this.noLabel,
    this.yesLabel,
    required super.name,
    required super.id,
    super.mandatory,
    super.ableToDeactivateMandatory,
    this.options = const [],
  }) : super(type: 'YesNo');

  @override
  Map<String, dynamic> toJson() {

    final List<String> optionStrings = [];

    if (yesLabel != null) {
      final yesOptionMap = {
        "Name": yesLabel,
        "Type": "true",
      };
      optionStrings.add(jsonEncode(yesOptionMap));
    }

    if (noLabel != null) {
      final noOptionMap = {
        "Name": noLabel,
        "Type": "false",
      };
      optionStrings.add(jsonEncode(noOptionMap));
    }

    return {
      'ID': id,
      'Name': name,
      'Type': type,
      'Mandatory': mandatory,
      'AbleToDeactivateMandatory': ableToDeactivateMandatory,
      'Options': optionStrings,
    };
  }

  @override
  Widget buildExtraFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.protocolTemplateFieldYesNoInfo,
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

class YesNoFieldFillable extends FillableFieldWidget {
  String value;

  YesNoFieldFillable({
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
  Widget buildFieldWidget(
      BuildContext context, [Function(String)? onValueChange]) {
    final fieldContent = StatefulBuilder(
      builder: (context, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Radio<String>(
                  value: 'true',
                  // ignore: deprecated_member_use
                  groupValue: value,
                  // ignore: deprecated_member_use
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        value = newValue;
                        onValueChange!(value);
                      });
                    }
                  },
                ),
                Text(AppLocalizations.of(context)!.yesOption),
                const SizedBox(width: 16),

                Radio<String>(
                  value: 'false',
                  // ignore: deprecated_member_use
                  groupValue: value,
                  // ignore: deprecated_member_use
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        value = newValue;
                        onValueChange!(value);
                      });
                    }
                  },
                ),
                Text(AppLocalizations.of(context)!.noOption),
              ],
            ),
          ],
        );
      },
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}


class YesNoFieldReadable extends ReadableFieldWidget {
  final String value;

  YesNoFieldReadable({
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
          children: [
            Text(
              value == 'true'
                  ? AppLocalizations.of(context)!.yesOption
                  : value == 'false' ? AppLocalizations.of(context)!.noOption : '',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ],
    );

    return buildBaseFieldWidget(context, fieldContent);
  }
}


