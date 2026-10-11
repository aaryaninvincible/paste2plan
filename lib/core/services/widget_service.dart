import 'dart:developer';
import 'package:home_widget/home_widget.dart';
import '../../models/daily_plan.dart';
import '../utils/date_time_utils.dart';

class WidgetService {
  static final WidgetService _instance = WidgetService._internal();
  factory WidgetService() => _instance;
  WidgetService._internal();

  static const String appGroupId = 'group.com.paste2plan.app';
  static const String androidWidgetProvider = 'Paste2PlanWidgetProvider';

  Future<void> init() async {
    await HomeWidget.setAppGroupId(appGroupId);
  }

  /// Updates all home screen widgets with the latest daily plan status
  Future<void> updateAllWidgets(DailyPlan? currentPlan, {int streakDays = 7}) async {
    try {
      if (currentPlan == null || currentPlan.tasks.isEmpty) {
        await HomeWidget.saveWidgetData<String>('next_task_title', 'No active schedule');
        await HomeWidget.saveWidgetData<String>('next_task_time', 'Paste a plan to get started');
        await HomeWidget.saveWidgetData<String>('daily_progress', '0% Done');
        await HomeWidget.saveWidgetData<String>('streak_info', '🔥 $streakDays Day Streak');
      } else {
        final nextTask = currentPlan.nextUpcomingTask;
        final progressPct = (currentPlan.completionPercentage * 100).toInt();
        final remaining = currentPlan.remainingTasksCount;

        if (nextTask != null) {
          await HomeWidget.saveWidgetData<String>('next_task_title', nextTask.title);
          final timeStr = "🕒 ${DateTimeUtils.formatTimeOfDay(nextTask.startTime)}${nextTask.endTime != null ? ' - ${DateTimeUtils.formatTimeOfDay(nextTask.endTime!)}' : ''}";
          await HomeWidget.saveWidgetData<String>('next_task_time', timeStr);
        } else {
          await HomeWidget.saveWidgetData<String>('next_task_title', 'All tasks completed! 🎉');
          await HomeWidget.saveWidgetData<String>('next_task_time', 'Great job today!');
        }

        await HomeWidget.saveWidgetData<String>('daily_progress', '$progressPct% Done');
        await HomeWidget.saveWidgetData<String>('streak_info', '🔥 $streakDays Day Streak • $remaining Left');
      }

      await HomeWidget.updateWidget(
        name: androidWidgetProvider,
        androidName: androidWidgetProvider,
      );

      log("Home screen widgets updated successfully!");
    } catch (e) {
      log("Error updating home widgets: $e");
    }
  }
}
