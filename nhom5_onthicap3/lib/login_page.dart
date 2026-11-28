import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';

import 'package:trek_bikes_app/helper.dart';
import 'package:trek_bikes_app/member.dart';
import 'package:trek_bikes_app/member_repository.dart';
import 'package:trek_bikes_app/role.dart';
import 'package:trek_bikes_app/role_repository.dart';
import 'package:trek_bikes_app/session_helper.dart';

class LoginPage extends StatefulWidget {
  final String _title;
  const LoginPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _error;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: Form(
        child: Column(
          children: [
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email'),
            ),
            TextFormField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: 'Password'),
            ),

            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _onCancel,
                  label: Text('Cancel'),
                  icon: Icon(Icons.cancel),
                ),
                ElevatedButton.icon(
                  onPressed: _onLogin,
                  label: Text('Login'),
                  icon: Icon(Icons.save),
                ),
              ],
            ),
            if (_error != null) Text(_error!),
          ],
        ),
      ),
    );
  }

  void _onCancel() {
    Navigator.pop(context, false);
  }

  void _onLogin() async {
    String email = _emailController.text.trim();
    Member? member = await MemberRepository.getMemberByEmail(email);
    if (member == null) {
      setState(() {
        _error = "Email invalid";
      });
    } else {
      if (BCrypt.checkpw(_passwordController.text.trim(), member.password)) {
        _error = null;
        await SessionHelper.save(member);
        if (!mounted) return;
        showMessage(context, 'Login Success');
        Navigator.pop(context, true);
      } else {
        setState(() {
          _error = "Password invalid";
        });
      }
    }
  }
}
