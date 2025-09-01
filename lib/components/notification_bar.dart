import 'package:flutter/material.dart';

abstract class NotificationBar {
  final String message;
  final IconData? icon;

  NotificationBar(this.message, [this.icon]);

  Color getColor(BuildContext context);

  void show(BuildContext context) {
    final snackBar = SnackBar(
      content: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
          ],
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: getColor(context),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}

class ErrorNotification extends NotificationBar {
  ErrorNotification(super.message, [super.icon]);

  //Temporär die gleiche farbe

  @override
  Color getColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.red
        : Colors.red;
  }
}

class SuccessNotification extends NotificationBar {
  SuccessNotification(super.message, [super.icon]);

  @override
  Color getColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.green
        : Colors.green;
  }
}

class InfoNotification extends NotificationBar {
  InfoNotification(super.message, [super.icon]);

  @override
  Color getColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.blue
        : Colors.blue;
  }
}
