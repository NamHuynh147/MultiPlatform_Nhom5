class Subject {
  final int? id;
  final String code;
  final String name;
  final String? description;

  const Subject({this.id, required this.code, required this.name, this.description});

  factory Subject.fromMap(Map<String, dynamic> map) => Subject(
        id: map['id'] as int?,
        code: map['code'] as String,
        name: map['name'] as String,
        description: map['description'] as String?,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'code': code,
        'name': name,
        'description': description,
      };
}
