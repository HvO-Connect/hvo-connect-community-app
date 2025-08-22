import 'package:flutter/material.dart';

class NavigationHelper {
  static void navigateIfNotCurrent(BuildContext context, Widget page) {
    final currentRoute = ModalRoute.of(context);
    final targetRouteName = page.runtimeType.toString();

    if (currentRoute?.settings.name != targetRouteName) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => page,
          settings: RouteSettings(name: targetRouteName),
        ), (Route<dynamic> route) => false
      );
    }
  }
}
