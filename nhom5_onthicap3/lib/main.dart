import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:nhom5_onthicap3/pages/login_page.dart';
import 'package:nhom5_onthicap3/pages/register_page.dart';
import 'package:nhom5_onthicap3/providers/progress_provider.dart';
import 'package:nhom5_onthicap3/screens/home_shell.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  final progress = await ProgressProvider.create();
  runApp(
    ChangeNotifierProvider<ProgressProvider>.value(
      value: progress,
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ôn thi tốt nghiệp THPT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: Brightness.dark,
        ),
      ),
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: '/',
      routes: {
        "/": (context) => const HomeShell(),
        "/login": (context) => LoginPage(title: 'Đăng nhập'),
        "/register": (context) => RegisterPage(title: 'Đăng ký'),
      },
    );
  }
}
