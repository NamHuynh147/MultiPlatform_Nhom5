import 'package:nhom5_onthicap3/helpers/db_helper.dart';
import 'package:nhom5_onthicap3/models/role.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

class RoleRepository {
  static Future<List<Role>> getRoles() async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.query('roles');
    return data.map(Role.fromMap).toList();
  }

  static Future<Role?> getRoleByName(String name) async {
    Database db = await DbHelper.instance.database;
    List<Map<String, Object?>> data = await db.query(
      'roles',
      where: 'name = ?',
      whereArgs: [name],
    );
    if (data.isNotEmpty) {
      return Role.fromMap(data.first);
    }
    return null;
  }
}
