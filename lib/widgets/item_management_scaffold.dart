import 'package:material_ui/material_ui.dart';

/// Item display contract for [ItemManagementScaffold].
class ManagedItem {
  final String id;
  final String name;

  const ManagedItem({required this.id, required this.name});
}

/// Shared scaffold for managing named entities (projects or tasks).
class ItemManagementScaffold extends StatelessWidget {
  final String title;
  final String dialogTitle;
  final String fieldLabel;
  final String emptyMessage;
  final List<ManagedItem> items;
  final Future<void> Function(String name) onAdd;
  final Future<void> Function(String id) onDelete;

  const ItemManagementScaffold({
    super.key,
    required this.title,
    required this.dialogTitle,
    required this.fieldLabel,
    required this.emptyMessage,
    required this.items,
    required this.onAdd,
    required this.onDelete,
  });

  Future<void> _showAddDialog(BuildContext context) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(dialogTitle),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: fieldLabel,
              labelStyle: const TextStyle(color: Color(0xFF1E88E5)),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF1E88E5), width: 2),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return '$fieldLabel is required';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF1E88E5)),
            ),
          ),
          TextButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final name = controller.text.trim();
              Navigator.pop(dialogContext);
              await onAdd(name);
            },
            child: const Text(
              'Add',
              style: TextStyle(color: Color(0xFF1E88E5)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF311B5B),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        title: Text(title, style: const TextStyle(color: Colors.white)),
      ),
      body: items.isEmpty
          ? Center(
              child: Text(
                emptyMessage,
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
            )
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  title: Text(item.name),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => onDelete(item.id),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFF2C238),
        foregroundColor: Colors.white,
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
