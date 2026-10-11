import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/task_item.dart';
import '../constants/sound_constants.dart';

class ScheduleParser {
  static const _uuid = Uuid();

  /// Parses arbitrary raw schedule text into a list of structured TaskItems
  static List<TaskItem> parseText(String rawText, {DateTime? targetDate}) {
    final date = targetDate ?? DateTime.now();
    final lines = rawText.split('\n');
    final List<TaskItem> parsedTasks = [];

    // Regular expressions for multiple time formats
    // Examples: "6:00 AM", "6:00am", "06:30", "6am", "18:00", "6:00 PM - 7:30 PM", "9:00AM-11:00AM"
    final timeRangeRegex = RegExp(
      r'(\d{1,2}(?::\d{2})?\s*(?:AM|PM|am|pm)?)\s*(?:-|–|to)\s*(\d{1,2}(?::\d{2})?\s*(?:AM|PM|am|pm)?)',
      caseSensitive: false,
    );

    final singleTimeRegex = RegExp(
      r'(\d{1,2}(?::\d{2})?\s*(?:AM|PM|am|pm)?)',
      caseSensitive: false,
    );

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      // Clean leading dashes, numbers or bullet points (e.g. "1.", "- ", "* ", "• ")
      final cleanLine = line.replaceAll(RegExp(r'^(?:[0-9]+[\.\)]|[-*•])\s*'), '');

      TimeOfDay? startTime;
      TimeOfDay? endTime;
      String taskTitle = cleanLine;

      // Try matching time ranges first
      final rangeMatch = timeRangeRegex.firstMatch(cleanLine);
      if (rangeMatch != null) {
        final startStr = rangeMatch.group(1)!;
        final endStr = rangeMatch.group(2)!;
        startTime = _parseSingleTimeString(startStr);
        endTime = _parseSingleTimeString(endStr);
        taskTitle = cleanLine.replaceFirst(rangeMatch.group(0)!, '').trim();
      } else {
        // Try single time match
        final singleMatch = singleTimeRegex.firstMatch(cleanLine);
        if (singleMatch != null) {
          final timeStr = singleMatch.group(1)!;
          startTime = _parseSingleTimeString(timeStr);
          taskTitle = cleanLine.replaceFirst(singleMatch.group(0)!, '').trim();
        }
      }

      // If time was identified
      if (startTime != null) {
        // Clean leading separators from task title like ":", "-", "–", "|"
        taskTitle = taskTitle.replaceAll(RegExp(r'^[:\-\–\|]\s*'), '').trim();
        if (taskTitle.isEmpty) {
          taskTitle = 'Scheduled Task ${parsedTasks.length + 1}';
        }

        final category = _detectCategory(taskTitle);
        final priority = _detectPriority(taskTitle);
        final soundTone = SoundConstants.getToneForCategory(category.name);
        final duration = _calculateDuration(startTime, endTime);
        final xp = _calculateXp(category, priority);

        parsedTasks.add(TaskItem(
          id: _uuid.v4(),
          title: taskTitle,
          startTime: startTime,
          endTime: endTime,
          durationMinutes: duration,
          category: category,
          priority: priority,
          soundTone: soundTone,
          isAlarmEnabled: true,
          isNotificationEnabled: true,
          isCompleted: false,
          xpReward: xp,
          scheduledDate: date,
        ));
      }
    }

    // Post-process: Auto-infer end times if missing based on next task start time
    for (var i = 0; i < parsedTasks.length; i++) {
      final current = parsedTasks[i];
      if (current.endTime == null && i + 1 < parsedTasks.length) {
        final next = parsedTasks[i + 1];
        final currentMinutes = current.startTime.hour * 60 + current.startTime.minute;
        final nextMinutes = next.startTime.hour * 60 + next.startTime.minute;
        if (nextMinutes > currentMinutes) {
          final diff = nextMinutes - currentMinutes;
          parsedTasks[i] = current.copyWith(
            endTime: next.startTime,
            durationMinutes: diff,
          );
        }
      }
    }

