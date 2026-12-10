import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:nhom5_onthicap3/helpers/helper.dart';
import 'package:nhom5_onthicap3/helpers/session_helper.dart';
import 'package:nhom5_onthicap3/models/user.dart';
import 'package:nhom5_onthicap3/repositories/user_repository.dart';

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
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: Form(
        child: Column(
          children: [
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _onCancel,
                  label: const Text('Cancel'),
                  icon: const Icon(Icons.cancel),
                ),
                ElevatedButton.icon(
                  onPressed: _onLogin,
                  label: const Text('Login'),
                  icon: const Icon(Icons.save),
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
    String email = _emailController.text.trim().toLowerCase();
    String password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _error = "Please enter email and password";
      });
      return;
    }

    User? user = await UserRepository.getByEmail(email);
    if (user == null) {
      setState(() {
        _error = "Email invalid";
      });
    } else {
      if (BCrypt.checkpw(password, user.passwordHash)) {
        setState(() {
          _error = null;
        });
        await SessionHelper.save(user);
        if (!mounted) return;
        showMessage(
          context,
          'Đăng nhập thành công',
          color: const Color.fromARGB(255, 16, 187, 22),
        );
        Navigator.pop(context, true);
      } else {
        setState(() {
          _error = "Password invalid";
        });
      }
    }
  }
}
