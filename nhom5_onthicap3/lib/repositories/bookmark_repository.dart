import 'package:nhom5_onthicap3/helpers/db_helper.dart';
import 'package:nhom5_onthicap3/models/bookmark.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

class BookmarkRepository {
  static Future<void> add(int userId, int questionId) async {
    Database db = await DbHelper.instance.database;
    await db.rawInsert(
      'INSERT OR IGNORE INTO bookmarks (user_id, question_id) VALUES (?, ?)',
      [userId, questionId],
    );
  }

  static Future<int> remove(int userId, int questionId) async {
    Database db = await DbHelper.instance.database;
    return await db.delete(
      'bookmarks',
      where: 'user_id = ? AND question_id = ?',
      whereArgs: [userId, questionId],
    );
  }

  static Future<bool> isBookmarked(int userId, int questionId) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> rows = await db.query(
      'bookmarks',
      columns: ['user_id'],
      where: 'user_id = ? AND question_id = ?',
      whereArgs: [userId, questionId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  static Future<List<Bookmark>> getForUser(int userId) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> rows = await db.query(
      'bookmarks',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return rows.map(Bookmark.fromMap).toList();
  }
}
