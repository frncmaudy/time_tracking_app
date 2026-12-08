import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';
import 'storage_service.dart';

/// SQLite-backed [StorageService] for mobile/emulator platforms.
class SqfliteStorageAdapter implements StorageService {
  Database? _db;

  Database get _database {
    final db = _db;
    if (db == null) {
      throw StateError('SqfliteStorageAdapter.init() must be called first.');
    }
    return db;
  }

  @override
  Future<void> init() async {
    if (_db != null) return;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'time_tracker.db');

    _db = await openDatabase(
      fullPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE projects (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE tasks (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE time_entries (
            id TEXT PRIMARY KEY,
            projectId TEXT NOT NULL,
            taskId TEXT NOT NULL,
            totalTime REAL NOT NULL,
            date TEXT NOT NULL,
            notes TEXT NOT NULL
          )
        ''');

        await _seedDefaults(db);
      },
    );
  }

  Future<void> _seedDefaults(Database db) async {
    final defaultProjects = [
      Project(id: 'proj_1', name: 'Project Alpha'),
      Project(id: 'proj_2', name: 'Project Beta'),
      Project(id: 'proj_3', name: 'Project Gamma'),
    ];
    for (final project in defaultProjects) {
      await db.insert('projects', project.toMap());
    }

    final defaultTasks = [
      Task(id: 'task_1', name: 'Task A'),
      Task(id: 'task_2', name: 'Task B'),
      Task(id: 'task_3', name: 'Task C'),
    ];
    for (final task in defaultTasks) {
      await db.insert('tasks', task.toMap());
    }
  }

  @override
  Future<List<Project>> getProjects() async {
    final rows = await _database.query('projects');
    return rows.map(Project.fromMap).toList();
  }

  @override
  Future<void> saveProject(Project project) async {
    await _database.insert(
      'projects',
      project.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteProject(String id) async {
    await _database.delete('projects', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<Task>> getTasks() async {
    final rows = await _database.query('tasks');
    return rows.map(Task.fromMap).toList();
  }

  @override
  Future<void> saveTask(Task task) async {
    await _database.insert(
      'tasks',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteTask(String id) async {
    await _database.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<TimeEntry>> getTimeEntries() async {
    final rows = await _database.query('time_entries', orderBy: 'date DESC');
    return rows.map(TimeEntry.fromMap).toList();
  }

  @override
  Future<void> saveTimeEntry(TimeEntry entry) async {
    await _database.insert(
      'time_entries',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteTimeEntry(String id) async {
    await _database.delete('time_entries', where: 'id = ?', whereArgs: [id]);
  }
}
