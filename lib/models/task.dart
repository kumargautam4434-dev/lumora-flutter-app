import 'dart:convert';

class Task {
  final String id;
  String title;
  String project;
  DateTime date;
  String startTime;
  String duration;
  int priority; // 0=low, 1=medium, 2=high
  bool done;
  String notes;
  final DateTime createdAt;

  Task({
    String? id,
    required this.title,
    this.project = '',
    required this.date,
    this.startTime = '',
    this.duration = '',
    this.priority = 0,
    this.done = false,
    this.notes = '',
    DateTime? createdAt,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now();

  Task copyWith({
    String? title,
    String? project,
    DateTime? date,
    String? startTime,
    String? duration,
    int? priority,
    bool? done,
    String? notes,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      project: project ?? this.project,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      duration: duration ?? this.duration,
      priority: priority ?? this.priority,
      done: done ?? this.done,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'project': project,
        'date': date.toIso8601String(),
        'startTime': startTime,
        'duration': duration,
        'priority': priority,
        'done': done,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Task.fromMap(Map<String, dynamic> m) => Task(
        id: m['id'] as String,
        title: m['title'] as String,
        project: m['project'] as String? ?? '',
        date: DateTime.parse(m['date'] as String),
        startTime: m['startTime'] as String? ?? '',
        duration: m['duration'] as String? ?? '',
        priority: m['priority'] as int? ?? 0,
        done: m['done'] as bool? ?? false,
        notes: m['notes'] as String? ?? '',
        createdAt: m['createdAt'] != null
            ? DateTime.parse(m['createdAt'] as String)
            : DateTime.now(),
      );

  String toJson() => jsonEncode(toMap());
  factory Task.fromJson(String source) =>
      Task.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
