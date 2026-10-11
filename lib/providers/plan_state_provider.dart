import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/services/alarm_service.dart';
import '../../core/services/calendar_sync_service.dart';
import '../../core/services/gemini_ai_service.dart';
import '../../core/services/local_storage_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/widget_service.dart';
import '../../core/utils/schedule_parser.dart';
import '../../models/daily_plan.dart';
import '../../models/task_item.dart';
import 'gamification_provider.dart';

class PlanState {
  final String rawText;
  final List<TaskItem> parsedTasks;
  final bool isParsing;
  final bool isGenerating;
  final String? errorMessage;
  final DailyPlan? activePlan;
  final List<DailyPlan> savedPlans;

  const PlanState({
    this.rawText = '',
    this.parsedTasks = const [],
    this.isParsing = false,
    this.isGenerating = false,
    this.errorMessage,
    this.activePlan,
    this.savedPlans = const [],
  });

  PlanState copyWith({
    String? rawText,
    List<TaskItem>? parsedTasks,
    bool? isParsing,
    bool? isGenerating,
    String? errorMessage,
    DailyPlan? activePlan,
    List<DailyPlan>? savedPlans,
  }) {
    return PlanState(
      rawText: rawText ?? this.rawText,
      parsedTasks: parsedTasks ?? this.parsedTasks,
      isParsing: isParsing ?? this.isParsing,
      isGenerating: isGenerating ?? this.isGenerating,
      errorMessage: errorMessage,
      activePlan: activePlan ?? this.activePlan,
      savedPlans: savedPlans ?? this.savedPlans,
    );
  }
}

class PlanNotifier extends StateNotifier<PlanState> {
  final Ref ref;
  static const _uuid = Uuid();

  PlanNotifier(this.ref) : super(const PlanState()) {
    _loadInitialData();
  }

  void _loadInitialData() {
    final active = LocalStorageService().loadCurrentPlan();
    final saved = LocalStorageService().loadSavedPlans();
    state = state.copyWith(activePlan: active, savedPlans: saved);

    if (active != null) {
      WidgetService().updateAllWidgets(active);
    }
  }

  void setRawText(String text) {
    state = state.copyWith(rawText: text);
  }

  /// Trigger schedule parsing (AI or offline regex)
  Future<void> parseInputText({bool useGemini = false, DateTime? targetDate}) async {
    if (state.rawText.trim().isEmpty) return;

    state = state.copyWith(isParsing: true, errorMessage: null);

    try {
      List<TaskItem> tasks;
      if (useGemini) {
        tasks = await GeminiAIService().parseScheduleWithAI(
          state.rawText,
          targetDate: targetDate,
        );
      } else {
        tasks = ScheduleParser.parseText(state.rawText, targetDate: targetDate);
      }

      state = state.copyWith(parsedTasks: tasks, isParsing: false);
    } catch (e) {
      state = state.copyWith(
        isParsing: false,
        errorMessage: "Could not parse schedule. Please check format.",
      );
    }
  }

  /// Update a parsed task in the editor before generating
  void updateParsedTask(int index, TaskItem updated) {
    final list = List<TaskItem>.from(state.parsedTasks);
    if (index >= 0 && index < list.length) {
      list[index] = updated;
      state = state.copyWith(parsedTasks: list);
    }
  }

  /// Remove a parsed task
  void removeParsedTask(int index) {
    final list = List<TaskItem>.from(state.parsedTasks);
    if (index >= 0 && index < list.length) {
      list.removeAt(index);
      state = state.copyWith(parsedTasks: list);
    }
  }

  /// Add a new blank task
  void addParsedTask(TaskItem item) {
    final list = List<TaskItem>.from(state.parsedTasks)..add(item);
    state = state.copyWith(parsedTasks: list);
  }

