import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/time_entry.dart';
import '../providers/time_entry_provider.dart';
import 'add_time_entry_screen.dart';
import 'project_management_screen.dart';
import 'task_management_screen.dart';

/// Main dashboard displaying all time entries and entries grouped by project.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _formatHours(double hours) {
    return hours == hours.roundToDouble()
        ? hours.toInt().toString()
        : hours.toStringAsFixed(2);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.hourglass_empty,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'No time entries yet!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF555555),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap the + button to add your first entry.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllEntriesTab(TimeEntryProvider provider) {
    if (provider.entries.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      itemCount: provider.entries.length,
      itemBuilder: (context, index) {
        final entry = provider.entries[index];
        final projectName = provider.getProjectName(entry.projectId);
        final taskName = provider.getTaskName(entry.taskId);

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          elevation: 2,
          child: ListTile(
            title: Text(
              '$projectName - $taskName',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF3E8E87),
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Total Time: ${_formatHours(entry.totalTime)} hours\n'
                'Date: ${DateFormat('yyyy-MM-dd').format(entry.date)}\n'
                'Notes: ${entry.notes}',
              ),
            ),
            isThreeLine: true,
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => provider.deleteTimeEntry(entry.id),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGroupedByProjectsTab(TimeEntryProvider provider) {
    if (provider.entries.isEmpty) {
      return _buildEmptyState();
    }

    final grouped = groupBy<TimeEntry, String>(
      provider.entries,
      (entry) => entry.projectId,
    );

    final projectIds = grouped.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      itemCount: projectIds.length,
      itemBuilder: (context, index) {
        final projectId = projectIds[index];
        final entries = grouped[projectId]!;
        final projectName = provider.getProjectName(projectId);
        final totalHours = entries.fold<double>(
          0,
          (sum, entry) => sum + entry.totalTime,
        );

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      projectName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3E8E87),
                      ),
                    ),
                    Text(
                      '${_formatHours(totalHours)} hrs',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const Divider(),
                ...entries.map((entry) {
                  final taskName = provider.getTaskName(entry.taskId);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '$taskName: ${_formatHours(entry.totalTime)} hours '
                            '(${DateFormat('yyyy-MM-dd').format(entry.date)})',
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                            size: 20,
                          ),
                          onPressed: () => provider.deleteTimeEntry(entry.id),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          const SizedBox(
            width: double.infinity,
            height: 150,
            child: DrawerHeader(
              margin: EdgeInsets.zero,
              decoration: BoxDecoration(color: Color(0xFF3E8E87)),
              child: Center(
                child: Text(
                  'Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.folder, color: Colors.black),
            title: const Text('Projects'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProjectManagementScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.assignment, color: Colors.black),
            title: const Text('Tasks'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TaskManagementScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        drawer: _buildDrawer(context),
        appBar: AppBar(
          backgroundColor: const Color(0xFF3E8E87),
          iconTheme: const IconThemeData(color: Colors.black),
          centerTitle: true,
          title: const Text(
            'Time Tracking',
            style: TextStyle(color: Colors.white),
          ),
          bottom: const TabBar(
            indicatorColor: Color(0xFFF2C238),
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.black87,
            labelStyle: TextStyle(fontWeight: FontWeight.w600),
            unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal),
            tabs: [
              Tab(text: 'All Entries'),
              Tab(text: 'Grouped by Projects'),
            ],
          ),
        ),
        body: Consumer<TimeEntryProvider>(
          builder: (context, provider, _) {
            if (!provider.isLoaded) {
              return const Center(child: CircularProgressIndicator());
            }
            return TabBarView(
              children: [
                _buildAllEntriesTab(provider),
                _buildGroupedByProjectsTab(provider),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFFF2C238),
          foregroundColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddTimeEntryScreen()),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