    return parsedTasks;
  }

  static TimeOfDay? _parseSingleTimeString(String input) {
    var str = input.trim().toLowerCase();
    bool isPm = str.contains('pm');
    bool isAm = str.contains('am');
    str = str.replaceAll('am', '').replaceAll('pm', '').trim();

    final parts = str.split(':');
    int hour = int.tryParse(parts[0]) ?? 0;
    int minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

    if (isPm && hour < 12) {
      hour += 12;
    } else if (isAm && hour == 12) {
      hour = 0;
    }

    if (hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59) {
      return TimeOfDay(hour: hour, minute: minute);
    }
    return null;
  }

  static TaskCategory _detectCategory(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('study') ||
        lower.contains('learn') ||
        lower.contains('ai') ||
        lower.contains('ml') ||
        lower.contains('read') ||
        lower.contains('course') ||
        lower.contains('exam') ||
        lower.contains('research')) {
      return TaskCategory.study;
    }
    if (lower.contains('gym') ||
        lower.contains('workout') ||
        lower.contains('exercise') ||
        lower.contains('run') ||
        lower.contains('cardio') ||
        lower.contains('stretch') ||
        lower.contains('pushup') ||
        lower.contains('yoga')) {
      return TaskCategory.gym;
    }
    if (lower.contains('sleep') ||
        lower.contains('wake up') ||
        lower.contains('bed') ||
        lower.contains('nap') ||
        lower.contains('rest')) {
      return TaskCategory.sleep;
    }
    if (lower.contains('breakfast') ||
        lower.contains('lunch') ||
        lower.contains('dinner') ||
        lower.contains('meal') ||
        lower.contains('snack') ||
        lower.contains('eat') ||
        lower.contains('coffee')) {
      return TaskCategory.meal;
    }
    if (lower.contains('meeting') ||
        lower.contains('call') ||
        lower.contains('sync') ||
        lower.contains('standup') ||
        lower.contains('interview') ||
        lower.contains('client')) {
      return TaskCategory.meeting;
    }
    if (lower.contains('work') ||
        lower.contains('code') ||
        lower.contains('dev') ||
        lower.contains('project') ||
        lower.contains('client') ||
        lower.contains('debug') ||
        lower.contains('email')) {
      return TaskCategory.work;
    }
    if (lower.contains('meditate') ||
        lower.contains('water') ||
        lower.contains('walk') ||
        lower.contains('pill') ||
        lower.contains('vitamin')) {
      return TaskCategory.health;
    }
    if (lower.contains('game') ||
        lower.contains('movie') ||
        lower.contains('relax') ||
        lower.contains('social') ||
        lower.contains('music')) {
      return TaskCategory.leisure;
    }
    return TaskCategory.other;
  }

  static TaskPriority _detectPriority(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('urgent') ||
        lower.contains('exam') ||
        lower.contains('deadline') ||
        lower.contains('asap')) {
      return TaskPriority.urgent;
    }
    if (lower.contains('gym') ||
        lower.contains('study') ||
        lower.contains('meeting') ||
        lower.contains('work') ||
        lower.contains('interview')) {
      return TaskPriority.high;
    }
    if (lower.contains('movie') ||
        lower.contains('game') ||
        lower.contains('relax') ||
        lower.contains('break')) {
      return TaskPriority.low;
    }
    return TaskPriority.medium;
  }

  static int _calculateDuration(TimeOfDay start, TimeOfDay? end) {
    if (end == null) return 60; // Default 1 hour
    final sMin = start.hour * 60 + start.minute;
    final eMin = end.hour * 60 + end.minute;
    if (eMin > sMin) return eMin - sMin;
    return 60;
  }

  static int _calculateXp(TaskCategory category, TaskPriority priority) {
    int base = 50;
    if (category == TaskCategory.study || category == TaskCategory.gym) base += 25;
    if (priority == TaskPriority.high) base += 25;
    if (priority == TaskPriority.urgent) base += 50;
    return base;
  }
}
