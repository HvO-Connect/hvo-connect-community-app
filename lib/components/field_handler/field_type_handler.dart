import 'package:app/components/field_handler/fields/checkbox_field.dart';
import 'package:app/components/field_handler/fields/measurements_field.dart';
import 'package:app/components/field_handler/fields/multiple_select.dart';
import 'package:app/components/field_handler/fields/multiple_user_select.dart';
import 'package:app/components/field_handler/fields/personal_data_field.dart';
import 'package:app/components/field_handler/fields/process_number_field.dart';
//import 'package:app/components/field_handler/fields/signature_field.dart';
import 'package:app/components/field_handler/fields/single_user_select.dart';
import 'package:app/components/field_handler/fields/time_field.dart';
import 'package:app/components/field_handler/fields/timestamp_field.dart';
import 'package:app/components/field_handler/fields/yes_no_field.dart';
import 'package:flutter/material.dart';
import 'package:app/components/field_handler/fields/date_field.dart';
import 'package:app/components/field_handler/fields/single_select.dart';
import 'package:app/components/field_handler/fields/text_field.dart';
import 'package:app/components/field_handler/fields/adress_field.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

List<Map<String, dynamic>> fieldDefinitions(BuildContext context) {
  return [
    {
      'icon': Icons.text_fields,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.textFieldLabel,
      'creator': () =>
          TextFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.radio_button_checked,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.singleSelectFieldLabel,
      'creator': () =>
          SingleSelectFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.checklist,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.multiSelectFieldLabel,
      'creator': () =>
          MultipleSelectFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.check,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.yesNoFieldLabel,
      'creator': () =>
          YesNoFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}', yesLabel: AppLocalizations.of(context)!.yesOption,
            noLabel: AppLocalizations.of(context)!.noOption)
    },
    {
      'icon': Icons.check_box_outlined,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.checkboxFieldLabel,
      'creator': () =>
          CheckboxFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.location_city,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.addressFieldLabel,
      'creator': () =>
          AddressFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.numbers,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.processNumberFieldLabel,
      'creator': () =>
          ProcessNumberFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.person_pin_outlined,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.personalDataFieldLabel,
      'creator': () =>
          PersonalDataFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.person,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.singleUserSelectFieldLabel,
      'creator': () =>
          SingleUserSelectFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.supervised_user_circle,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.multipleUserSelectFieldLabel,
      'creator': () =>
          MultipleUserSelectFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.access_time_outlined,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.timeFieldLabel,
      'creator': () =>
          TimeFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.timer,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.timestampFieldLabel,
      'creator': () =>
          TimestampFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.date_range_outlined,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.dateFieldLabel,
      'creator': () =>
          DateFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.science,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.measurementsFieldLabel,
      'creator': () =>
          MeasurementFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    /*
    {
      'icon': Icons.approval,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.signatureFieldLabel,
      'creator': () =>
          SignatureFieldTemplate(name: '', id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
     */
  ];
}

List<Widget> getFieldTypeTiles({
  required BuildContext context,
  required Function(dynamic field) onFieldCreated,
  required Future<void> Function() updateOperations,
}) {
  return fieldDefinitions(context).map((field) {
    return ListTile(
      leading: Icon(field['icon'], color: field['color']),
      title: Text(field['label']),
      onTap: () async {
        final fieldInstance = field['creator']();
        onFieldCreated(fieldInstance);
        await updateOperations();
        Navigator.pop(context);
      },
    );
  }).toList();
}
