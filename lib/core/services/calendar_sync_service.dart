import 'dart:developer';
import 'package:device_calendar/device_calendar.dart';
import '../../models/task_item.dart';
import '../utils/date_time_utils.dart';

class CalendarSyncService {
  static final CalendarSyncService _instance = CalendarSyncService._internal();
  factory CalendarSyncService() => _instance;
  CalendarSyncService._internal();

  final DeviceCalendarPlugin _deviceCalendarPlugin = DeviceCalendarPlugin();

  /// Syncs a list of tasks into the device default calendar
  Future<bool> syncTasksToCalendar(List<TaskItem> tasks, {String calendarTitle = "Paste2Plan Schedule"}) async {
    try {
      var permissionsGranted = await _deviceCalendarPlugin.hasPermissions();
      if (permissionsGranted.isSuccess && !permissionsGranted.data!) {
        permissionsGranted = await _deviceCalendarPlugin.requestPermissions();
        if (!permissionsGranted.isSuccess || !permissionsGranted.data!) {
          log("Calendar permission denied");
          return false;
        }
      }

      final calendarsResult = await _deviceCalendarPlugin.retrieveCalendars();
      if (!calendarsResult.isSuccess || calendarsResult.data == null || calendarsResult.data!.isEmpty) {
        log("No calendars found on device");
        return false;
      }

      // Pick writable primary calendar
      final calendar = calendarsResult.data!.firstWhere(
        (c) => !(c.isReadOnly ?? false),
        orElse: () => calendarsResult.data!.first,
      );

      for (final task in tasks) {
        final startDateTime = DateTimeUtils.combineDateAndTime(task.scheduledDate, task.startTime);
        final endDateTime = task.endTime != null
            ? DateTimeUtils.combineDateAndTime(task.scheduledDate, task.endTime!)
            : startDateTime.add(Duration(minutes: task.durationMinutes));

        final event = Event(
          calendar.id,
          title: task.title,
          start: TZDateTime.from(startDateTime, local),
          end: TZDateTime.from(endDateTime, local),
          description: "Auto-synced from Paste2Plan • ${task.category.name.toUpperCase()} • Priority: ${task.priority.name.toUpperCase()}",
        );

        await _deviceCalendarPlugin.createOrUpdateEvent(event);
      }

      log("Successfully synced ${tasks.length} tasks to calendar: ${calendar.name}");
      return true;
    } catch (e) {
      log("Error syncing to calendar: $e");
      return false;
    }
  }
}
