import 'package:flutter/material.dart';

class FieldTypeIcon {
  static Icon getIconForFieldType(String fieldType) {
    switch (fieldType) {
      case 'Text':
        return Icon(Icons.text_fields, color: Colors.blueGrey);
      case 'Singleselect':
        return Icon(Icons.radio_button_checked, color: Colors.blueGrey);
      case 'Multiselect':
        return Icon(Icons.checklist, color: Colors.blueGrey);
      case 'Address':
        return Icon(Icons.location_city, color: Colors.blueGrey);
      case 'ProcessNumber':
        return Icon(Icons.numbers, color: Colors.blueGrey);
      case 'Personaldata':
        return Icon(Icons.person_pin_outlined, color: Colors.blueGrey);
      case 'SingleUser':
        return Icon(Icons.person, color: Colors.blueGrey);
      case 'MultipleUser':
        return Icon(Icons.supervised_user_circle, color: Colors.blueGrey);
      case 'Time':
        return Icon(Icons.access_time_outlined, color: Colors.blueGrey);
      case 'Date':
        return Icon(Icons.date_range_outlined, color: Colors.blueGrey);
      case 'Timestamp':
        return Icon(Icons.timer, color: Colors.blueGrey);
        /*
      case 'Signature':
        return Icon(Icons.approval, color: Colors.blueGrey);
         */
      case 'Measurement':
        return Icon(Icons.science, color: Colors.blueGrey);
      case 'YesNo':
        return Icon(Icons.check, color: Colors.blueGrey);
      case 'Checkbox':
        return Icon(Icons.check_box_outlined, color: Colors.blueGrey);
      default:
        return Icon(Icons.help_outline, color: Colors.blueGrey);
    }
  }
}
