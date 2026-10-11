import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/local_storage_service.dart';
import '../../core/services/notification_service.dart';
import '../../models/user_stats.dart';

class GamificationNotifier extends StateNotifier<UserStats> {
  GamificationNotifier() : super(UserStats()) {
    _loadStats();
  }

  void _loadStats() {
    state = LocalStorageService().loadUserStats();
  }

  void awardXp(int amount, {String? reason}) {
    final oldLevel = state.level;
    final newTotalXp = state.totalXp + amount;
    final newLevel = (newTotalXp ~/ 250) + 1;
    final newCompleted = (reason?.startsWith("Completed") ?? false)
        ? state.completedTasksCount + 1
        : state.completedTasksCount;

    final updated = state.copyWith(
      totalXp: newTotalXp,
      level: newLevel,
      completedTasksCount: newCompleted,
    );

    state = updated;
    LocalStorageService().saveUserStats(updated);

    // If Levelled up, celebrate with notification
    if (newLevel > oldLevel) {
      NotificationService().showInstantNotification(
        id: 8888,
        title: "🎉 Level Up! You reached Level $newLevel",
        body: "New rank: ${updated.rankTitle}! Keep executing your daily routines.",
      );
    }
  }

  void addFocusMinutes(int minutes) {
    final updated = state.copyWith(
      focusMinutesTotal: state.focusMinutesTotal + minutes,
    );
    state = updated;
    LocalStorageService().saveUserStats(updated);
  }
}

final gamificationProvider = StateNotifierProvider<GamificationNotifier, UserStats>((ref) {
  return GamificationNotifier();
});
