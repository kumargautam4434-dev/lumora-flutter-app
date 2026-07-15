import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';

class TaskProvider extends ChangeNotifier {
  static const _boxName = 'tasks_v1';
  late Box<String> _box;

  Future<void> init() async {
    _box = await Hive.openBox<String>(_boxName);
  }

  // ── Read ────────────────────────────────────────────────────────────────

  List<Task> get allTasks {
    return _box.values
        .map((s) => Task.fromJson(s))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<Task> tasksForDate(DateTime date) {
    return _box.values
        .map((s) => Task.fromJson(s))
        .where((t) =>
            t.date.year == date.year &&
            t.date.month == date.month &&
            t.date.day == date.day)
        .toList()
      ..sort((a, b) {
        if (a.startTime.isEmpty && b.startTime.isEmpty) return 0;
        if (a.startTime.isEmpty) return 1;
        if (b.startTime.isEmpty) return -1;
        return a.startTime.compareTo(b.startTime);
      });
  }

  List<Task> tasksForProject(String projectName) {
    return _box.values
        .map((s) => Task.fromJson(s))
        .where((t) => t.project == projectName)
        .toList();
  }

  // ── Stats ────────────────────────────────────────────────────────────────

  int completedToday() {
    final today = DateTime.now();
    return tasksForDate(today).where((t) => t.done).length;
  }

  int totalToday() {
    final today = DateTime.now();
    return tasksForDate(today).length;
  }

  /// Count of consecutive days (up to and including today) that have at least
  /// one completed task.
  int streak() {
    if (_box.isEmpty) return 0;
    final tasks = allTasks;
    int count = 0;
    DateTime day = DateTime.now();
    while (true) {
      final hasCompleted = tasks.any((t) =>
          t.date.year == day.year &&
          t.date.month == day.month &&
          t.date.day == day.day &&
          t.done);
      if (!hasCompleted) break;
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  double projectCompletionRate(String projectName) {
    final tasks = tasksForProject(projectName);
    if (tasks.isEmpty) return 0;
    return tasks.where((t) => t.done).length / tasks.length;
  }

  // ── Write ────────────────────────────────────────────────────────────────

  Future<void> addTask(Task task) async {
    await _box.put(task.id, task.toJson());
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await _box.put(task.id, task.toJson());
    notifyListeners();
  }

  Future<void> toggleDone(String id) async {
    final raw = _box.get(id);
    if (raw == null) return;
    final task = Task.fromJson(raw);
    await _box.put(id, task.copyWith(done: !task.done).toJson());
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    await _box.delete(id);
    notifyListeners();
  }

  /// Delete all tasks belonging to a project (call before deleting the project)
  Future<void> deleteTasksForProject(String projectName) async {
    final ids = tasksForProject(projectName).map((t) => t.id).toList();
    for (final id in ids) {
      await _box.delete(id);
    }
    if (ids.isNotEmpty) notifyListeners();
  }
}
