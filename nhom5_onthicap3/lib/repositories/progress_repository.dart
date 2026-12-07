import 'package:nhom5_onthicap3/helpers/db_helper.dart';
import 'package:nhom5_onthicap3/models/user_topic_progress.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

class ProgressRepository {
  static Future<UserTopicProgress?> getForTopic(int userId, int topicId) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> rows = await db.query(
      'user_topic_progress',
      where: 'user_id = ? AND topic_id = ?',
      whereArgs: [userId, topicId],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return UserTopicProgress.fromMap(rows.first);
    }
    return null;
  }

  static Future<List<UserTopicProgress>> getForUser(int userId) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> rows = await db.query(
      'user_topic_progress',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'topic_id',
    );
    return rows.map(UserTopicProgress.fromMap).toList();
  }

  static Future<void> recordAnswerResult({
    required int userId,
    required int topicId,
    required bool isCorrect,
  }) async {
    Database db = await DbHelper.instance.database;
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
