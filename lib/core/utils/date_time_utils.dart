import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateTimeUtils {
  static String formatTimeOfDay(TimeOfDay time, {bool use24Hour = false}) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    if (use24Hour) {
      return DateFormat('HH:mm').format(dt);
    }
    return DateFormat('hh:mm a').format(dt);
  }

  static String formatTimeRange(TimeOfDay start, TimeOfDay? end) {
    if (end == null) {
      return formatTimeOfDay(start);
    }
    return "${formatTimeOfDay(start)} - ${formatTimeOfDay(end)}";
  }

  static String formatDateHuman(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);

    if (target == today) return "Today, ${DateFormat('MMM d').format(date)}";
    if (target == today.add(const Duration(days: 1))) return "Tomorrow, ${DateFormat('MMM d').format(date)}";
    if (target == today.subtract(const Duration(days: 1))) return "Yesterday, ${DateFormat('MMM d').format(date)}";
    return DateFormat('EEEE, MMM d').format(date);
  }

  static DateTime combineDateAndTime(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  static int calculateDurationMinutes(TimeOfDay start, TimeOfDay end) {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    if (endMinutes >= startMinutes) {
      return endMinutes - startMinutes;
    }
    // Handle overnight spans (e.g. 11 PM to 7 AM)
    return (24 * 60 - startMinutes) + endMinutes;
  }
}
