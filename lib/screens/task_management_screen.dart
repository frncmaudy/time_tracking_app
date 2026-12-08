import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/time_entry_provider.dart';
import '../widgets/item_management_scaffold.dart';

/// Screen for viewing, adding, and deleting tasks.
class TaskManagementScreen extends StatelessWidget {
  const TaskManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, _) {
        return ItemManagementScaffold(
          title: 'Manage Tasks',
          dialogTitle: 'Add Task',
          fieldLabel: 'Task Name',
          emptyMessage: 'No tasks yet. Tap + to add one.',
          items: provider.tasks
              .map((t) => ManagedItem(id: t.id, name: t.name))
              .toList(),
          onAdd: (name) async {
            final task = Task(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              name: name,
            );
            await provider.addTask(task);
          },
          onDelete: provider.deleteTask,
        );
      },
    );
  }
}
