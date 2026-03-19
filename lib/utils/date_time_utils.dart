import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateTimeUtils {
  static final DateFormat longDate = DateFormat('dd MMM yyyy');
  static final DateFormat longDateTime = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat time = DateFormat('hh:mm a');

  static TimeOfDay parseTimeOfDay(String value) {
    final parts = value.split(':');
    return TimeOfDay(
      hour: int.parse(parts.first),
      minute: int.parse(parts.last),
    );
  }

  static String formatTimeOfDay(TimeOfDay value) {
    return '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
  }
}
