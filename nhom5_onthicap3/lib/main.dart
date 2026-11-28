import 'package:flutter/material.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: '/',
      routes: {
        "/": (context) => HomePage(title: 'Trek Bikes'),
        "/login": (context) => LoginPage(title: 'Login'),
        "/register": (context) => RegisterPage(title: 'Register'),
        // "/role": (context) => RolePage(title: 'Role'),
        // "/member": (context) => MemberPage(title: 'Member'),
        // "/profile": (context) => ProfilePage(title: 'Profile'),
        // "/details": (context) => DetailsPage(title: 'Detail'),
        // "/cart": (context) => CartPage(title: 'Cart'),
      },
    );
  }
}
