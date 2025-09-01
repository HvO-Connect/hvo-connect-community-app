import 'package:app/components/category_handler/category.dart';
import 'package:app/components/field_handler/fields/checkbox_field.dart';
import 'package:app/components/field_handler/fields/date_field.dart';
import 'package:app/components/field_handler/fields/personal_data_field.dart';
import 'package:app/components/field_handler/fields/text_field.dart';
import 'package:app/components/field_handler/fields/single_select.dart';
import 'package:app/components/field_handler/fields/multiple_select.dart';
import 'package:app/components/field_handler/fields/time_field.dart';
import 'package:app/components/field_handler/fields/timestamp_field.dart';
import 'package:app/components/field_handler/fields/yes_no_field.dart';
import 'package:app/components/field_handler/widgets/readable_field_widget.dart';

class FieldReadableParser {
  static List<ReadableFieldWidget> parseReadableFields(List<Map<String, dynamic>> protocolFieldData, List<Map<String, dynamic>> templateFieldData, Category category) {
    return protocolFieldData.map((protocolField) {
      final templateField = templateFieldData.firstWhere(
            (template) => template['ID'] == protocolField['ID'],
        orElse: () => {},
      );

      return parseReadableField(protocolField, templateField, category);
    }).toList();
  }

  static ReadableFieldWidget parseReadableField(Map<String, dynamic> protocolField, Map<String, dynamic> templateField, Category category) {
    switch (templateField['Type']) {
      case 'Text':
        return TextFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
                ? protocolField['Value'].first
                : '',category: category
        );
      case 'YesNo':
        return YesNoFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
                ? protocolField['Value'].first
                : '',category: category
        );
      case 'Timestamp':
        return TimestampFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
                ? protocolField['Value'].first
                : '',category: category
        );
      case 'Time':
        return TimeFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
                ? protocolField['Value'].first
                : '',category: category
        );
      case 'Singleselect':
        return SingleSelectFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
                ? protocolField['Value'].first
                : '',category: category
        );
      case 'Multiselect':
        return MultiSelectFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            value: (protocolField['Value'] is List)
                ? List<String>.from(protocolField['Value'])
                : [],category: category
        );
      case 'ProcessNumber':
        return TextFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
                ? protocolField['Value'].first
                : '',category: category
        );
      case 'Checkbox':
        return CheckboxFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
                ? protocolField['Value'].first
                : '',category: category
        );
      case 'Date':
        return DateFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
                ? protocolField['Value'].first
                : '',category: category
        );
      case 'Personaldata':
        return PersonalDataFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            options: List<String>.from(templateField['Options'] ?? []),
            value: (protocolField['Value'] is List)
                ? List<String>.from(protocolField['Value'])
                : [],category: category
        );
      case 'Address':
        return PersonalDataFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            options: List<String>.from(templateField['Options'] ?? []),
            value: (protocolField['Value'] is List)
                ? List<String>.from(protocolField['Value'])
                : [],category: category
        );
      case 'Measurement':
        return PersonalDataFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            options: List<String>.from(templateField['Options'] ?? []),
            value: (protocolField['Value'] is List)
                ? List<String>.from(protocolField['Value'])
                : [],category: category
        );
      case 'SingleUser':
        return SingleSelectFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            value: (protocolField['Value'] is List && protocolField['Value'].isNotEmpty)
                ? protocolField['Value'].first
                : '',category: category
        );
      case 'MultipleUser':
        return MultiSelectFieldReadable(
            id: protocolField['ID'],
            name: templateField['Name'],
            mandatory: templateField['Mandatory'] ?? false,
            deactivateMandatory: protocolField['DeactivateMandatory'] ?? false,
            value: (protocolField['Value'] is List)
                ? List<String>.from(protocolField['Value'])
                : [],category: category
        );
      default:
        throw Exception("Unsupported field type: ${templateField['Type']}");
    }
  }

  static List<ReadableFieldWidget> parseReadableFieldsFromDynamic(
      List<dynamic> protocolElements, List<dynamic> templateElements, Category category) {
    final protocolFieldData = protocolElements
        .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
        .toList();

    final templateFieldData = templateElements
        .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
        .toList();

    return parseReadableFields(protocolFieldData, templateFieldData, category);
  }
}