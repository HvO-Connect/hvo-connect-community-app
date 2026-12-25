import 'package:app/components/field_handler/fields/checkbox_field.dart';
import 'package:app/components/field_handler/fields/mutiple_checkbox.dart';
import 'package:app/components/field_handler/fields/odometer.dart';
import 'package:app/components/field_handler/fields/measurements_field.dart';
import 'package:app/components/field_handler/fields/measurement_time_series_field.dart';
import 'package:app/components/field_handler/fields/date_time_field.dart';
import 'package:app/components/field_handler/fields/multiple_select.dart';
import 'package:app/components/field_handler/fields/multiple_user_select.dart';
import 'package:app/components/field_handler/fields/personal_data_field.dart';
import 'package:app/components/field_handler/fields/process_number_field.dart';
import 'package:app/components/field_handler/fields/single_user_select.dart';
import 'package:app/components/field_handler/fields/time_field.dart';
import 'package:app/components/field_handler/fields/timestamp_field.dart';
import 'package:app/components/field_handler/fields/volume_field.dart';
import 'package:app/components/field_handler/fields/yes_no_field.dart';
import 'package:flutter/material.dart';
import 'package:app/components/field_handler/fields/date_field.dart';
import 'package:app/components/field_handler/fields/single_select.dart';
import 'package:app/components/field_handler/fields/text_field.dart';
import 'package:app/components/field_handler/fields/adress_field.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/fields/signature_field.dart';
import 'package:app/components/field_handler/fields/alarm_autofill.dart';
import 'package:app/components/field_handler/fields/multiple_aid_services_field.dart';
import 'package:app/components/field_handler/fields/multiple_helper_hours_field.dart';
import 'package:app/components/field_handler/fields/injury_map_field.dart';
import 'package:app/components/field_handler/fields/vehicle_trip_field.dart';
import 'package:app/components/field_handler/fields/status_times_field.dart';
import 'package:app/components/field_handler/fields/glasgow_coma_scale_field.dart';
import 'package:app/components/field_handler/fields/ventilation_field.dart';
import 'package:app/components/field_handler/fields/vascular_access_field.dart';
import 'package:app/components/field_handler/fields/blood_gas_field.dart';
import 'package:app/components/deprecated_badge.dart';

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
      'icon': Icons.library_add_check_outlined,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.multipleCheckboxFieldLabel,
      'creator': () =>
          MultipleCheckboxFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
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
      'icon': Icons.event,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.dateTimeFieldLabel,
      'creator': () =>
          DateTimeFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.science,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.measurementsFieldLabel,
      'creator': () =>
          MeasurementFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.show_chart,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.measurementTimeSeriesFieldLabel,
      'creator': () =>
          MeasurementTimeSeriesFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.approval,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.signatureFieldLabel,
      'creator': () =>
          SignatureFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.auto_awesome,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.alarmAutofillFieldLabel,
      'creator': () =>
          AlarmAutofillFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.speed,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.odometerFieldLabel,
      'deprecated': true,
      'creator': () =>
          OdometerFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.route,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.vehicleTripFieldLabel,
      'creator': () =>
          VehicleTripFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
      {
        'icon': Icons.medical_services,
        'color': Colors.blueGrey,
        'label': AppLocalizations.of(context)!.multipleAidServicesFieldLabel,
        'creator': () =>
            MultipleAidServicesFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
      },
      {
        'icon': Icons.accessibility_new,
        'color': Colors.blueGrey,
        'label': AppLocalizations.of(context)!.injuryMapFieldLabel,
        'creator': () =>
            InjuryMapFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
      },
      {
        'icon': Icons.volunteer_activism,
        'color': Colors.blueGrey,
        'label': AppLocalizations.of(context)!.multipleHelperHoursFieldLabel,
        'creator': () =>
            MultipleHelperHoursFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
      },
    {
      'icon': Icons.water_drop,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.volumeInFieldLabel,
      'creator': () =>
          VolumeInFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.water_drop_outlined,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.volumeOutFieldLabel,
      'creator': () =>
          VolumeOutFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.update,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.statusTimesFieldLabel,
      'creator': () =>
          StatusTimesFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.psychology,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.glasgowComaScaleFieldLabel,
      'creator': () =>
          GlasgowComaScaleFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.air,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.ventilationFieldLabel,
      'creator': () =>
          VentilationFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.vaccines,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.vascularAccessFieldLabel,
      'creator': () =>
          VascularAccessFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
    {
      'icon': Icons.bloodtype,
      'color': Colors.blueGrey,
      'label': AppLocalizations.of(context)!.bloodGasFieldLabel,
      'creator': () =>
          BloodGasFieldTemplate(name: AppLocalizations.of(context)!.unnamedTemplateTag, id: 'uid-${DateTime.now().millisecondsSinceEpoch}')
    },
  ];
}

List<Widget> getFieldTypeTiles({
  required BuildContext context,
  required Function(dynamic field) onFieldCreated,
  required Future<void> Function() updateOperations,
}) {
  final sortedFields = fieldDefinitions(context)
    ..sort((a, b) => (a['label'] as String).compareTo(b['label'] as String));

  return sortedFields.map((field) {
    final bool isDeprecated = field['deprecated'] == true;
    final bool isNew = field['isNew'] == true;
    return ListTile(
      enabled: !isDeprecated,
      leading: Icon(field['icon'], color: isDeprecated ? Colors.grey.shade400 : field['color']),
      title: Text(field['label'], style: isDeprecated ? TextStyle(color: Colors.grey.shade500) : null),
      trailing: isDeprecated
          ? DeprecatedBadge(tooltip: AppLocalizations.of(context)!.deprecatedOdometerTooltip)
          : isNew
              ? NewBadge(tooltip: field['newTooltip'] as String?)
              : null,
      onTap: isDeprecated
          ? null
          : () async {
              final fieldInstance = field['creator']();
              onFieldCreated(fieldInstance);
              await updateOperations();
              Navigator.pop(context);
            },
    );
  }).toList();
}
