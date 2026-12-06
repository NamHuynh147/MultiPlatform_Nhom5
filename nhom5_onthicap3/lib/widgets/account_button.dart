import 'package:flutter/material.dart';
import 'package:nhom5_onthicap3/helpers/helper.dart';
import 'package:nhom5_onthicap3/helpers/session_helper.dart';

/// Nút tài khoản trên AppBar: chưa đăng nhập thì hiện Đăng nhập / Đăng ký,
/// đã đăng nhập thì hiện email và nút Đăng xuất.
class AccountButton extends StatefulWidget {
  const AccountButton({super.key});

  @override
  State<AccountButton> createState() => _AccountButtonState();
}

class _AccountButtonState extends State<AccountButton> {
  String? _email;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final email = await SessionHelper.email;
    if (!mounted) return;
    setState(() {
      _email = email;
    });
  }

  Future<void> _open(String route) async {
    await Navigator.pushNamed(context, route);
    _load();
  }

  Future<void> _logout() async {
    await SessionHelper.delete();
    if (!mounted) return;
    showMessage(context, 'Đã đăng xuất');
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Tài khoản',
      icon: Icon(_email == null ? Icons.account_circle_outlined : Icons.account_circle),
      onSelected: (v) {
        if (v == 'logout') {
          _logout();
        } else {
          _open(v);
        }
      },
      itemBuilder: (context) => _email == null
          ? const [
              PopupMenuItem(value: '/login', child: Text('Đăng nhập')),
              PopupMenuItem(value: '/register', child: Text('Đăng ký')),
            ]
          : [
              PopupMenuItem(enabled: false, child: Text(_email!)),
              const PopupMenuItem(value: 'logout', child: Text('Đăng xuất')),
            ],
    );
  }
}
