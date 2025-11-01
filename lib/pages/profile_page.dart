// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../services/app_scope.dart';

const galaxyAccent = Color(0xFFB497FF); // 💜 Lavender Accent

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = sessionService.user;
    final isPremium = user?.isSubscribed ?? false;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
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
            top: MediaQuery.of(context).padding.top + 60,
            left: 24,
            right: 24,
            bottom: 32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 🪐 Foto profil bercahaya ✨
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: galaxyAccent.withOpacity(0.4),
                          blurRadius: 25,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 65,
                      backgroundImage: const AssetImage('assets/addbar.jpeg'),
                      backgroundColor: const Color(0xff252530),
                      child: user?.photoPath.isNotEmpty == true
                          ? null
                          : const Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.white,
                            ),
                    ),
                  ),
                  Positioned(
                    bottom: 4,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Color(0xFFB497FF),
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // 🌠 Nama dan email
              Text(
                user?.name ?? '👨‍🚀 Penjelajah Galaksi',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                user?.email ?? '-',
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 24),

              // 🌌 Status keanggotaan
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isPremium
                        ? [const Color(0xFF9C27B0), galaxyAccent]
                        : [const Color(0xFF3A2E68), const Color(0xFF594A8A)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: galaxyAccent.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPremium ? Icons.star : Icons.star_border,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isPremium ? 'Explorer Premium ✨' : 'Explorer Reguler 🪐',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // 🛰️ Card informasi developer
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xff302A4A), Color(0xff564D7C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: galaxyAccent.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '👨‍💻 Galactic Developer Information',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: galaxyAccent,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Nama: Tri Rizqi Ramadhani 🌌',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'NIM: 124230141',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Mata Kuliah: Pemrograman Mobile 📱',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Dosen Pengampu: Bapak Bagus 🌠',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 36),

              // 🌟 Pesan penutup
              const Text(
                '“Setiap baris kode adalah bintang kecil di galaksi ide kita.” ✨\n'
                'Terima kasih sudah menjelajahi profil ini 💫',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white70,
                  fontStyle: FontStyle.italic,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                '🚀 Dibuat dengan semangat bintang yang penuh terpaksa & cinta yang amat menggebu pada Flutter 🌌',
                style: TextStyle(color: Colors.white60, fontSize: 13),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
