import 'package:flutter/material.dart';
import '../services/app_scope.dart';
import '../models/user.dart';

const galaxyAccent = Color(0xFFB497FF); // 💜 Lavender utama

class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final current = sessionService.user;

    // 🔒 Proteksi akses admin
    if (current == null) {
      return _buildAccessPage(
        context,
        title: 'Akses Admin',
        message: 'Anda harus login sebagai admin untuk melihat halaman ini.',
        buttonLabel: 'Masuk',
        onPressed: () => Navigator.pushNamed(context, '/masuk'),
      );
    }

    if (!current.isAdmin) {
      return _buildAccessPage(
        context,
        title: 'Akses Ditolak',
        message: 'Akses ditolak. Anda bukan admin.',
        buttonLabel: 'Kembali',
        onPressed: () => Navigator.pop(context),
      );
    }

    // 🌌 Jika admin valid → tampilkan daftar user
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          '👨‍🚀 Daftar Pengguna Terdaftar',
          style: TextStyle(fontWeight: FontWeight.bold, color: galaxyAccent),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1B1B2F), Color(0xFF2C2C54), Color(0xFF3D3D5C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: galaxyAccent),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: const Color(0xFF1E1B3A),
                  title: const Text(
                    'Konfirmasi Logout',
                    style: TextStyle(color: galaxyAccent),
                  ),
                  content: const Text(
                    'Anda yakin ingin logout?',
                    style: TextStyle(color: Colors.white70),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text(
                        'Batal',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text(
                        'Logout',
                        style: TextStyle(color: galaxyAccent),
                      ),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                sessionService.logout();
                if (!context.mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/masuk',
                  (_) => false,
                );
              }
            },
          ),
        ],
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D0D0F), Color(0xFF1A1A1D), Color(0xFF2A2A35)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          image: DecorationImage(
            image: AssetImage('assets/stars_bg.jpeg'),
            fit: BoxFit.cover,
            opacity: 0.06,
          ),
        ),
        child: FutureBuilder<List<AppUser>>(
          future: dbService.getAllUsers(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: galaxyAccent),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  '🛸 Gagal memuat data: ${snapshot.error}',
                  style: const TextStyle(color: Colors.redAccent),
                ),
              );
            }

            final users = snapshot.data ?? [];
            if (users.isEmpty) {
              return const Center(
                child: Text(
                  '🌑 Belum ada pengguna terdaftar.',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              );
            }

            // ✅ Tabel data user
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
              scrollDirection: Axis.horizontal,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1B3A).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: galaxyAccent.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(8),
                child: DataTable(
                  headingTextStyle: const TextStyle(
                    color: galaxyAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  dataTextStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                  columnSpacing: 24,
                  columns: const [
                    DataColumn(label: Text('Nama')),
                    DataColumn(label: Text('Email')),
                    DataColumn(label: Text('Password')),
                    DataColumn(label: Text('Subscribed')),
                    DataColumn(label: Text('Admin')),
                  ],
                  rows: users.map((u) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundImage: AssetImage(u.photoPath),
                              ),
                              const SizedBox(width: 8),
                              Text(u.name),
                            ],
                          ),
                        ),
                        DataCell(Text(u.email)),
                        DataCell(
                          FutureBuilder<String?>(
                            future: dbService.getPasswordHashPreview(u.email),
                            builder: (context, pwSnapshot) {
                              if (pwSnapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Text('...');
                              }
                              if (pwSnapshot.hasError) {
                                return const Text(
                                  '(error)',
                                  style: TextStyle(color: Colors.redAccent),
                                );
                              }
                              final pw = pwSnapshot.data ?? '(tidak tersedia)';
                              return Text(pw);
                            },
                          ),
                        ),
                        DataCell(
                          Icon(
                            u.isSubscribed
                                ? Icons.check_circle
                                : Icons.remove_circle_outline,
                            color: u.isSubscribed
                                ? Colors.greenAccent
                                : Colors.red,
                          ),
                        ),
                        DataCell(
                          Icon(
                            u.isAdmin
                                ? Icons.check_circle
                                : Icons.remove_circle_outline,
                            color: u.isAdmin
                                ? Colors.amberAccent
                                : Colors.white54,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // 📦 Widget akses (login / ditolak)
  Scaffold _buildAccessPage(
    BuildContext context, {
    required String title,
    required String message,
    required String buttonLabel,
    required VoidCallback onPressed,
  }) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF2C2C54),
      ),
      body: _buildCenteredMessage(
        context,
        message,
        buttonLabel: buttonLabel,
        onPressed: onPressed,
      ),
    );
  }

  // 📦 Widget pesan tengah
  Widget _buildCenteredMessage(
    BuildContext context,
    String message, {
    required String buttonLabel,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D0D0F), Color(0xFF1A1A1D), Color(0xFF2A2A35)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: galaxyAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}
