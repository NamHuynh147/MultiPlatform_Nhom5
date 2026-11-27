class Bookmark {
  final int userId;
  final int questionId;
  final String? createdAt;

  const Bookmark({required this.userId, required this.questionId, this.createdAt});

  factory Bookmark.fromMap(Map<String, dynamic> map) => Bookmark(
        userId: map['user_id'] as int,
        questionId: map['question_id'] as int,
        createdAt: map['created_at'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'question_id': questionId,
        if (createdAt != null) 'created_at': createdAt,
      };
}
