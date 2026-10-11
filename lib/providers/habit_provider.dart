import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/services/local_storage_service.dart';
import '../../models/habit_item.dart';
import '../../models/task_item.dart';
import 'gamification_provider.dart';

class HabitNotifier extends StateNotifier<List<HabitItem>> {
  final Ref ref;
  static const _uuid = Uuid();

  HabitNotifier(this.ref) : super([]) {
    _loadHabits();
  }

  void _loadHabits() {
    final list = LocalStorageService().loadHabits();
    if (list.isNotEmpty) {
      state = list;
    } else {
      // Default initial habits
      final defaultHabits = [
        HabitItem(
          id: _uuid.v4(),
          title: "Drink 2L Water",
          description: "Stay hydrated throughout work sessions",
          category: TaskCategory.health,
          currentStreak: 5,
          bestStreak: 12,
        ),
        HabitItem(
          id: _uuid.v4(),
          title: "Morning 30m Workout",
          description: "High energy cardio or weights",
          category: TaskCategory.gym,
          currentStreak: 7,
          bestStreak: 14,
        ),
        HabitItem(
          id: _uuid.v4(),
          title: "Study AI / System Design",
          description: "Consistent 45 min deep learning",
          category: TaskCategory.study,
          currentStreak: 4,
          bestStreak: 9,
        ),
      ];
      state = defaultHabits;
      LocalStorageService().saveHabits(defaultHabits);
    }
  }

  void toggleHabitToday(String habitId) {
    final now = DateTime.now();
    final todayKey = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    final updated = state.map((habit) {
      if (habit.id == habitId) {
        final list = List<String>.from(habit.completedDates);
        final isCompleted = list.contains(todayKey);
        int streak = habit.currentStreak;

        if (isCompleted) {
          list.remove(todayKey);
          streak = (streak - 1).clamp(0, 9999);
        } else {
          list.add(todayKey);
          streak += 1;
          ref.read(gamificationProvider.notifier).awardXp(habit.xpReward, reason: "Habit ${habit.title}");
        }

        final best = streak > habit.bestStreak ? streak : habit.bestStreak;

        return habit.copyWith(
          completedDates: list,
          currentStreak: streak,
          bestStreak: best,
        );
      }
      return habit;
    }).toList();

    state = updated;
    LocalStorageService().saveHabits(updated);
  }

  void addHabit({
    required String title,
    required String description,
    required TaskCategory category,
    required String reminderTime,
  }) {
    final newHabit = HabitItem(
      id: _uuid.v4(),
      title: title,
      description: description,
      category: category,
      reminderTime: reminderTime,
    );

    final list = List<HabitItem>.from(state)..add(newHabit);
    state = list;
    LocalStorageService().saveHabits(list);
  }

  void deleteHabit(String id) {
    final list = state.where((h) => h.id != id).toList();
    state = list;
    LocalStorageService().saveHabits(list);
  }
}

final habitProvider = StateNotifierProvider<HabitNotifier, List<HabitItem>>((ref) {
  return HabitNotifier(ref);
});
