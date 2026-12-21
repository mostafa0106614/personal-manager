enum Priority { high, medium, low }

class TaskData {
  final String id;
  final String userId;
  final DateTime createdAt;
  final String title;
  final String? description;
  final DateTime date;
  final Priority priority;
  final bool isCompleted;

  TaskData({
    required this.id,
    required this.userId,
    required this.createdAt,
    required this.title,
    this.description,
    required this.date,
    required this.priority,
    this.isCompleted = false,
  });

  factory TaskData.fromJson(Map<String, dynamic> json) {
    return TaskData(
      id: json['id'],
      userId: json['user_id'],
      createdAt: DateTime.parse(json['created_at']),
      title: json['title'],
      date: DateTime.parse(json['date']),
      priority: Priority.values.byName(json['priority']),
      description: json['description'],
      isCompleted: json['is_completed'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'date': date.toIso8601String().split('T').first,
      'priority': priority.name,
      'is_completed': isCompleted,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }

  TaskData copyWith({
    String? title,
    String? description,
    bool clearDescription = false,
    DateTime? date,
    Priority? priority,
    bool? isCompleted,
  }) {
    return TaskData(
      id: id,
      userId: userId,
      createdAt: createdAt,
      title: title ?? this.title,
      description: clearDescription
          ? null
          : (description ?? this.description),
      date: date ?? this.date,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
