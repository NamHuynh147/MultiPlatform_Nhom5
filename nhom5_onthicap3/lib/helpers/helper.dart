import 'dart:math';

import 'package:flutter/material.dart';

void showMessage(BuildContext context, String msg, {Color? color}) {
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
}

class Helper {
  static String randomString(int len) {
    Random rand = Random();
    String pattern = "123456789qwertyuiopasdfghjklzxcvbnm";
    List<String> list = [];
    for (int i = 0; i < len; i++) {
      list.add(pattern[rand.nextInt(pattern.length)]);
    }
    return list.join();
  }
}
