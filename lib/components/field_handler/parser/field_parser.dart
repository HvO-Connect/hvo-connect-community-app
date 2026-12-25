import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
import 'package:app/components/category_handler/template_conditions.dart';
import 'package:app/components/field_handler/fields/checkbox_field.dart';
import 'package:app/components/field_handler/fields/mutiple_checkbox.dart';
import 'package:app/components/field_handler/fields/odometer.dart';
import 'package:app/components/field_handler/fields/date_field.dart';
import 'package:app/components/field_handler/fields/date_time_field.dart';
import 'package:app/components/field_handler/fields/measurements_field.dart';
import 'package:app/components/field_handler/fields/measurement_time_series_field.dart';
import 'package:app/components/field_handler/fields/personal_data_field.dart';
import 'package:app/components/field_handler/fields/process_number_field.dart';
import 'package:app/components/field_handler/fields/single_user_select.dart';
import 'package:app/components/field_handler/fields/text_field.dart';
import 'package:app/components/field_handler/fields/single_select.dart';
import 'package:app/components/field_handler/fields/adress_field.dart';
import 'package:app/components/field_handler/fields/multiple_select.dart';
import 'package:app/components/field_handler/fields/multiple_user_select.dart';
import 'package:app/components/field_handler/fields/time_field.dart';
import 'package:app/components/field_handler/fields/timestamp_field.dart';
import 'package:app/components/field_handler/fields/yes_no_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:app/l10n/gen/app_localizations.dart';
import 'package:app/components/field_handler/fields/signature_field.dart';
import 'package:app/components/field_handler/fields/alarm_autofill.dart';
import 'package:app/components/field_handler/fields/multiple_aid_services_field.dart';
import 'package:app/components/field_handler/fields/multiple_helper_hours_field.dart';
import 'package:app/components/field_handler/fields/injury_map_field.dart';
import 'package:app/components/field_handler/fields/volume_field.dart';
import 'package:app/components/field_handler/fields/vehicle_trip_field.dart';
import 'package:app/components/field_handler/fields/status_times_field.dart';
import 'package:app/components/field_handler/fields/glasgow_coma_scale_field.dart';
import 'package:app/components/field_handler/fields/ventilation_field.dart';
import 'package:app/components/field_handler/fields/vascular_access_field.dart';
import 'package:app/components/field_handler/fields/blood_gas_field.dart';

class FieldParser {
  static TemplateField parseField(Map<String, dynamic> element, BuildContext context) {
    switch (element['Type']) {
      case 'Text':
        return TextFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
          regex: element['Regex'] ?? ''
        );
      case 'Singleselect':
        return SingleSelectFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
          options: List<String>.from(element['Options'] ?? []),
          ownText: element['OwnText'] ?? false
        );
      case 'Multiselect':
        return MultipleSelectFieldTemplate(
            name: element['Name'] ?? '',
            id: element['ID'] ?? '',
            mandatory: element['Mandatory'] ?? false,
            ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
            options: List<String>.from(element['Options'] ?? []),
            ownText: element['OwnText'] ?? false
        );
      case 'YesNo':
        return YesNoFieldTemplate(
            name: element['Name'] ?? '',
            id: element['ID'] ?? '',
            mandatory: element['Mandatory'] ?? false,
            ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
            options: List<String>.from(element['Options'] ?? []),
            yesLabel: AppLocalizations.of(context)!.yesOption,
            noLabel: AppLocalizations.of(context)!.noOption,
        );
      case 'Checkbox':
        return CheckboxFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
      case 'MultipleCheckbox':
        return MultipleCheckboxFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
          options: List<String>.from(element['Options'] ?? []),
        );
      case 'Address':
        return AddressFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
          options: List<String>.from(element['Options'] ?? [])
        );
      case 'ProcessNumber':
        return ProcessNumberFieldTemplate(
            name: element['Name'] ?? '',
            id: element['ID'] ?? '',
            mandatory: element['Mandatory'] ?? false,
            ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
            regex: element['Regex'] ?? ''
        );
      case 'Personaldata':
        return PersonalDataFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
          options: List<String>.from(element['Options'] ?? [])
        );
      case 'SingleUser':
        return SingleUserSelectFieldTemplate(
            name: element['Name'] ?? '',
            id: element['ID'] ?? '',
            mandatory: element['Mandatory'] ?? false,
            ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
      case 'MultipleUser':
        return MultipleUserSelectFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
      case 'Time':
        return TimeFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
      case 'Timestamp':
        return TimestampFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
      case 'Date':
        return DateFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
      case 'DateTime':
        return DateTimeFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
      case 'Measurement':
        return MeasurementFieldTemplate(
            name: element['Name'] ?? '',
            id: element['ID'] ?? '',
            mandatory: element['Mandatory'] ?? false,
            ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
            options: List<String>.from(element['Options'] ?? [])
        );
      case 'MeasurementTimeSeries':
        return MeasurementTimeSeriesFieldTemplate(
            name: element['Name'] ?? '',
            id: element['ID'] ?? '',
            mandatory: element['Mandatory'] ?? false,
            ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
            options: List<String>.from(element['Options'] ?? [])
        );
      case 'Signature':
        return SignatureFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
      case 'AlarmAutofill':
        return AlarmAutofillFieldTemplate(
            name: element['Name'] ?? '',
            id: element['ID'] ?? '',
            mandatory: element['Mandatory'] ?? false,
            ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
            options: List<String>.from(element['Options'] ?? [])
        );
      case 'Odometer':
        return OdometerFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: true,
          ableToDeactivateMandatory: false,
          options: List<String>.from(element['Options'] ?? []),
        );
      case 'VehicleTrip':
        return VehicleTripFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: true,
          ableToDeactivateMandatory: false,
          options: List<String>.from(element['Options'] ?? []),
        );
      case 'StatusTimes':
        return StatusTimesFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
          options: List<String>.from(element['Options'] ?? []),
        );
        case 'MultipleAidServices':
        return MultipleAidServicesFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
          options: List<String>.from(element['Options'] ?? [])
        );
      case 'MultipleHelperHours':
        return MultipleHelperHoursFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
      case 'InjuryMap':
        return InjuryMapFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
      case 'VolumeIn':
        return VolumeInFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
      case 'VolumeOut':
        return VolumeOutFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
      case 'GlasgowComaScale':
        return GlasgowComaScaleFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
      case 'Ventilation':
        return VentilationFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
          options: List<String>.from(element['Options'] ?? []),
        );
      case 'BloodGas':
        return BloodGasFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
          options: List<String>.from(element['Options'] ?? []),
        );
      case 'VascularAccess':
        return VascularAccessFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
          options: List<String>.from(element['Options'] ?? []),
        );
      default:
        throw Exception("Unsupported field type: ${element['Type']}");
    }
  }

  // Conditions are the same for every field type and are read here.
  static List<TemplateField> parseFields(List<dynamic> elements, BuildContext context) {
    return elements.map<TemplateField>((element) {
      final json = Map<String, dynamic>.from(element);
      return parseField(json, context)
        ..visibility = VisibilityRule.tryFromJson(json['Visibility'])
        ..mandatoryOffIf = ConditionGroup.tryFromJson(json['MandatoryOffIf']);
    }).toList();
  }
}
