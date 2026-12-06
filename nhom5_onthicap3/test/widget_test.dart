import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_thi_thpt/pages/login_page.dart';

void main() {
  testWidgets('LoginPage hiển thị form đăng nhập', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(home: LoginPage(title: 'Login')));

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsOneWidget);
  });
}
