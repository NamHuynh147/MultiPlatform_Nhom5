import 'package:nhom5_onthicap3/helpers/db_helper.dart';

import '../models/user_topic_progress.dart';

class ProgressRepository {
  ProgressRepository({DbHelper? dbHelper})
    : _dbHelper = dbHelper ?? DbHelper.instance;
  final DbHelper _dbHelper;

  Future<UserTopicProgress?> getForTopic(int userId, int topicId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'user_topic_progress',
      where: 'user_id = ? AND topic_id = ?',
      whereArgs: [userId, topicId],
      limit: 1,
    );
    return rows.isEmpty ? null : UserTopicProgress.fromMap(rows.first);
  }

  Future<List<UserTopicProgress>> getForUser(int userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'user_topic_progress',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'topic_id',
    );
    return rows.map(UserTopicProgress.fromMap).toList();
  }

  /// Call once for each graded response. Avoid calling it again for the same
  /// response, otherwise the counters will be incremented twice.
  Future<void> recordAnswerResult({
    required int userId,
    required int topicId,
    required bool isCorrect,
  }) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      final changed = await txn.rawUpdate(
        'UPDATE user_topic_progress '
        'SET total_answered = total_answered + 1, '
        'correct_answered = correct_answered + ?, '
        'updated_at = CURRENT_TIMESTAMP '
        'WHERE user_id = ? AND topic_id = ?',
        [isCorrect ? 1 : 0, userId, topicId],
      );
      if (changed == 0) {
        await txn.insert('user_topic_progress', {
          'user_id': userId,
          'topic_id': topicId,
          'total_answered': 1,
          'correct_answered': isCorrect ? 1 : 0,
        });
      }
    });
  }
}
