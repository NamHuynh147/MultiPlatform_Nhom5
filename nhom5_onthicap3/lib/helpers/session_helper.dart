import 'package:flutter/foundation.dart';
import 'package:nhom5_onthicap3/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionHelper {
  static Future<bool> save(User user) async {
    try {
      SharedPreferences shared = await SharedPreferences.getInstance();
      await shared.setString('userId', user.id.toString());
      await shared.setString('role', user.role);
      await shared.setString('email', user.email);
      return true;
    } catch (ex) {
      debugPrint(ex.toString());
      return false;
    }
  }

  static Future<String?> get userId async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('userId');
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
    await shared.clear();
  }
}
