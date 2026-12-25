import 'package:app/components/time/local_date_time.dart';

class DateFormatter{
  // Shows a stored local time. Unreadable values are shown as stored.
  String parseAndFormatDate(String dateString) => LocalDateTimeCodec.displayDateTime(dateString);
}
