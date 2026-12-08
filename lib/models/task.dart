/// Represents a task that can be logged under a project.
class Task {
  final String id;
  final String name;

  Task({required this.id, required this.name});

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as String,
      name: map['name'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }
}
