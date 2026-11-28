import 'package:intl/intl.dart';

String formatRupees(num value) {
  final rounded = value.round();
  final negative = rounded < 0;
  final digits = rounded.abs().toString();
  if (digits.length <= 3) {
    return '${negative ? '-' : ''}₹$digits';
  }
  final head = digits.substring(0, digits.length - 3);
  final tail = digits.substring(digits.length - 3);
  final grouped = StringBuffer();
  final rem = head.length % 2;
  if (rem != 0) {
    grouped.write(head.substring(0, rem));
  }
  for (var i = rem; i < head.length; i += 2) {
    if (grouped.isNotEmpty) grouped.write(',');
    grouped.write(head.substring(i, i + 2));
  }
  return '${negative ? '-' : ''}₹$grouped,$tail';
}

String formatDay(DateTime date) => DateFormat('d MMM y').format(date);

String formatRange(DateTime start, DateTime end) {
  if (start.year == end.year && start.month == end.month && start.day == end.day) {
    return formatDay(start);
  }
  if (start.year == end.year) {
    return '${DateFormat('d MMM').format(start)} – ${formatDay(end)}';
  }
  return '${formatDay(start)} – ${formatDay(end)}';
}

String plural(int count, String unit) => '$count $unit${count == 1 ? '' : 's'}';

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
