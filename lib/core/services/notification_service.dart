import 'dart:developer';
import 'package:awesome_notifications/awesome_notifications.dart';
import '../constants/app_colors.dart';
import '../constants/sound_constants.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> initialize() async {
    await AwesomeNotifications().initialize(
      null, // default app icon
      [
        NotificationChannel(
          channelKey: SoundConstants.channelAlarms,
          channelName: 'Smart Schedule Alarms',
          channelDescription: 'High-priority full-screen alarms with customized activity sounds',
          defaultColor: AppColors.primary,
          ledColor: AppColors.accentCyan,
          importance: NotificationImportance.Max,
          channelShowBadge: true,
          locked: true,
          defaultRingtoneType: DefaultRingtoneType.Alarm,
          playSound: true,
          enableVibration: true,
          criticalAlerts: true,
        ),
        NotificationChannel(
          channelKey: SoundConstants.channelReminders,
          channelName: 'Smart Schedule Reminders',
          channelDescription: 'Upcoming task nudges and rich notifications',
          defaultColor: AppColors.accentTeal,
          importance: NotificationImportance.High,
          channelShowBadge: true,
          playSound: true,
        ),
        NotificationChannel(
          channelKey: SoundConstants.channelHabits,
          channelName: 'Daily Habit Reminders',
          channelDescription: 'Streaks and daily habit tracking nudges',
          defaultColor: AppColors.accentAmber,
          importance: NotificationImportance.Default,
          playSound: true,
        ),
        NotificationChannel(
          channelKey: SoundConstants.channelFocus,
          channelName: 'Focus Mode Sessions',
          channelDescription: 'Pomodoro timer progress and completion alerts',
          defaultColor: AppColors.accentViolet,
          importance: NotificationImportance.High,
          playSound: true,
        ),
      ],
      debug: false,
    );

    // Request permissions
    await requestPermissions();

    // Listen to notification action buttons (Complete, Snooze, Skip, Reschedule)
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceivedMethod,
      onNotificationCreatedMethod: onNotificationCreatedMethod,
      onNotificationDisplayedMethod: onNotificationDisplayedMethod,
      onDismissActionReceivedMethod: onDismissActionReceivedMethod,
    );
  }

  Future<bool> requestPermissions() async {
    final isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (!isAllowed) {
      return await AwesomeNotifications().requestPermissionToSendNotifications();
    }
    return true;
  }

  @pragma("vm:entry-point")
  static Future<void> onNotificationCreatedMethod(ReceivedNotification receivedNotification) async {
    log("Notification created: ${receivedNotification.id}");
  }

  @pragma("vm:entry-point")
  static Future<void> onNotificationDisplayedMethod(ReceivedNotification receivedNotification) async {
    log("Notification displayed: ${receivedNotification.id}");
  }

  @pragma("vm:entry-point")
  static Future<void> onDismissActionReceivedMethod(ReceivedAction receivedAction) async {
    log("Notification dismissed: ${receivedAction.id}");
  }

  @pragma("vm:entry-point")
  static Future<void> onActionReceivedMethod(ReceivedAction receivedAction) async {
    log("Notification action received: ${receivedAction.buttonKeyPressed} for payload: ${receivedAction.payload}");
    final actionKey = receivedAction.buttonKeyPressed;
    final taskId = receivedAction.payload?['taskId'];

    if (actionKey == 'COMPLETE' && taskId != null) {
      log("Task $taskId marked complete via notification action");
    } else if (actionKey == 'SNOOZE_10' && taskId != null) {
      log("Task $taskId snoozed for 10 minutes");
    } else if (actionKey == 'RESCHEDULE' && taskId != null) {
      log("Task $taskId requested smart rescheduling");
    }
  }

  /// Create rich full-screen alarm notification with interactive action buttons
  Future<void> createAlarmNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? soundSource,
    Map<String, String>? payload,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: SoundConstants.channelAlarms,
        title: title,
        body: body,
        category: NotificationCategory.Alarm,
        wakeUpScreen: true,
        fullScreenIntent: true,
        autoDismissible: false,
        payload: payload,
        notificationLayout: NotificationLayout.BigText,
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'COMPLETE',
          label: '✓ Mark Complete',
          actionType: ActionType.SilentAction,
          color: AppColors.accentEmerald,
        ),
        NotificationActionButton(
          key: 'SNOOZE_10',
          label: '⏰ Snooze 10m',
          actionType: ActionType.SilentAction,
          color: AppColors.accentAmber,
        ),
        NotificationActionButton(
          key: 'RESCHEDULE',
          label: '🔄 Reschedule',
          actionType: ActionType.Default,
        ),
      ],
      schedule: NotificationCalendar(
        year: scheduledDate.year,
        month: scheduledDate.month,
        day: scheduledDate.day,
        hour: scheduledDate.hour,
        minute: scheduledDate.minute,
        second: 0,
        millisecond: 0,
        repeats: false,
        preciseAlarm: true,
        allowWhileIdle: true,
      ),
    );
  }

  /// Send instant celebration / streak reminder
  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
    String channelKey = SoundConstants.channelReminders,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: channelKey,
        title: title,
        body: body,
        notificationLayout: NotificationLayout.Default,
      ),
    );
  }

  Future<void> cancelNotification(int id) async {
    await AwesomeNotifications().cancel(id);
  }

  Future<void> cancelAll() async {
    await AwesomeNotifications().cancelAll();
  }
}
