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
    await _load();
  }

  Future<void> _runFromPopup(
    BuildContext popupContext,
    Future<void> Function() action,
  ) async {
    Navigator.pop(popupContext);
    await action();
  }

  Future<void> _logout() async {
    await SessionHelper.delete();
    if (!mounted) return;
    await _load();
    if (!mounted) return;
    showMessage(context, 'Đã đăng xuất');
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Tài khoản',
      icon: Icon(
        _email == null ? Icons.account_circle_outlined : Icons.account_circle,
      ),
      itemBuilder: (popupContext) => _email == null
          ? [
              PopupMenuItem<String>(
                enabled: false,
                child: ElevatedButton.icon(
                  onPressed: () => _runFromPopup(
                    popupContext,
                    () => _open('/login'),
                  ),
                  label: const Text('Đăng nhập'),
                  icon: const Icon(Icons.login),
                ),
              ),
              PopupMenuItem<String>(
                enabled: false,
                child: ElevatedButton.icon(
                  onPressed: () => _runFromPopup(
                    popupContext,
                    () => _open('/register'),
                  ),
                  label: const Text('Đăng ký'),
                  icon: const Icon(Icons.person_add),
                ),
              ),
            ]
          : [
              PopupMenuItem<String>(
                enabled: false,
                child: Text(_email!),
              ),
              PopupMenuItem<String>(
                enabled: false,
                child: ElevatedButton.icon(
                  onPressed: () => _runFromPopup(popupContext, _logout),
                  label: const Text('Đăng xuất'),
                  icon: const Icon(Icons.logout),
                ),
              ),
            ],
    );
  }
}
