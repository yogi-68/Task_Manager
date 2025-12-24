import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SleepModeService {
  static const String _sleepStartKey = 'sleep_start_time';
  static const String _sleepEndKey = 'sleep_end_time';
  static const String _sleepEnabledKey = 'sleep_enabled';

  // Default sleep hours: 10 PM to 6 AM
  static const TimeOfDay defaultSleepStart = TimeOfDay(hour: 22, minute: 0);
  static const TimeOfDay defaultSleepEnd = TimeOfDay(hour: 6, minute: 0);

  Future<void> setSleepTimes(TimeOfDay start, TimeOfDay end) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sleepStartKey, '${start.hour}:${start.minute}');
    await prefs.setString(_sleepEndKey, '${end.hour}:${end.minute}');
  }

  Future<void> setSleepEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sleepEnabledKey, enabled);
  }

  Future<bool> isSleepEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_sleepEnabledKey) ?? true; // Enabled by default
  }

  Future<TimeOfDay> getSleepStartTime() async {
    final prefs = await SharedPreferences.getInstance();
    final timeStr = prefs.getString(_sleepStartKey);
    if (timeStr == null) return defaultSleepStart;

    final parts = timeStr.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  Future<TimeOfDay> getSleepEndTime() async {
    final prefs = await SharedPreferences.getInstance();
    final timeStr = prefs.getString(_sleepEndKey);
    if (timeStr == null) return defaultSleepEnd;

    final parts = timeStr.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  Future<bool> isInSleepTime(TimeOfDay time) async {
    final enabled = await isSleepEnabled();
    if (!enabled) return false;

    final start = await getSleepStartTime();
    final end = await getSleepEndTime();

    final timeInMinutes = time.hour * 60 + time.minute;
    final startInMinutes = start.hour * 60 + start.minute;
    final endInMinutes = end.hour * 60 + end.minute;

    // Handle sleep time that crosses midnight
    if (startInMinutes > endInMinutes) {
      // e.g., 22:00 to 06:00
      return timeInMinutes >= startInMinutes || timeInMinutes < endInMinutes;
    } else {
      // e.g., 01:00 to 05:00
      return timeInMinutes >= startInMinutes && timeInMinutes < endInMinutes;
    }
  }

  String formatSleepTime(TimeOfDay start, TimeOfDay end) {
    String formatTime(TimeOfDay time) {
      final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
      final minute = time.minute.toString().padLeft(2, '0');
      final period = time.period == DayPeriod.am ? 'AM' : 'PM';
      return '$hour:$minute $period';
    }

    return '${formatTime(start)} - ${formatTime(end)}';
  }
}
