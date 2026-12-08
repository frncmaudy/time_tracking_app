/// Represents a project that time entries can be associated with.
class Project {
  final String id;
  final String name;

  Project({required this.id, required this.name});

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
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
