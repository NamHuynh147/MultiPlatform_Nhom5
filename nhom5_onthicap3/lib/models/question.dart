import 'question_option.dart';

class Question {
  final int? id;
  final int subjectId;
  final int? topicId;
  final String questionType;
  final String content;
  final String? explanation;
  final String difficulty;
  final String status;
  final int? createdBy;
  final String? createdAt;
  final String? updatedAt;
  // These are loaded by QuestionRepository; they are not columns in questions.
  final List<QuestionOption> options;
  final List<String> acceptedAnswers;

  const Question({
    this.id,
    required this.subjectId,
    this.topicId,
    required this.questionType,
    required this.content,
    this.explanation,
    this.difficulty = 'medium',
    this.status = 'draft',
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.options = const [],
    this.acceptedAnswers = const [],
  });

  factory Question.fromMap(Map<String, dynamic> map) => Question(
        id: map['id'] as int?,
        subjectId: map['subject_id'] as int,
        topicId: map['topic_id'] as int?,
        questionType: map['question_type'] as String,
        content: map['content'] as String,
        explanation: map['explanation'] as String?,
        difficulty: map['difficulty'] as String? ?? 'medium',
        status: map['status'] as String? ?? 'draft',
        createdBy: map['created_by'] as int?,
        createdAt: map['created_at'] as String?,
        updatedAt: map['updated_at'] as String?,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'subject_id': subjectId,
        'topic_id': topicId,
        'question_type': questionType,
        'content': content,
        'explanation': explanation,
        'difficulty': difficulty,
        'status': status,
        'created_by': createdBy,
        if (createdAt != null) 'created_at': createdAt,
        if (updatedAt != null) 'updated_at': updatedAt,
      };
}
