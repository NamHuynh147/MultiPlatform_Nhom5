class TestQuestion {
  final int? id;
  final int sectionId;
  final int questionId;
  final int questionOrder;
  final double points;

  const TestQuestion({
    this.id,
    required this.sectionId,
    required this.questionId,
    required this.questionOrder,
    this.points = 1,
  });

  factory TestQuestion.fromMap(Map<String, dynamic> map) => TestQuestion(
        id: map['id'] as int?,
        sectionId: map['section_id'] as int,
        questionId: map['question_id'] as int,
        questionOrder: map['question_order'] as int,
        points: (map['points'] as num?)?.toDouble() ?? 1,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'section_id': sectionId,
        'question_id': questionId,
        'question_order': questionOrder,
        'points': points,
      };
}
