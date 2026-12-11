import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';
import 'local_storage_adapter.dart';
import 'sqflite_storage_adapter.dart';

/// Konfigurasi backend penyimpanan lokal:
/// - `'sqflite'` untuk Android / iOS emulator
/// - `'localstorage'` untuk Web browser (Chrome)
const String storageType = 'sqflite';

/// Abstract storage contract supporting both SQFLite and LocalStorage backends.
abstract class StorageService {
  /// Creates the storage backend configured by [storageType].
  factory StorageService.create() {
    if (storageType.trim().toLowerCase() == 'localstorage') {
      return LocalStorageAdapter();
    }
    return SqfliteStorageAdapter();
  }

  Future<void> init();

  Future<List<Project>> getProjects();
  Future<void> saveProject(Project project);
  Future<void> deleteProject(String id);

  Future<List<Task>> getTasks();
  Future<void> saveTask(Task task);
  Future<void> deleteTask(String id);

  Future<List<TimeEntry>> getTimeEntries();
  Future<void> saveTimeEntry(TimeEntry entry);
  Future<void> deleteTimeEntry(String id);
}
