import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/admin_users_page.dart';
import 'services/app_scope.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dbService.init();
  // Don't await loadSession since it's synchronous
  await sessionService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Berita Antariksa',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          bodyLarge: TextStyle(fontSize: 16),
          bodyMedium: TextStyle(fontSize: 14),
        ),
        appBarTheme: const AppBarTheme(
          titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      initialRoute: sessionService.isLoggedIn ? '/' : '/masuk',
      routes: {
        '/': (context) => const HomePage(),
        '/masuk': (context) => const LoginPage(),
        '/daftar': (context) => const RegisterPage(),
        '/admin-users': (context) => const AdminUsersPage(),
      },
    );
  }
}
