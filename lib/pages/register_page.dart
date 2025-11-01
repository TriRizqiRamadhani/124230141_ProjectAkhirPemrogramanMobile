// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../services/app_scope.dart';

const galaxyAccent = Color(0xFFB497FF); // 💜 Lavender Accent

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _email = TextEditingController();
  final _name = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();

    if (_email.text.isEmpty || _name.text.isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Mohon lengkapi semua data');
      return;
    }

    if (_password.text.length < 6) {
      setState(() => _error = 'Password minimal 6 karakter');
      return;
    }

    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final email = _email.text.trim();
      final name = _name.text.trim();
      final password = _password.text;

      final ok = await sessionService.register(email, name, password);

      if (!mounted) return;

      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Registrasi berhasil! Silakan masuk dengan akun Anda.',
            ),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 3),
          ),
        );

        _email.clear();
        _name.clear();
        _password.clear();

        Navigator.pushReplacementNamed(context, '/masuk');
      } else {
        setState(() {
          _error = 'Email ini sudah terdaftar. Silakan gunakan email lain.';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Terjadi kesalahan. Silakan coba lagi.';
        _loading = false;
      });
      debugPrint('Error during registration: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Daftar Akun Baru'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff211E2F), Color(0xff372C52), Color(0xff5B4C7F)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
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
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
            left: 24,
            right: 24,
            bottom: 32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '🌌 Buat Akun Baru',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: galaxyAccent,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // EMAIL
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

              // NAMA
              TextField(
                controller: _name,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Nama Lengkap',
                  labelStyle: const TextStyle(color: Colors.white70),
                  prefixIcon: const Icon(
                    Icons.person_outline,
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
                  hintText: 'Masukkan nama lengkap Anda',
                  hintStyle: const TextStyle(color: Colors.white38),
                ),
              ),
              const SizedBox(height: 16),

              // PASSWORD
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
                  hintText: 'Minimal 6 karakter',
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

              // TOMBOL DAFTAR
              ElevatedButton(
                onPressed: _loading ? null : _handleRegister,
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
                  _loading ? 'Sedang Mendaftar...' : 'Daftar Sekarang 🚀',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 16),

              TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/masuk');
                },
                child: const Text(
                  'Sudah punya akun? Masuk di sini',
                  style: TextStyle(color: galaxyAccent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
