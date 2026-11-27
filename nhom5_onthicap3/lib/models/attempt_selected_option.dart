class AttemptSelectedOption {
  final int attemptAnswerId;
  final int questionId;
  final int optionId;

  const AttemptSelectedOption({
    required this.attemptAnswerId,
    required this.questionId,
    required this.optionId,
  });

  factory AttemptSelectedOption.fromMap(Map<String, dynamic> map) => AttemptSelectedOption(
        attemptAnswerId: map['attempt_answer_id'] as int,
        questionId: map['question_id'] as int,
        optionId: map['option_id'] as int,
      );

  Map<String, dynamic> toMap() => {
        'attempt_answer_id': attemptAnswerId,
        'question_id': questionId,
        'option_id': optionId,
      };
}
