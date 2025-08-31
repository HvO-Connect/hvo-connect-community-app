import 'package:intl/intl.dart';

class DateFormatter{
  String parseAndFormatDate(String dateString) {
    try {
      final dateTime = DateTime.parse(dateString);
      return DateFormat('dd.MM.yyyy HH:mm').format(dateTime);
    } catch (e) {
      return 'Invalid date';
    }
  }
}