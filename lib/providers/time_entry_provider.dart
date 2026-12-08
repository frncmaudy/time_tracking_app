import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';
import '../services/storage_service.dart';

/// Manages projects, tasks, and time entries with persistent local storage.
class TimeEntryProvider with ChangeNotifier {
  final StorageService _storage;

  List<TimeEntry> _entries = [];
  List<Project> _projects = [];
  List<Task> _tasks = [];
  bool _isLoaded = false;

  TimeEntryProvider(this._storage);

  List<TimeEntry> get entries => List.unmodifiable(_entries);
  List<Project> get projects => List.unmodifiable(_projects);
  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isLoaded => _isLoaded;

  /// Loads initial projects, tasks, and time entries from the configured storage.
  Future<void> loadData() async {
    await _storage.init();
    _projects = await _storage.getProjects();
    _tasks = await _storage.getTasks();
    _entries = await _storage.getTimeEntries();
    _isLoaded = true;
    notifyListeners();
  }

  String getProjectName(String projectId) {
    return _projects.firstWhereOrNull((p) => p.id == projectId)?.name ??
        'Unknown Project';
  }

  String getTaskName(String taskId) {
    return _tasks.firstWhereOrNull((t) => t.id == taskId)?.name ??
        'Unknown Task';
  }

  Future<void> addTimeEntry(TimeEntry entry) async {
    await _storage.saveTimeEntry(entry);
    _entries = [entry, ..._entries];
    notifyListeners();
  }

  Future<void> deleteTimeEntry(String id) async {
    await _storage.deleteTimeEntry(id);
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  Future<void> addProject(Project project) async {
    await _storage.saveProject(project);
    _projects = [..._projects, project];
    notifyListeners();
  }

  Future<void> deleteProject(String id) async {
    await _storage.deleteProject(id);
    _projects.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    await _storage.saveTask(task);
    _tasks = [..._tasks, task];
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    await _storage.deleteTask(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
