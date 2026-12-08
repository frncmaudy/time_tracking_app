import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:time_tracking_app/main.dart';
import 'package:time_tracking_app/models/project.dart';
import 'package:time_tracking_app/models/task.dart';
import 'package:time_tracking_app/models/time_entry.dart';
import 'package:time_tracking_app/providers/time_entry_provider.dart';
import 'package:time_tracking_app/services/storage_service.dart';

class _InMemoryStorageService implements StorageService {
  final List<Project> _projects = [
    Project(id: 'p1', name: 'Project Alpha'),
  ];
  final List<Task> _tasks = [
    Task(id: 't1', name: 'Task A'),
  ];
  final List<TimeEntry> _entries = [];

  @override
  Future<void> init() async {}

  @override
  Future<List<Project>> getProjects() async => List.of(_projects);

  @override
  Future<void> saveProject(Project project) async {
    _projects.add(project);
  }

  @override
  Future<void> deleteProject(String id) async {
    _projects.removeWhere((p) => p.id == id);
  }

  @override
  Future<List<Task>> getTasks() async => List.of(_tasks);

  @override
  Future<void> saveTask(Task task) async {
    _tasks.add(task);
  }

  @override
  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
  }

  @override
  Future<List<TimeEntry>> getTimeEntries() async => List.of(_entries);

  @override
  Future<void> saveTimeEntry(TimeEntry entry) async {
    _entries.add(entry);
  }

  @override
  Future<void> deleteTimeEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
  }
}

void main() {
  testWidgets('HomeScreen shows empty state and navigates to AddTimeEntryScreen',
      (WidgetTester tester) async {
    final provider = TimeEntryProvider(_InMemoryStorageService());
    await provider.loadData();

    await tester.pumpWidget(
      ChangeNotifierProvider<TimeEntryProvider>.value(
        value: provider,
        child: const TimeTrackerApp(),
      ),
    );

    expect(find.text('Time Tracking'), findsOneWidget);
    expect(find.text('No time entries yet!'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('Add Time Entry'), findsOneWidget);
    expect(find.text('Save Time Entry'), findsOneWidget);
  });
}
