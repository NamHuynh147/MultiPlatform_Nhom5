class QuestionTextAnswer {
  final int? id;
  final int questionId;
  final String acceptedAnswer;

  const QuestionTextAnswer({
    this.id,
    required this.questionId,
    required this.acceptedAnswer,
  });

  factory QuestionTextAnswer.fromMap(Map<String, dynamic> map) =>
      QuestionTextAnswer(
        id: map['id'] as int?,
        questionId: map['question_id'] as int,
        acceptedAnswer: map['accepted_answer'] as String,
      );

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'question_id': questionId,
    'accepted_answer': acceptedAnswer,
  };
}
