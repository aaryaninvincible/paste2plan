import 'task_item.dart';

class HabitItem {
  final String id;
  final String title;
  final String description;
  final TaskCategory category;
  final int targetDaysPerWeek;
  final int currentStreak;
  final int bestStreak;
  final List<String> completedDates; // YYYY-MM-DD strings
  final int xpReward;
  final String reminderTime; // e.g. "07:00 AM"

  HabitItem({
    required this.id,
    required this.title,
    this.description = '',
    this.category = TaskCategory.health,
    this.targetDaysPerWeek = 7,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.completedDates = const [],
    this.xpReward = 75,
    this.reminderTime = '08:00 AM',
  });

  bool isCompletedOnDate(DateTime date) {
    final key = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    return completedDates.contains(key);
  }

  bool get isCompletedToday {
    return isCompletedOnDate(DateTime.now());
  }

  HabitItem copyWith({
    String? id,
    String? title,
    String? description,
    TaskCategory? category,
    int? targetDaysPerWeek,
    int? currentStreak,
    int? bestStreak,
    List<String>? completedDates,
    int? xpReward,
    String? reminderTime,
  }) {
    return HabitItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      targetDaysPerWeek: targetDaysPerWeek ?? this.targetDaysPerWeek,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      completedDates: completedDates ?? this.completedDates,
      xpReward: xpReward ?? this.xpReward,
      reminderTime: reminderTime ?? this.reminderTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.name,
      'targetDaysPerWeek': targetDaysPerWeek,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'completedDates': completedDates,
      'xpReward': xpReward,
      'reminderTime': reminderTime,
    };
  }

  factory HabitItem.fromJson(Map<String, dynamic> json) {
    return HabitItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      category: TaskCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => TaskCategory.health,
      ),
      targetDaysPerWeek: json['targetDaysPerWeek'] as int? ?? 7,
      currentStreak: json['currentStreak'] as int? ?? 0,
      bestStreak: json['bestStreak'] as int? ?? 0,
      completedDates: (json['completedDates'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      xpReward: json['xpReward'] as int? ?? 75,
      reminderTime: json['reminderTime'] as String? ?? '08:00 AM',
    );
  }
}
