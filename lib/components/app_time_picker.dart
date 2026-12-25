import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Future<TimeOfDay?> showAppTimePicker(
  BuildContext context, {
  required TimeOfDay initialTime,
}) {
  return showTimePicker(
    context: context,
    initialTime: initialTime,
    initialEntryMode: defaultTargetPlatform == TargetPlatform.iOS
        ? TimePickerEntryMode.input
        : TimePickerEntryMode.dial,
    builder: (context, child) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      );
    },
  );
}
