import 'package:app/components/category_handler/category.dart';
import 'package:app/components/field_handler/widgets/fillable_field_widget.dart';
import 'package:app/components/field_handler/fields/checkbox_field.dart';
import 'package:app/components/field_handler/fields/date_field.dart';
import 'package:app/components/field_handler/fields/measurements_field.dart';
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

class FieldFillableParser {
  static List<FillableFieldWidget> parseFields(List<Map<String, dynamic>> protocolFieldData, List<Map<String, dynamic>> templateFieldData, Category category) {
    return protocolFieldData.map((protocolField) {
      final templateField = templateFieldData.firstWhere(
            (template) => template['ID'] == protocolField['ID'],
        orElse: () => {},
      );

      return parseField(protocolField, templateField, category);
    }).toList();
  }

  static FillableFieldWidget parseField(Map<String, dynamic> protocolField, Map<String, dynamic> templateField, Category category) {
    switch (templateField['Type']) {
      case 'Text':
        return TextFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          regex: templateField['Regex'] ?? '',
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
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
          value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
              ? protocolField['Value'].first
              : '',category: category
        );
      case 'Date':
        return DateFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
          value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
              ? protocolField['Value'].first
              : '',category: category
        );
      case 'Personaldata':
        return PersonalDataFieldFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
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
          options: List<String>.from(templateField['Options'] ?? []),
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],category: category
        );
      case 'SingleUser':
        return SingleUserSelectFillable(
          id: protocolField['ID'],
          name: templateField['Name'],
          mandatory: templateField['Mandatory'] ?? false,
          ableToDeactivateMandatory: templateField['AbleToDeactivateMandatory'] ?? false,
          deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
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
          value: (protocolField['Value'] is List)
              ? List<String>.from(protocolField['Value'])
              : [],category: category
        );
      default:
        throw Exception("Unsupported field type: ${templateField['Type']}");
    }
  }

  static List<FillableFieldWidget> parseFieldsFromDynamic(
      List<dynamic> protocolElements, List<dynamic> templateElements, Category category) {
    final protocolFieldData = protocolElements
        .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
        .toList();

    final templateFieldData = templateElements
        .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
        .toList();

    return parseFields(protocolFieldData, templateFieldData, category);
  }
}