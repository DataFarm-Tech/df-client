import 'package:datafarm/constants/app_constants.dart';
import 'package:datafarm/constants/app_settings.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

bool isRequestSuccessful(int statusCode) {
  final successfulStatusCodes = [200, 201];
  return successfulStatusCodes.contains(statusCode);
}

String getFormattedDate(double value) {
  DateTime dateTime = DateTime.fromMillisecondsSinceEpoch((value * 1000).toInt());
  dateTime = convertTimezone(dateTime);
  // String dateFormat = (dateTime.hour == 0 && dateTime.minute == 0) ? 'MMM d' : 'MMM d hh:mm';
  String dateFormat = 'MMM d hh:mm';
  return DateFormat(dateFormat).format(dateTime);
}

DateTime convertTimezone(DateTime utcTime) {
  final timezone = tz.getLocation(AppSettings().getTimezone());
  return tz.TZDateTime.from(utcTime, timezone);
}

double getMaxByType(String dataType) {
  switch (dataType) {
    case "pH":
      return 14;
    case "Moisture":
      return 100;
    default:
      return 100;
  }
}

String stringifyDateTime(DateTime dateTime) {
  return DateFormat(dateTimeFormat).format(dateTime);
}

String stringifyDate(DateTime dateTime) {
  return DateFormat(dateFormat).format(dateTime);
}
