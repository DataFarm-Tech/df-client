import 'package:datafarm/constants/app_constants.dart';
import 'package:intl/intl.dart';

bool isRequestSuccessful(int statusCode) {
  final successfulStatusCodes = [200, 201];
  return successfulStatusCodes.contains(statusCode);
}

String getFormattedDate(double value) {
  DateTime date = DateTime.fromMillisecondsSinceEpoch((value * 1000).toInt());
  String dateFormat = (date.hour == 0 && date.minute == 0) ? 'MMM d' : 'MMM d hh:mm';
  return DateFormat(dateFormat).format(date);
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
