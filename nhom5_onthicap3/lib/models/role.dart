class Role {
  final int id;
  final String name;
  final String? description;

  const Role({required this.id, required this.name, this.description});

  // Convert SQLite Map to Role object
  factory Role.fromMap(Map<String, dynamic> map) {
    return Role(
      id: map['id'] as int,
      name: map['name'] as String,
      description: map['description'] as String?,
    );
  }

  // Convert Role object to SQLite Map
  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'description': description};
  }

  Role copyWith({int? id, String? name, String? description}) {
    return Role(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
    );
  }

  @override
  String toString() {
    return 'Role(id: $id, name: $name)';
  }
}
