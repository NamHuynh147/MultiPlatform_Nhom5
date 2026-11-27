class UserTopicProgress {
  final int userId;
  final int topicId;
  final int totalAnswered;
  final int correctAnswered;
  final String? updatedAt;

  const UserTopicProgress({
    required this.userId,
    required this.topicId,
    this.totalAnswered = 0,
    this.correctAnswered = 0,
    this.updatedAt,
  });

  double get accuracy => totalAnswered == 0 ? 0 : correctAnswered / totalAnswered;

  factory UserTopicProgress.fromMap(Map<String, dynamic> map) => UserTopicProgress(
        userId: map['user_id'] as int,
        topicId: map['topic_id'] as int,
        totalAnswered: map['total_answered'] as int? ?? 0,
        correctAnswered: map['correct_answered'] as int? ?? 0,
        updatedAt: map['updated_at'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'topic_id': topicId,
        'total_answered': totalAnswered,
        'correct_answered': correctAnswered,
        if (updatedAt != null) 'updated_at': updatedAt,
      };
}