  /// THE CORE USP: "Generate Plan"
  /// Automatically creates: Alarms, Notifications, Widgets, Calendar Events & Saves to Storage
  Future<bool> generateAndActivatePlan({
    required String title,
    bool syncCalendar = false,
  }) async {
    if (state.parsedTasks.isEmpty) return false;

    state = state.copyWith(isGenerating: true);

    try {
      final newPlan = DailyPlan(
        id: _uuid.v4(),
        title: title.isNotEmpty ? title : "Daily Schedule (${state.parsedTasks.length} Tasks)",
        rawInputText: state.rawText,
        tasks: state.parsedTasks,
        createdAt: DateTime.now(),
        planDate: DateTime.now(),
      );

      // 1. Batch Schedule Alarms
      await AlarmService().scheduleBatchAlarms(newPlan.tasks);

      // 2. Schedule Calendar sync if requested
      if (syncCalendar) {
        await CalendarSyncService().syncTasksToCalendar(newPlan.tasks);
      }

      // 3. Update Home Screen Widgets
      await WidgetService().updateAllWidgets(newPlan);

      // 4. Save to Local Storage
      await LocalStorageService().saveCurrentPlan(newPlan);
      final updatedSaved = List<DailyPlan>.from(state.savedPlans)..insert(0, newPlan);
      await LocalStorageService().savePlansList(updatedSaved);

      // 5. Send confirmation notification
      await NotificationService().showInstantNotification(
        id: 9999,
        title: "✨ Plan Generated Successfully!",
        body: "${newPlan.tasks.length} alarms and smart reminders are now active for today.",
      );

      // 6. Award XP
      ref.read(gamificationProvider.notifier).awardXp(100, reason: "Generated New Plan");

      state = state.copyWith(
        activePlan: newPlan,
        savedPlans: updatedSaved,
        isGenerating: false,
        rawText: '',
        parsedTasks: [],
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isGenerating: false,
        errorMessage: "Error generating plan: $e",
      );
      return false;
    }
  }

  /// Toggle task completion in the active plan
  Future<void> toggleTaskCompletion(String taskId, bool isCompleted) async {
    if (state.activePlan == null) return;

    final updatedTasks = state.activePlan!.tasks.map((task) {
      if (task.id == taskId) {
        return task.copyWith(isCompleted: isCompleted);
      }
      return task;
    }).toList();

    final updatedPlan = state.activePlan!.copyWith(tasks: updatedTasks);

    await LocalStorageService().saveCurrentPlan(updatedPlan);
    await WidgetService().updateAllWidgets(updatedPlan);

    state = state.copyWith(activePlan: updatedPlan);

    if (isCompleted) {
      final task = updatedTasks.firstWhere((t) => t.id == taskId);
      ref.read(gamificationProvider.notifier).awardXp(task.xpReward, reason: "Completed ${task.title}");
    }
  }

  /// Smart Rescheduling of a task
  Future<void> rescheduleTask(String taskId, TimeOfDay newStartTime) async {
    if (state.activePlan == null) return;

    final tasks = state.activePlan!.tasks;
    final targetIndex = tasks.indexWhere((t) => t.id == taskId);
    if (targetIndex == -1) return;

    final target = tasks[targetIndex];
    final updatedTarget = target.copyWith(startTime: newStartTime);

    // Reschedule alarm
    await AlarmService().cancelTaskAlarm(target);
    await AlarmService().scheduleTaskAlarm(updatedTarget);

    final updatedTasks = List<TaskItem>.from(tasks);
    updatedTasks[targetIndex] = updatedTarget;

    final updatedPlan = state.activePlan!.copyWith(tasks: updatedTasks);
    await LocalStorageService().saveCurrentPlan(updatedPlan);
    await WidgetService().updateAllWidgets(updatedPlan);

    state = state.copyWith(activePlan: updatedPlan);
  }
}

final planStateProvider = StateNotifierProvider<PlanNotifier, PlanState>((ref) {
  return PlanNotifier(ref);
});
