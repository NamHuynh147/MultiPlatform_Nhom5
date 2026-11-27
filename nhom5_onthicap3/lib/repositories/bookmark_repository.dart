import '../helpers/db_helper.dart';
import '../models/bookmark.dart';

class BookmarkRepository {
  BookmarkRepository({DbHelper? dbHelper})
    : _dbHelper = dbHelper ?? DbHelper.instance;
  final DbHelper _dbHelper;

  Future<void> add(int userId, int questionId) async {
    final db = await _dbHelper.database;
    // INSERT OR IGNORE makes adding an existing bookmark idempotent.
    await db.rawInsert(
      'INSERT OR IGNORE INTO bookmarks (user_id, question_id) VALUES (?, ?)',
      [userId, questionId],
    );
  }

  Future<int> remove(int userId, int questionId) async {
    final db = await _dbHelper.database;
    return db.delete(
      'bookmarks',
      where: 'user_id = ? AND question_id = ?',
      whereArgs: [userId, questionId],
    );
  }

  Future<bool> isBookmarked(int userId, int questionId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'bookmarks',
      columns: ['user_id'],
      where: 'user_id = ? AND question_id = ?',
      whereArgs: [userId, questionId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<List<Bookmark>> getForUser(int userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'bookmarks',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return rows.map(Bookmark.fromMap).toList();
  }
}
