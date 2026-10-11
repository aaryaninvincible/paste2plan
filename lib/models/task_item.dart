import 'package:flutter/material.dart';

enum TaskPriority { low, medium, high, urgent }

enum TaskCategory {
  study,
  gym,
  work,
  sleep,
  meal,
  meeting,
  health,
  leisure,
  other
}

class TaskItem {
  final String id;
  final String title;
  final TimeOfDay startTime;
  final TimeOfDay? endTime;
  final int durationMinutes;
  final TaskCategory category;
  final TaskPriority priority;
  final String soundTone;
  final bool isAlarmEnabled;
  final bool isNotificationEnabled;
  final bool isCompleted;
  final bool isRecurring;
  final List<int> recurrenceDays; // 1 = Mon, 7 = Sun
  final int xpReward;
  final String? notes;
  final DateTime scheduledDate;

  TaskItem({
    required this.id,
    required this.title,
    required this.startTime,
    this.endTime,
    this.durationMinutes = 60,
    this.category = TaskCategory.other,
    this.priority = TaskPriority.medium,
    this.soundTone = 'resource://raw/res_sound_default',
    this.isAlarmEnabled = true,
    this.isNotificationEnabled = true,
    this.isCompleted = false,
    this.isRecurring = false,
    this.recurrenceDays = const [],
    this.xpReward = 50,
    this.notes,
    DateTime? scheduledDate,
  }) : scheduledDate = scheduledDate ?? DateTime.now();

  TaskItem copyWith({
    String? id,
    String? title,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    int? durationMinutes,
    TaskCategory? category,
    TaskPriority? priority,
    String? soundTone,
    bool? isAlarmEnabled,
    bool? isNotificationEnabled,
    bool? isCompleted,
    bool? isRecurring,
    List<int>? recurrenceDays,
    int? xpReward,
    String? notes,
    DateTime? scheduledDate,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      soundTone: soundTone ?? this.soundTone,
      isAlarmEnabled: isAlarmEnabled ?? this.isAlarmEnabled,
      isNotificationEnabled: isNotificationEnabled ?? this.isNotificationEnabled,
      isCompleted: isCompleted ?? this.isCompleted,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrenceDays: recurrenceDays ?? this.recurrenceDays,
      xpReward: xpReward ?? this.xpReward,
      notes: notes ?? this.notes,
      scheduledDate: scheduledDate ?? this.scheduledDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'startHour': startTime.hour,
      'startMinute': startTime.minute,
      'endHour': endTime?.hour,
      'endMinute': endTime?.minute,
      'durationMinutes': durationMinutes,
      'category': category.name,
      'priority': priority.name,
      'soundTone': soundTone,
      'isAlarmEnabled': isAlarmEnabled,
      'isNotificationEnabled': isNotificationEnabled,
      'isCompleted': isCompleted,
      'isRecurring': isRecurring,
      'recurrenceDays': recurrenceDays,
      'xpReward': xpReward,
      'notes': notes,
      'scheduledDate': scheduledDate.toIso8601String(),
    };
  }

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id'] as String,
      title: json['title'] as String,
      startTime: TimeOfDay(
        hour: json['startHour'] as int,
        minute: json['startMinute'] as int,
      ),
      endTime: json['endHour'] != null
          ? TimeOfDay(
              hour: json['endHour'] as int,
              minute: json['endMinute'] as int,
            )
          : null,
      durationMinutes: json['durationMinutes'] as int? ?? 60,
      category: TaskCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => TaskCategory.other,
      ),
      priority: TaskPriority.values.firstWhere(
        (p) => p.name == json['priority'],
        orElse: () => TaskPriority.medium,
      ),
      soundTone: json['soundTone'] as String? ?? 'resource://raw/res_sound_default',
      isAlarmEnabled: json['isAlarmEnabled'] as bool? ?? true,
      isNotificationEnabled: json['isNotificationEnabled'] as bool? ?? true,
      isCompleted: json['isCompleted'] as bool? ?? false,
      isRecurring: json['isRecurring'] as bool? ?? false,
      recurrenceDays: (json['recurrenceDays'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          [],
      xpReward: json['xpReward'] as int? ?? 50,
      notes: json['notes'] as String?,
      scheduledDate: json['scheduledDate'] != null
          ? DateTime.parse(json['scheduledDate'] as String)
          : DateTime.now(),
    );
  }
}
