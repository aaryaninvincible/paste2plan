import 'dart:developer';
import '../../models/task_item.dart';
import '../utils/date_time_utils.dart';
import 'notification_service.dart';

class AlarmService {
  static final AlarmService _instance = AlarmService._internal();
  factory AlarmService() => _instance;
  AlarmService._internal();

  Future<void> init() async {
    log("AlarmService initialized");
  }

  /// Schedules alarms for a batch of parsed tasks
  Future<void> scheduleBatchAlarms(List<TaskItem> tasks) async {
    for (final task in tasks) {
      if (task.isAlarmEnabled) {
        await scheduleTaskAlarm(task);
      }
    }
  }

  /// Schedules a single exact alarm with wake lock and customized ringtone
  Future<void> scheduleTaskAlarm(TaskItem task) async {
    final scheduledDateTime = DateTimeUtils.combineDateAndTime(
      task.scheduledDate,
      task.startTime,
    );

    // If time is already passed today, don't schedule or schedule for tomorrow if recurring
    if (scheduledDateTime.isBefore(DateTime.now())) {
      if (task.isRecurring) {
        final tomorrow = scheduledDateTime.add(const Duration(days: 1));
        await _scheduleNotificationAlarm(task, tomorrow);
      }
      return;
    }

    await _scheduleNotificationAlarm(task, scheduledDateTime);
  }

  Future<void> _scheduleNotificationAlarm(TaskItem task, DateTime triggerTime) async {
    // Generate unique int ID from UUID hash
    final int notificationId = task.id.hashCode.abs() % 100000;
    
    await NotificationService().createAlarmNotification(
      id: notificationId,
      title: "⏰ Alarm: ${task.title}",
      body: "Time for ${task.title} (${DateTimeUtils.formatTimeOfDay(task.startTime)})",
      scheduledDate: triggerTime,
      soundSource: task.soundTone,
      payload: {'taskId': task.id, 'category': task.category.name},
    );

    log("Scheduled alarm for ${task.title} at $triggerTime with tone: ${task.soundTone}");
  }

  /// Cancels an alarm by task id
  Future<void> cancelTaskAlarm(TaskItem task) async {
    final int notificationId = task.id.hashCode.abs() % 100000;
    await NotificationService().cancelNotification(notificationId);
    log("Cancelled alarm for ${task.title} (ID: $notificationId)");
  }
}
