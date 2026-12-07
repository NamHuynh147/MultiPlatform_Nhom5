import 'package:flutter/foundation.dart';
import 'package:nhom5_onthicap3/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionHelper {
  static Future<bool> save(User user) async {
    try {
      if (user.id == null) return false;
      SharedPreferences shared = await SharedPreferences.getInstance();
      await shared.setInt('userId', user.id!);
      await shared.setString('role', user.role);
      await shared.setString('email', user.email);
      return true;
    } catch (ex) {
      debugPrint(ex.toString());
      return false;
    }
  }

  static Future<int?> get userId async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getInt('userId');
  }

  static Future<String?> get role async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('role');
  }

  static Future<String?> get email async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('email');
  }

  static Future<void> delete() async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    await shared.remove('userId');
    await shared.remove('role');
    await shared.remove('email');
  }
}
