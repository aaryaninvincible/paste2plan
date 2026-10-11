class UserStats {
  final int totalXp;
  final int level;
  final int currentStreakDays;
  final int bestStreakDays;
  final int completedTasksCount;
  final int focusMinutesTotal;
  final List<String> unlockedBadges;

  UserStats({
    this.totalXp = 450,
    this.level = 3,
    this.currentStreakDays = 7,
    this.bestStreakDays = 14,
    this.completedTasksCount = 42,
    this.focusMinutesTotal = 380,
    this.unlockedBadges = const [
      'Early Bird',
      'Prompt Master',
      'AI Strategist',
      'Streak Runner',
    ],
  });

  String get rankTitle {
    if (level < 2) return 'Rookie Planner';
    if (level < 5) return 'Schedule Architect';
    if (level < 10) return 'Execution Master';
    if (level < 20) return 'Time Lord';
    return 'Productivity Grandmaster';
  }

  int get xpForNextLevel => level * 250;
  int get currentLevelXp => totalXp % 250;
  double get levelProgress => (currentLevelXp / 250).clamp(0.0, 1.0);

  UserStats copyWith({
    int? totalXp,
    int? level,
    int? currentStreakDays,
    int? bestStreakDays,
    int? completedTasksCount,
    int? focusMinutesTotal,
    List<String>? unlockedBadges,
  }) {
    return UserStats(
      totalXp: totalXp ?? this.totalXp,
      level: level ?? this.level,
      currentStreakDays: currentStreakDays ?? this.currentStreakDays,
      bestStreakDays: bestStreakDays ?? this.bestStreakDays,
      completedTasksCount: completedTasksCount ?? this.completedTasksCount,
      focusMinutesTotal: focusMinutesTotal ?? this.focusMinutesTotal,
      unlockedBadges: unlockedBadges ?? this.unlockedBadges,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalXp': totalXp,
      'level': level,
      'currentStreakDays': currentStreakDays,
      'bestStreakDays': bestStreakDays,
      'completedTasksCount': completedTasksCount,
      'focusMinutesTotal': focusMinutesTotal,
      'unlockedBadges': unlockedBadges,
    };
  }

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      totalXp: json['totalXp'] as int? ?? 450,
      level: json['level'] as int? ?? 3,
      currentStreakDays: json['currentStreakDays'] as int? ?? 7,
      bestStreakDays: json['bestStreakDays'] as int? ?? 14,
      completedTasksCount: json['completedTasksCount'] as int? ?? 42,
      focusMinutesTotal: json['focusMinutesTotal'] as int? ?? 380,
      unlockedBadges: (json['unlockedBadges'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          ['Early Bird', 'Prompt Master'],
    );
  }
}
