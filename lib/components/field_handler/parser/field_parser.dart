import 'package:app/components/field_handler/widgets/protocol_template_field_widget.dart';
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
//import 'package:app/components/field_handler/fields/signature_field.dart';
import 'package:app/components/field_handler/fields/yes_no_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
      case 'Measurement':
        return MeasurementFieldTemplate(
            name: element['Name'] ?? '',
            id: element['ID'] ?? '',
            mandatory: element['Mandatory'] ?? false,
            ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
            options: List<String>.from(element['Options'] ?? [])
        );
        /*
      case 'Signature':
        return SignatureFieldTemplate(
          name: element['Name'] ?? '',
          id: element['ID'] ?? '',
          mandatory: element['Mandatory'] ?? false,
          ableToDeactivateMandatory: element['AbleToDeactivateMandatory'] ?? false,
        );
         */
      default:
        throw Exception("Unsupported field type: ${element['Type']}");
    }
  }

  static List<TemplateField> parseFields(List<dynamic> elements, BuildContext context) {
    return elements.map<TemplateField>((element) => parseField(Map<String, dynamic>.from(element), context)).toList();
  }
}
