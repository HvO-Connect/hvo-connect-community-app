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
      case 'DateTime':
        return Icon(Icons.event, color: Colors.blueGrey);
      case 'Timestamp':
        return Icon(Icons.timer, color: Colors.blueGrey);
      case 'Signature':
        return Icon(Icons.approval, color: Colors.blueGrey);
      case 'AlarmAutofill':
        return Icon(Icons.auto_awesome, color: Colors.blueGrey);
      case 'Measurement':
        return Icon(Icons.science, color: Colors.blueGrey);
      case 'MeasurementTimeSeries':
        return Icon(Icons.show_chart, color: Colors.blueGrey);
      case 'YesNo':
        return Icon(Icons.check, color: Colors.blueGrey);
      case 'Checkbox':
        return Icon(Icons.check_box_outlined, color: Colors.blueGrey);
      case 'MultipleCheckbox':
        return Icon(Icons.library_add_check_outlined, color: Colors.blueGrey);
      case 'Odometer':
        return Icon(Icons.speed, color: Colors.blueGrey);
      case 'VehicleTrip':
        return Icon(Icons.route, color: Colors.blueGrey);
        case 'MultipleAidServices':
        return Icon(Icons.medical_services, color: Colors.blueGrey);
      case 'MultipleHelperHours':
        return Icon(Icons.volunteer_activism, color: Colors.blueGrey);
      case 'InjuryMap':
        return Icon(Icons.accessibility_new, color: Colors.blueGrey);
      case 'VolumeIn':
        return Icon(Icons.water_drop, color: Colors.blueGrey);
      case 'VolumeOut':
        return Icon(Icons.water_drop_outlined, color: Colors.blueGrey);
      case 'StatusTimes':
        return Icon(Icons.update, color: Colors.blueGrey);
      case 'GlasgowComaScale':
        return Icon(Icons.psychology, color: Colors.blueGrey);
      case 'Ventilation':
        return Icon(Icons.air, color: Colors.blueGrey);
      case 'VascularAccess':
        return Icon(Icons.vaccines, color: Colors.blueGrey);
      case 'BloodGas':
        return Icon(Icons.bloodtype, color: Colors.blueGrey);
      default:
        return Icon(Icons.help_outline, color: Colors.blueGrey);
    }
  }
}
