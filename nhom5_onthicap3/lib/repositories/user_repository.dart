import 'package:nhom5_onthicap3/helpers/db_helper.dart';

import '../models/user.dart';

class UserRepository {
  UserRepository({DbHelper? dbHelper})
    : _dbHelper = dbHelper ?? DbHelper.instance;
  final DbHelper _dbHelper;

  Future<int> create(User user) async {
    final db = await _dbHelper.database;
    final values = user.toMap()..remove('id');
    return db.insert('users', values);
  }

  Future<User?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : User.fromMap(rows.first);
  }

  Future<User?> getByEmail(String email) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim()],
      limit: 1,
    );
    return rows.isEmpty ? null : User.fromMap(rows.first);
  }

  Future<List<User>> getAll({String? role}) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'users',
      where: role == null ? null : 'role = ?',
      whereArgs: role == null ? null : [role],
      orderBy: 'id DESC',
    );
    return rows.map(User.fromMap).toList();
  }

  Future<int> update(User user) async {
    if (user.id == null) throw ArgumentError('User.id is required for update.');
    final db = await _dbHelper.database;
    final values = user.toMap()
      ..remove('id')
      ..remove('created_at');
    return db.update('users', values, where: 'id = ?', whereArgs: [user.id]);
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete('users', where: 'id = ?', whereArgs: [id]);
  }
}
