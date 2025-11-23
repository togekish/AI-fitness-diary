import 'package:intl/intl.dart';

extension StringExtensions on DateTime {
  String formatWithDay() {
    final year = this.year;
    final day = this.day;

    final formattedMonth = DateFormat.MMM().format(this).toString();
    return '$day $formattedMonth $year';
  }
}
