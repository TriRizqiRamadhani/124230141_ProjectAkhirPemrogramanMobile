// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../services/app_scope.dart';

const galaxyAccent = Color(0xFFB497FF); // 💜 Lavender Accent

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final ok = await sessionService.login(_email.text.trim(), _password.text);

    if (!mounted) return;

    if (ok) {
      final current = sessionService.user;
      if (context.mounted) {
        if (current != null && current.isAdmin) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/admin-users',
            (_) => false,
          );
        } else {
          Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
        }
      }
    } else {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Email atau kata sandi salah';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff0E0E12), Color(0xff181820), Color(0xff2A2840)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          image: DecorationImage(
            image: AssetImage('assets/stars_bg.jpeg'),
            fit: BoxFit.cover,
            opacity: 0.07,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '🌌 Selamat Datang!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: galaxyAccent,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Silakan masuk ke akun Anda',
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),

                  // EMAIL FIELD
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Alamat Email',
                      labelStyle: const TextStyle(color: Colors.white70),
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: galaxyAccent,
                      ),
                      filled: true,
                      fillColor: const Color(0xff252530),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: galaxyAccent),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Colors.white24,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: galaxyAccent,
                          width: 1.5,
                        ),
                      ),
                      hintText: 'Masukkan alamat email Anda',
                      hintStyle: const TextStyle(color: Colors.white38),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // PASSWORD FIELD
                  TextField(
                    controller: _password,
                    obscureText: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi',
                      labelStyle: const TextStyle(color: Colors.white70),
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: galaxyAccent,
                      ),
                      filled: true,
                      fillColor: const Color(0xff252530),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: galaxyAccent),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Colors.white24,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: galaxyAccent,
                          width: 1.5,
                        ),
                      ),
                      hintText: 'Masukkan kata sandi Anda',
                      hintStyle: const TextStyle(color: Colors.white38),
                    ),
                  ),

                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.redAccent),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  const SizedBox(height: 24),

                  // LOGIN BUTTON
                  ElevatedButton(
                    onPressed: _loading
                        ? null
                        : () async {
                            FocusScope.of(context).unfocus();
                            await _handleLogin();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: galaxyAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      shadowColor: galaxyAccent.withOpacity(0.4),
                      elevation: 6,
                    ),
                    child: Text(
                      _loading ? 'Sedang Masuk...' : 'Masuk 🚀',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // REGISTER LINK
                  TextButton(
                    onPressed: () {
                      if (context.mounted) {
                        Navigator.pushNamed(context, '/daftar');
                      }
                    },
                    child: const Text(
                      'Belum punya akun? Daftar Sekarang',
                      style: TextStyle(color: galaxyAccent),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
