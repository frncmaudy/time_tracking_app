import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/time_entry.dart';
import '../providers/time_entry_provider.dart';

/// Screen for creating and saving a new [TimeEntry].
class AddTimeEntryScreen extends StatefulWidget {
  const AddTimeEntryScreen({super.key});

  @override
  State<AddTimeEntryScreen> createState() => _AddTimeEntryScreenState();
}

class _AddTimeEntryScreenState extends State<AddTimeEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _totalTimeController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedProjectId;
  String? _selectedTaskId;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _totalTimeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveEntry(TimeEntryProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    final projectId = _selectedProjectId;
    final taskId = _selectedTaskId;
    if (projectId == null || taskId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one project and one task first.'),
        ),
      );
      return;
    }

    final entry = TimeEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      projectId: projectId,
      taskId: taskId,
      totalTime: double.parse(_totalTimeController.text.trim()),
      date: _selectedDate,
      notes: _notesController.text.trim(),
    );

    await provider.addTimeEntry(entry);
    if (mounted) {
      Navigator.pop(context);
    }
  }

  Widget _buildPillButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E88E5),
        elevation: 1,
        shape: const StadiumBorder(),
        side: BorderSide(color: Colors.grey.shade300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TimeEntryProvider>();
    final projects = provider.projects;
    final tasks = provider.tasks;

    if (projects.isNotEmpty &&
        !projects.any((p) => p.id == _selectedProjectId)) {
      _selectedProjectId = projects.first.id;
    } else if (projects.isEmpty) {
      _selectedProjectId = null;
    }

    if (tasks.isNotEmpty && !tasks.any((t) => t.id == _selectedTaskId)) {
      _selectedTaskId = tasks.first.id;
    } else if (tasks.isEmpty) {
      _selectedTaskId = null;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E8E87),
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
        title: const Text(
          'Add Time Entry',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Project',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              DropdownButtonFormField<String>(
                initialValue: _selectedProjectId,
                icon: const SizedBox.shrink(),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 4),
                ),
                hint: const Text('Select a project'),
                items: projects
                    .map(
                      (p) => DropdownMenuItem<String>(
                        value: p.id,
                        child: Text(p.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _selectedProjectId = value),
                validator: (value) =>
                    value == null ? 'Please select a project' : null,
              ),
              const SizedBox(height: 12),
              const Text(
                'Task',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              DropdownButtonFormField<String>(
                initialValue: _selectedTaskId,
                icon: const SizedBox.shrink(),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 4),
                ),
                hint: const Text('Select a task'),
                items: tasks
                    .map(
                      (t) => DropdownMenuItem<String>(
                        value: t.id,
                        child: Text(t.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _selectedTaskId = value),
                validator: (value) =>
                    value == null ? 'Please select a task' : null,
              ),
              const SizedBox(height: 16),
              Text(
                'Date: ${DateFormat('yyyy-MM-dd').format(_selectedDate)}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 6),
              _buildPillButton(
                label: 'Select Date',
                onPressed: _pickDate,
              ),
              const SizedBox(height: 16),
              const Text(
                'Total Time (in hours)',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              TextFormField(
                controller: _totalTimeController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 6),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter total time';
                  }
                  final parsed = double.tryParse(value.trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Please enter a valid positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              const Text(
                'Note',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(vertical: 6),
                  focusedBorder: UnderlineInputBorder(
                    borderSide:
                        BorderSide(color: Color(0xFF1E88E5), width: 2),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a note';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildPillButton(
                label: 'Save Time Entry',
                onPressed: () => _saveEntry(provider),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
