import 'dart:convert';

import 'package:localstorage/localstorage.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';
import 'storage_service.dart';

/// LocalStorage-backed [StorageService] for web browser execution.
class LocalStorageAdapter implements StorageService {
  static const _projectsKey = 'projects';
  static const _tasksKey = 'tasks';
  static const _entriesKey = 'timeEntries';

  @override
  Future<void> init() async {
    await initLocalStorage();
    final isFirstRun = localStorage.getItem(_projectsKey) == null &&
        localStorage.getItem(_tasksKey) == null &&
        localStorage.getItem(_entriesKey) == null;

    if (isFirstRun) {
      final defaultProjects = [
        Project(id: '1', name: 'Project Alpha'),
        Project(id: '2', name: 'Project Beta'),
        Project(id: '3', name: 'Project Gamma'),
      ];
      final defaultTasks = [
        Task(id: '1', name: 'Task A'),
        Task(id: '2', name: 'Task B'),
        Task(id: '3', name: 'Task C'),
      ];
      _writeList(_projectsKey, defaultProjects.map((e) => e.toMap()).toList());
      _writeList(_tasksKey, defaultTasks.map((e) => e.toMap()).toList());
      _writeList(_entriesKey, []);
    }
  }

  List<Map<String, dynamic>> _readList(String key) {
    final raw = localStorage.getItem(key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  void _writeList(String key, List<Map<String, dynamic>> items) {
    localStorage.setItem(key, jsonEncode(items));
  }

  @override
  Future<List<Project>> getProjects() async {
    return _readList(_projectsKey).map(Project.fromMap).toList();
  }

  @override
  Future<void> saveProject(Project project) async {
    final items = await getProjects();
    items.removeWhere((p) => p.id == project.id);
    items.add(project);
    _writeList(_projectsKey, items.map((e) => e.toMap()).toList());
  }

  @override
  Future<void> deleteProject(String id) async {
    final items = await getProjects();
    items.removeWhere((p) => p.id == id);
    _writeList(_projectsKey, items.map((e) => e.toMap()).toList());
  }

  @override
  Future<List<Task>> getTasks() async {
    return _readList(_tasksKey).map(Task.fromMap).toList();
  }

  @override
  Future<void> saveTask(Task task) async {
    final items = await getTasks();
    items.removeWhere((t) => t.id == task.id);
    items.add(task);
    _writeList(_tasksKey, items.map((e) => e.toMap()).toList());
  }

  @override
  Future<void> deleteTask(String id) async {
    final items = await getTasks();
    items.removeWhere((t) => t.id == id);
    _writeList(_tasksKey, items.map((e) => e.toMap()).toList());
  }

  @override
  Future<List<TimeEntry>> getTimeEntries() async {
    final items = _readList(_entriesKey).map(TimeEntry.fromMap).toList();
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  @override
  Future<void> saveTimeEntry(TimeEntry entry) async {
    final items = await getTimeEntries();
    items.removeWhere((e) => e.id == entry.id);
    items.add(entry);
    _writeList(_entriesKey, items.map((e) => e.toMap()).toList());
  }

  @override
  Future<void> deleteTimeEntry(String id) async {
    final items = await getTimeEntries();
    items.removeWhere((e) => e.id == id);
    _writeList(_entriesKey, items.map((e) => e.toMap()).toList());
  }
}
