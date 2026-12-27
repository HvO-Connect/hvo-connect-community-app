import 'package:app/components/category_handler/category.dart';
import 'package:app/components/field_handler/fields/signature_field.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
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

class FieldFillableParser {
  static List<FillableFieldWidget> parseFields(String templateId, String groupId, List<Map<String, dynamic>> protocolFieldData, List<Map<String, dynamic>> templateFieldData, Category category) {
    return protocolFieldData.map((protocolField) {
      final templateField = templateFieldData.firstWhere(
            (template) => template['ID'] == protocolField['ID'],
        orElse: () => {},
      );

      return parseField(templateId, groupId, protocolField, templateField, category);
    }).toList();
  }

  static FillableFieldWidget parseField(String templateId, String groupId, Map<String, dynamic> protocolField, Map<String, dynamic> templateField, Category category) {
    switch (templateField['Type']) {
      case 'Text':
        return TextFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          regex: templateField['Regex'] ?? '',
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
              ? protocolField['Value'].first
              : '',category: category
        );
      case 'YesNo':
        return YesNoFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
              ? protocolField['Value'].first
              : '',category: category
        );
      case 'Timestamp':
        return TimestampFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
              ? protocolField['Value'].first
              : '',category: category
        );
      case 'Time':
        return TimeFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
              ? protocolField['Value'].first
              : '',category: category
        );
      case 'Singleselect':
        return SingleSelectFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          options: List<String>.from(templateField['Options'] ?? []),
          ownText: templateField['OwnText'],
          value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
              ? protocolField['Value'].first
              : '',category: category
        );
      case 'Multiselect':
        return MultiSelectFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          options: List<String>.from(templateField['Options'] ?? []),
          ownText: templateField['OwnText'],
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],category: category
        );
      case 'ProcessNumber':
        return ProcessNumberFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          regex: templateField['Regex'] ?? '',
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
              ? protocolField['Value'].first
              : '',category: category
        );
      case 'Checkbox':
        return CheckboxFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
              ? protocolField['Value'].first
              : '',category: category
        );
      case 'MultipleCheckbox':
        return MultipleCheckboxFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          options: List<String>.from(templateField['Options'] ?? []),
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [], category: category
        );
      case 'Date':
        return DateFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
              ? protocolField['Value'].first
              : '',category: category
        );
      case 'DateTime':
        return DateTimeFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
              ? protocolField['Value'].first
              : '', category: category
        );
      case 'Personaldata':
        return PersonalDataFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          options: List<String>.from(templateField['Options'] ?? []),
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],category: category
        );
      case 'Address':
        return AddressFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          options: List<String>.from(templateField['Options'] ?? []),
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],category: category
        );
      case 'Measurement':
        return MeasurementFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          options: List<String>.from(templateField['Options'] ?? []),
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],category: category
        );
      case 'MeasurementTimeSeries':
        return MeasurementTimeSeriesFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          options: List<String>.from(templateField['Options'] ?? []),
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [], category: category
        );
      case 'SingleUser':
        return SingleUserSelectFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
              ? protocolField['Value'].first
              : '',category: category
        );
      case 'MultipleUser':
        return MultipleUserSelectFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],category: category
        );
        case 'Signature':
          return SignatureFieldFillable(
              category: category,
              id: protocolField['ID'],
              name: templateField['Name'],
              mandatory: templateField['Mandatory'] ?? false,
              ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
              deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
              mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
              value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
                  ? protocolField['Value'].first
                  : ''
          );
      case 'AlarmAutofill':
        return AlarmAutofillFieldFillable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
            options: List<String>.from(templateField['Options'] ?? []),
            value: (protocolField['Value'] is List)
                ? List<String>.from(protocolField['Value'])
                : [],category: category
        );
      case 'Odometer':
        return OdometerFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: true,
          ableToDeactivateMandatory: false,
          deactivateMandatory: false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          options: List<String>.from(templateField['Options'] ?? []),
          templateId: templateId,
          odometerValue: OdometerValue.fromValueList(
            (protocolField['Value'] is List)
                ? List<String>.from(protocolField['Value'])
                : [],
          ),
          category: category,
        );
      case 'VehicleTrip':
        return VehicleTripFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: true,
          ableToDeactivateMandatory: false,
          deactivateMandatory: false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          groupId: groupId,
          purposeOptions: List<String>.from(templateField['Options'] ?? []),
          vehicleTripValue: VehicleTripValue.fromValueList(
            (protocolField['Value'] is List)
                ? List<String>.from(protocolField['Value'])
                : [],
          ),
          category: category,
        );
      case 'MultipleAidServices':
        return MultipleAidServicesFieldFillable(
          category: category,
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          options: List<String>.from(templateField['Options'] ?? []),
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],
        );
      case 'MultipleHelperHours':
        return MultipleHelperHoursFieldFillable(
          category: category,
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],
        );
      case 'InjuryMap':
        return InjuryMapFieldFillable(
          category: category,
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],
        );
      case 'VolumeIn':
        return VolumeInFieldFillable(
          category: category,
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],
        );
      case 'VolumeOut':
        return VolumeOutFieldFillable(
          category: category,
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],
        );
      case 'StatusTimes':
        return StatusTimesFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          options: List<String>.from(templateField['Options'] ?? []),
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],
          category: category,
        );
      case 'GlasgowComaScale':
        return GlasgowComaScaleFieldFillable(
          category: category,
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],
        );
      case 'Ventilation':
        return VentilationFieldFillable(
          category: category,
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          options: List<String>.from(templateField['Options'] ?? []),
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],
        );
      case 'BloodGas':
        return BloodGasFieldFillable(
          category: category,
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          options: List<String>.from(templateField['Options'] ?? []),
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],
        );
      case 'VascularAccess':
        return VascularAccessFieldFillable(
          category: category,
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          mandatoryDeactivatedByRuleset: protocolField['MandatoryDeactivatedByRuleset'] ?? false,
          options: List<String>.from(templateField['Options'] ?? []),
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],
        );
       default:
         throw Exception("Unsupported field type: ${templateField['Type']}");
     }
  }

  static List<FillableFieldWidget> parseFieldsFromDynamic(String templateId, String groupId, List<dynamic> protocolElements, List<dynamic> templateElements, Category category) {
    final protocolFieldData = protocolElements
        .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
        .toList();

    final templateFieldData = templateElements
        .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
        .toList();

    return parseFields(templateId, groupId, protocolFieldData, templateFieldData, category);
  }
}