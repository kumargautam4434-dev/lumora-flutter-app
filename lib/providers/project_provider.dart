import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/project.dart';

class ProjectProvider extends ChangeNotifier {
  static const _boxName = 'projects_v1';
  late Box<String> _box;

  Future<void> init() async {
    _box = await Hive.openBox<String>(_boxName);
  }

  List<Project> get allProjects {
    return _box.values
        .map((s) => Project.fromJson(s))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  List<String> get projectNames =>
      allProjects.map((p) => p.name).toList();

  Project? findByName(String name) {
    try {
      return allProjects.firstWhere((p) => p.name == name);
    } catch (_) {
      return null;
    }
  }

  bool nameExists(String name) =>
      allProjects.any((p) => p.name.toLowerCase() == name.toLowerCase());

  Future<void> addProject(Project project) async {
    await _box.put(project.id, project.toJson());
    notifyListeners();
  }

  Future<void> deleteProject(String id) async {
    await _box.delete(id);
    notifyListeners();
  }
}
