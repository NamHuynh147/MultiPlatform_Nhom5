class Topic {
  final int? id;
  final int subjectId;
  final int? parentTopicId;
  final String name;
  final String? description;
  final int sortOrder;

  const Topic({
    this.id,
    required this.subjectId,
    this.parentTopicId,
    required this.name,
    this.description,
    this.sortOrder = 0,
  });

  factory Topic.fromMap(Map<String, dynamic> map) => Topic(
        id: map['id'] as int?,
        subjectId: map['subject_id'] as int,
        parentTopicId: map['parent_topic_id'] as int?,
        name: map['name'] as String,
        description: map['description'] as String?,
        sortOrder: map['sort_order'] as int? ?? 0,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'subject_id': subjectId,
        'parent_topic_id': parentTopicId,
        'name': name,
        'description': description,
        'sort_order': sortOrder,
      };
}
