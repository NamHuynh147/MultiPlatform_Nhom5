class QuestionOption {
  final int? id;
  final int questionId;
  final String optionLabel;
  final String content;
  final bool isCorrect;
  final int sortOrder;

  const QuestionOption({
    this.id,
    required this.questionId,
    required this.optionLabel,
    required this.content,
    this.isCorrect = false,
    this.sortOrder = 0,
  });

  factory QuestionOption.fromMap(Map<String, dynamic> map) => QuestionOption(
        id: map['id'] as int?,
        questionId: map['question_id'] as int,
        optionLabel: map['option_label'] as String,
        content: map['content'] as String,
        isCorrect: (map['is_correct'] as num? ?? 0) == 1,
        sortOrder: map['sort_order'] as int? ?? 0,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'question_id': questionId,
        'option_label': optionLabel,
        'content': content,
        'is_correct': isCorrect ? 1 : 0,
        'sort_order': sortOrder,
      };
}
