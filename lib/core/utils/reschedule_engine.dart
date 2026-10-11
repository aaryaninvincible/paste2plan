import 'package:flutter/material.dart';
import '../../models/task_item.dart';

class RescheduleEngine {
  /// Shifts a missed task to a new start time and automatically shifts following tasks to avoid overlapping
  static List<TaskItem> shiftAndAdjustSubsequentTasks({
    required List<TaskItem> allTasks,
    required String targetTaskId,
    required TimeOfDay newStartTime,
    int bufferMinutes = 10,
  }) {
    final List<TaskItem> result = List.from(allTasks);
    final targetIndex = result.indexWhere((t) => t.id == targetTaskId);
    if (targetIndex == -1) return result;

    var currentStartMinutes = newStartTime.hour * 60 + newStartTime.minute;

    for (var i = targetIndex; i < result.length; i++) {
      final task = result[i];
      final duration = task.durationMinutes > 0 ? task.durationMinutes : 60;
      
      final newStartHour = (currentStartMinutes ~/ 60) % 24;
      final newStartMin = currentStartMinutes % 60;
      final newStart = TimeOfDay(hour: newStartHour, minute: newStartMin);

      final newEndMinutes = currentStartMinutes + duration;
      final newEndHour = (newEndMinutes ~/ 60) % 24;
      final newEndMin = newEndMinutes % 60;
      final newEnd = TimeOfDay(hour: newEndHour, minute: newEndMin);

      result[i] = task.copyWith(
        startTime: newStart,
        endTime: newEnd,
      );

      // Advance start time for subsequent task with buffer
      currentStartMinutes = newEndMinutes + bufferMinutes;
    }

    return result;
  }

  /// Automatically finds the next free time slot today for a rescheduled task
  static TimeOfDay findNextAvailableSlot(List<TaskItem> tasks, {int durationNeeded = 60}) {
    final now = DateTime.now();
    var cursorMinutes = (now.hour * 60 + now.minute) + 15; // 15 min buffer from now
    
    // Sort tasks by start time
    final sorted = List<TaskItem>.from(tasks)
      ..sort((a, b) => (a.startTime.hour * 60 + a.startTime.minute)
          .compareTo(b.startTime.hour * 60 + b.startTime.minute));

    for (final task in sorted) {
      if (task.isCompleted) continue;
      final taskStart = task.startTime.hour * 60 + task.startTime.minute;
      final taskEnd = taskStart + task.durationMinutes;

      if (cursorMinutes + durationNeeded <= taskStart) {
        // Fits before this task!
        return TimeOfDay(hour: (cursorMinutes ~/ 60) % 24, minute: cursorMinutes % 60);
      }

      if (cursorMinutes < taskEnd) {
        cursorMinutes = taskEnd + 15; // Move cursor past this task
      }
    }

    // Default to cursor
    return TimeOfDay(hour: (cursorMinutes ~/ 60) % 24, minute: cursorMinutes % 60);
  }
}
