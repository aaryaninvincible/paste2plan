class FocusSession {
  final String id;
  final String taskTitle;
  final int durationMinutes;
  final DateTime startedAt;
  final bool isCompleted;

  FocusSession({
    required this.id,
    required this.taskTitle,
    required this.durationMinutes,
    required this.startedAt,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'taskTitle': taskTitle,
      'durationMinutes': durationMinutes,
      'startedAt': startedAt.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory FocusSession.fromJson(Map<String, dynamic> json) {
    return FocusSession(
      id: json['id'] as String,
      taskTitle: json['taskTitle'] as String,
      durationMinutes: json['durationMinutes'] as int,
      startedAt: DateTime.parse(json['startedAt'] as String),
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}
