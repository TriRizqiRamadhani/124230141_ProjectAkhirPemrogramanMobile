// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

const galaxyAccent = Color(0xFFB497FF); // 💜 Lavender accent

class SuggestionsPage extends StatelessWidget {
  const SuggestionsPage({super.key});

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
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 60,
            left: 24,
            right: 24,
            bottom: 40,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 🪐 Foto profil dan nama developer
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: galaxyAccent.withOpacity(0.5),
                          blurRadius: 25,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: const CircleAvatar(
                      radius: 60,
                      backgroundImage: AssetImage('assets/dev.jpg'),
                      backgroundColor: Color(0xff252530),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Tri Rizqi Ramadhani 🌌',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                '124230141 | Mobile Programming 🚀',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 32),

              // 🌠 Kesan
              _buildGalaxyCard(
                emoji: '🌠',
                title: 'Kesan Selama Mengerjakan Aplikasi',
                gradientColors: const [Color(0xff3A2E68), Color(0xff5B4C8A)],
                content:
                    'Selama ngerjain proyek ini, rasanya bukan belajar tapi survival mode. '
                    'Materi praktikum belum diajarin, tapi tugas udah meluncur duluan kayak roket tanpa GPS. '
                    'Akhirnya harus belajar sendiri sambil begadang tiga hari penuh, ditemani error yang muncul tiap kali udah mau nyerah. '
                    'Rasanya kayak begadang main Fish It tapi secret-nya gak naik-naik — capek, tapi tetep dilanjutin karena udah terlanjur jauh. '
                    'Tapi yaudahlah, yang penting proyeknya kelar... walaupun mental udah di tahap try-catch-finally tanpa recovery. 💀',
              ),
              const SizedBox(height: 24),

              // 🪐 Saran
              _buildGalaxyCard(
                emoji: '🪐',
                title: 'Saran untuk Mata Kuliah Mobile Programming',
                gradientColors: const [Color(0xff352B5C), Color(0xff6C5BA8)],
                content:
                    'Mata kuliah ini sungguh luar biasa — terutama dalam hal menguji batas waktu dan kesabaran mahasiswa 🌚.'
                    'Tugas datang secepat meteor jatuh, dan deadline-nya bahkan kadang terasa lebih cepat dari kecepatan cahaya 🚀.'
                    'Rasanya kami benar-benar dilatih untuk jadi developer galaksi: bisa ngoding, ngopi, dan ngerjain tiga deadline sekaligus tanpa kehilangan gravitasi 😵‍💫.'
                    'Tapi ya, di balik semua itu... setidaknya kami jadi tahu bagaimana rasanya hidup di orbit tanpa waktu tidur 🪐.',
              ),
              const SizedBox(height: 24),

              // 🚀 Harapan
              _buildGalaxyCard(
                emoji: '🚀',
                title: 'Harapan ke Depan',
                gradientColors: const [Color(0xff46397A), Color(0xff7E57C2)],
                content:
                    'Aku berharap bisa terus berkembang menjadi developer yang mampu menjelajahi setiap galaksi teknologi 🌌. '
                    'Flutter jadi kapal utamaku untuk menciptakan aplikasi yang indah dan efisien 💙. '
                    'Terima kasih untuk semua bimbingan dan inspirasi dari mata kuliah ini — perjalanan ini baru dimulai 🌠.',
              ),

              const SizedBox(height: 50),

              // ✨ Footer ucapan
              const Divider(
                thickness: 1.2,
                color: Colors.white24,
                indent: 50,
                endIndent: 50,
              ),
              const SizedBox(height: 16),
              const Text(
                '💫 Terima kasih kepada Pak Bagus Dosen mata kuliah Mobile Programming 💫\n'
                'Mata Kuliah ini banyak pelajaran yang bisa saya ambil salah satunya belajar untuk tidak tidur selama 3 hari 🌟',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                  color: Colors.white70,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                '🚀 Dibuat dengan semangat bintang yang penuh terpaksa & cinta yang amat menggebu pada Flutter 🌌',
                style: TextStyle(fontSize: 14, color: Colors.white54),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // 🌌 Widget reusable untuk kartu galaksi
  Widget _buildGalaxyCard({
    required String emoji,
    required String title,
    required String content,
    required List<Color> gradientColors,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: gradientColors.last.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$emoji $title',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: galaxyAccent,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Colors.white,
            ),
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }
}
