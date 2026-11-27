class AttemptAnswer {
  final int? id;
  final int attemptId;
  final int testQuestionId;
  final int questionId;
  final String? answerText;
  final bool? isCorrect;
  final double scoreAwarded;
  final String? answeredAt;
  // Selected question_option IDs are stored in attempt_selected_options.
  final List<int> selectedOptionIds;

  const AttemptAnswer({
    this.id,
    required this.attemptId,
    required this.testQuestionId,
    required this.questionId,
    this.answerText,
    this.isCorrect,
    this.scoreAwarded = 0,
    this.answeredAt,
    this.selectedOptionIds = const [],
  });

  factory AttemptAnswer.fromMap(Map<String, dynamic> map, {List<int> selectedOptionIds = const []}) =>
      AttemptAnswer(
        id: map['id'] as int?,
        attemptId: map['attempt_id'] as int,
        testQuestionId: map['test_question_id'] as int,
        questionId: map['question_id'] as int,
        answerText: map['answer_text'] as String?,
        isCorrect: map['is_correct'] == null
            ? null
            : (map['is_correct'] as num) == 1,
        scoreAwarded: (map['score_awarded'] as num?)?.toDouble() ?? 0,
        answeredAt: map['answered_at'] as String?,
        selectedOptionIds: selectedOptionIds,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'attempt_id': attemptId,
        'test_question_id': testQuestionId,
        'question_id': questionId,
        'answer_text': answerText,
        'is_correct': isCorrect == null ? null : (isCorrect! ? 1 : 0),
        'score_awarded': scoreAwarded,
        if (answeredAt != null) 'answered_at': answeredAt,
      };
}
