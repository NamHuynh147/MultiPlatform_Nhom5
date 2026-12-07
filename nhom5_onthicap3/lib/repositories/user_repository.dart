import 'package:nhom5_onthicap3/helpers/db_helper.dart';
import 'package:nhom5_onthicap3/models/user.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

class UserRepository {
  static Future<int> create(User user) async {
    Database db = await DbHelper.instance.database;
    final values = user.toMap()..remove('id');
    return await db.insert('users', values);
  }

  static Future<User?> getById(int id) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return User.fromMap(rows.first);
    }
    return null;
  }

  static Future<User?> getByEmail(String email) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim()],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return User.fromMap(rows.first);
    }
    return null;
  }

  static Future<List<User>> getAll({String? role}) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> rows = await db.query(
      'users',
      where: role == null ? null : 'role = ?',
      whereArgs: role == null ? null : [role],
      orderBy: 'id DESC',
    );
    return rows.map(User.fromMap).toList();
  }

  static Future<int> update(User user) async {
    if (user.id == null) {
      throw ArgumentError('User.id is required for update.');
    }
    Database db = await DbHelper.instance.database;
    final values = user.toMap()
      ..remove('id')
      ..remove('created_at');
    return await db.update(
      'users',
      values,
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }
}
