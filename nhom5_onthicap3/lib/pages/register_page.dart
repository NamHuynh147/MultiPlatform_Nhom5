import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:nhom5_onthicap3/helpers/helper.dart';
import 'package:nhom5_onthicap3/models/role.dart';
import 'package:nhom5_onthicap3/models/user.dart';
import 'package:nhom5_onthicap3/repositories/role_repository.dart';
import 'package:nhom5_onthicap3/repositories/user_repository.dart';

class RegisterPage extends StatefulWidget {
  final String _title;
  const RegisterPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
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
            TextFormField(
              controller: _fullNameController,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _onCancel,
                  label: const Text('Cancel'),
                  icon: const Icon(Icons.cancel),
                ),
                ElevatedButton.icon(
                  onPressed: _onRegister,
                  label: const Text('Register'),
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

  void _onRegister() async {
    String email = _emailController.text.trim().toLowerCase();
    String password = _passwordController.text.trim();
    String fullName = _fullNameController.text.trim();

    if (email.isEmpty || password.isEmpty || fullName.isEmpty) {
      setState(() {
        _error = "Please enter all fields";
      });
      return;
    }

    User? existing = await UserRepository.getByEmail(email);
    if (existing != null) {
      setState(() {
        _error = "Email already exists";
      });
      return;
    }

    Role? role = await RoleRepository.getRoleByName('student');
    if (role == null) {
      setState(() {
        _error = "Role not found";
      });
      return;
    }

    String passwordHash = BCrypt.hashpw(password, BCrypt.gensalt());
    User obj = User(
      fullName: fullName,
      email: email,
      passwordHash: passwordHash,
      role: role.name,
    );

    int ret = await UserRepository.create(obj);
    if (ret > 0) {
      if (!mounted) return;
      showMessage(context, 'Register Success');
      Navigator.pop(context, true);
    } else {
      setState(() {
        _error = "Register Failed";
      });
    }
  }
}
