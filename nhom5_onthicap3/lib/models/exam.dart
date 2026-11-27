import 'test_section.dart';

class Exam {
  final int? id;
  final String title;
  final String testType;
  final int? subjectId;
  final int? examYear;
  final int? durationMinutes;
  final String? description;
  final String? instructions;
  final bool isPublished;
  final int? createdBy;
  final String? createdAt;
  // Loaded by ExamRepository; not a column in tests.
  final List<TestSection> sections;

  const Exam({
    this.id,
    required this.title,
    required this.testType,
    this.subjectId,
    this.examYear,
    this.durationMinutes,
    this.description,
    this.instructions,
    this.isPublished = false,
    this.createdBy,
    this.createdAt,
    this.sections = const [],
  });

  factory Exam.fromMap(Map<String, dynamic> map) => Exam(
        id: map['id'] as int?,
        title: map['title'] as String,
        testType: map['test_type'] as String,
        subjectId: map['subject_id'] as int?,
        examYear: map['exam_year'] as int?,
        durationMinutes: map['duration_minutes'] as int?,
        description: map['description'] as String?,
        instructions: map['instructions'] as String?,
        isPublished: (map['is_published'] as num? ?? 0) == 1,
        createdBy: map['created_by'] as int?,
        createdAt: map['created_at'] as String?,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'test_type': testType,
        'subject_id': subjectId,
        'exam_year': examYear,
        'duration_minutes': durationMinutes,
        'description': description,
        'instructions': instructions,
        'is_published': isPublished ? 1 : 0,
        'created_by': createdBy,
        if (createdAt != null) 'created_at': createdAt,
      };
}
