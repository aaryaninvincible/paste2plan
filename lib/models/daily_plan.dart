import 'task_item.dart';

class DailyPlan {
  final String id;
  final String title;
  final String rawInputText;
  final List<TaskItem> tasks;
  final DateTime createdAt;
  final DateTime planDate;
  final bool isArchived;

  DailyPlan({
    required this.id,
    required this.title,
    required this.rawInputText,
    required this.tasks,
    required this.createdAt,
    required this.planDate,
    this.isArchived = false,
  });

  double get completionPercentage {
    if (tasks.isEmpty) return 0.0;
    final completedCount = tasks.where((t) => t.isCompleted).length;
    return completedCount / tasks.length;
  }

  int get completedTasksCount => tasks.where((t) => t.isCompleted).length;
  int get remainingTasksCount => tasks.where((t) => !t.isCompleted).length;

  TaskItem? get nextUpcomingTask {
    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;
    final uncompleted = tasks.where((t) => !t.isCompleted).toList();
    
    uncompleted.sort((a, b) {
      final aMinutes = a.startTime.hour * 60 + a.startTime.minute;
      final bMinutes = b.startTime.hour * 60 + b.startTime.minute;
      return aMinutes.compareTo(bMinutes);
    });

    for (final task in uncompleted) {
      final taskMinutes = task.startTime.hour * 60 + task.startTime.minute;
      if (taskMinutes >= currentMinutes) {
        return task;
      }
    }
    return uncompleted.isNotEmpty ? uncompleted.first : null;
  }

  DailyPlan copyWith({
    String? id,
    String? title,
    String? rawInputText,
    List<TaskItem>? tasks,
    DateTime? createdAt,
    DateTime? planDate,
    bool? isArchived,
  }) {
    return DailyPlan(
      id: id ?? this.id,
      title: title ?? this.title,
      rawInputText: rawInputText ?? this.rawInputText,
      tasks: tasks ?? this.tasks,
      createdAt: createdAt ?? this.createdAt,
      planDate: planDate ?? this.planDate,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'rawInputText': rawInputText,
      'tasks': tasks.map((t) => t.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'planDate': planDate.toIso8601String(),
      'isArchived': isArchived,
    };
  }

  factory DailyPlan.fromJson(Map<String, dynamic> json) {
    return DailyPlan(
      id: json['id'] as String,
      title: json['title'] as String,
      rawInputText: json['rawInputText'] as String,
      tasks: (json['tasks'] as List<dynamic>)
          .map((item) => TaskItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      planDate: DateTime.parse(json['planDate'] as String),
      isArchived: json['isArchived'] as bool? ?? false,
    );
  }
}
