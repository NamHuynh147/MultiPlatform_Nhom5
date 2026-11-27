class TestAttempt {
  final int? id;
  final int userId;
  final int testId;
  final int attemptNumber;
  final String status;
  final String? startedAt;
  final String? submittedAt;
  final double? totalScore;
  final double? maxScore;
  final int? timeSpentSeconds;

  const TestAttempt({
    this.id,
    required this.userId,
    required this.testId,
    this.attemptNumber = 1,
    this.status = 'in_progress',
    this.startedAt,
    this.submittedAt,
    this.totalScore,
    this.maxScore,
    this.timeSpentSeconds,
  });

  factory TestAttempt.fromMap(Map<String, dynamic> map) => TestAttempt(
        id: map['id'] as int?,
        userId: map['user_id'] as int,
        testId: map['test_id'] as int,
        attemptNumber: map['attempt_number'] as int? ?? 1,
        status: map['status'] as String? ?? 'in_progress',
        startedAt: map['started_at'] as String?,
        submittedAt: map['submitted_at'] as String?,
        totalScore: (map['total_score'] as num?)?.toDouble(),
        maxScore: (map['max_score'] as num?)?.toDouble(),
        timeSpentSeconds: map['time_spent_seconds'] as int?,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'user_id': userId,
        'test_id': testId,
        'attempt_number': attemptNumber,
        'status': status,
        if (startedAt != null) 'started_at': startedAt,
        'submitted_at': submittedAt,
        'total_score': totalScore,
        'max_score': maxScore,
        'time_spent_seconds': timeSpentSeconds,
      };
}
