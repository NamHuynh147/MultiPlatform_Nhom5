import 'package:flutter/material.dart';
import 'package:nhom5_onthicap3/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionHelper {
  static Future<bool> save(User user) async {
    try {
      SharedPreferences shared = await SharedPreferences.getInstance();
      await shared.setString('userId', user.id as String);
      await shared.setString('role', user.role!);
      await shared.setString('email', user.email);
      return true;
    } catch (ex) {
      debugPrint(ex.toString());
      return false;
    }
  }

  static Future<String?> get memberId async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('memberId');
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
    shared.clear();
  }
}
