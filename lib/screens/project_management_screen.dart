import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../providers/time_entry_provider.dart';
import '../widgets/item_management_scaffold.dart';

/// Screen for viewing, adding, and deleting projects.
class ProjectManagementScreen extends StatelessWidget {
  const ProjectManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, _) {
        return ItemManagementScaffold(
          title: 'Manage Projects',
          dialogTitle: 'Add Project',
          fieldLabel: 'Project Name',
          emptyMessage: 'No projects yet. Tap + to add one.',
          items: provider.projects
              .map((p) => ManagedItem(id: p.id, name: p.name))
              .toList(),
          onAdd: (name) async {
            final project = Project(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              name: name,
            );
            await provider.addProject(project);
          },
          onDelete: provider.deleteProject,
        );
      },
    );
  }
}
