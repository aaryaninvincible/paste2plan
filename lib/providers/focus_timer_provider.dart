import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/notification_service.dart';
import 'gamification_provider.dart';

class FocusTimerState {
  final int totalSeconds;
  final int remainingSeconds;
  final bool isRunning;
  final bool isPaused;
  final String activeTaskTitle;
  final bool isDndActive;
  final int completedSessions;

  const FocusTimerState({
    this.totalSeconds = 25 * 60,
    this.remainingSeconds = 25 * 60,
    this.isRunning = false,
    this.isPaused = false,
    this.activeTaskTitle = 'Deep Focus Session',
    this.isDndActive = false,
    this.completedSessions = 3,
  });

  double get progress => totalSeconds > 0 ? (totalSeconds - remainingSeconds) / totalSeconds : 0.0;
  String get formattedTime {
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  FocusTimerState copyWith({
    int? totalSeconds,
    int? remainingSeconds,
    bool? isRunning,
    bool? isPaused,
    String? activeTaskTitle,
    bool? isDndActive,
    int? completedSessions,
  }) {
    return FocusTimerState(
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      activeTaskTitle: activeTaskTitle ?? this.activeTaskTitle,
      isDndActive: isDndActive ?? this.isDndActive,
      completedSessions: completedSessions ?? this.completedSessions,
    );
  }
}

class FocusTimerNotifier extends StateNotifier<FocusTimerState> {
  final Ref ref;
  Timer? _timer;

  FocusTimerNotifier(this.ref) : super(const FocusTimerState());

  void startFocusSession({String taskTitle = 'Deep Focus Session', int minutes = 25}) {
    _timer?.cancel();
    final totalSec = minutes * 60;
    state = state.copyWith(
      totalSeconds: totalSec,
      remainingSeconds: totalSec,
      isRunning: true,
      isPaused: false,
      activeTaskTitle: taskTitle,
      isDndActive: true,
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds > 0) {
        state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      } else {
        _finishSession();
      }
    });
  }

  void togglePause() {
    if (state.isPaused) {
      state = state.copyWith(isPaused: false);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (state.remainingSeconds > 0) {
          state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
        } else {
          _finishSession();
        }
      });
    } else {
      _timer?.cancel();
      state = state.copyWith(isPaused: true);
    }
  }

  void stopSession() {
    _timer?.cancel();
    state = state.copyWith(
      isRunning: false,
      isPaused: false,
      remainingSeconds: state.totalSeconds,
      isDndActive: false,
    );
  }

  void _finishSession() {
    _timer?.cancel();
    final minutesDone = state.totalSeconds ~/ 60;
    ref.read(gamificationProvider.notifier).awardXp(50, reason: "Completed Focus Session");
    ref.read(gamificationProvider.notifier).addFocusMinutes(minutesDone);

    NotificationService().showInstantNotification(
      id: 7777,
      title: "🎯 Focus Session Complete!",
      body: "Great job completing $minutesDone minutes of ${state.activeTaskTitle} (+50 XP).",
    );

    state = state.copyWith(
      isRunning: false,
      isPaused: false,
      completedSessions: state.completedSessions + 1,
      isDndActive: false,
      remainingSeconds: state.totalSeconds,
    );
  }

  void toggleDnd() {
    state = state.copyWith(isDndActive: !state.isDndActive);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final focusTimerProvider = StateNotifierProvider<FocusTimerNotifier, FocusTimerState>((ref) {
  return FocusTimerNotifier(ref);
});
