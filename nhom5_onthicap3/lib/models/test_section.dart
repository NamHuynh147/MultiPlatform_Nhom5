import 'test_question.dart';

class TestSection {
  final int? id;
  final int testId;
  final String title;
  final int sectionOrder;
  final String? instructions;
  final List<TestQuestion> questions;

  const TestSection({
    this.id,
    required this.testId,
    required this.title,
    required this.sectionOrder,
    this.instructions,
    this.questions = const [],
  });

  factory TestSection.fromMap(Map<String, dynamic> map) => TestSection(
        id: map['id'] as int?,
        testId: map['test_id'] as int,
        title: map['title'] as String,
        sectionOrder: map['section_order'] as int,
        instructions: map['instructions'] as String?,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'test_id': testId,
        'title': title,
        'section_order': sectionOrder,
        'instructions': instructions,
      };
}
