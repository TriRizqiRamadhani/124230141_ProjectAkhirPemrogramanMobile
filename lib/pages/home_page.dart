// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../utils/format.dart';
import '../models/article.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import '../services/session_service.dart';
import '../services/app_scope.dart';
import '../services/location_service.dart'; // ✅ Tambahan
import 'profile_page.dart';
import 'suggestions_page.dart';
import 'article_detail_page.dart';

const galaxyAccent = Color(0xFFB497FF); // 💜 Lavender Accent

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _api = ApiService();
  final _notif = NotificationService();
  final _search = TextEditingController();
  final _locationService = LocationService(); // ✅ Tambahan
  int _tab = 0;
  Future<List<Article>>? _future;
  String? _cityName;
  bool _locating = true; // untuk animasi loading lokasi

  @override
  void initState() {
    super.initState();
    _future = _api.fetchArticles();
    _notif.init();
    _getUserLocation(); // ✅ Panggil service lokasi
  }

  Future<void> _getUserLocation() async {
    setState(() => _locating = true);
    final city = await _locationService.getCityName();
    if (!mounted) return;
    setState(() {
      _cityName = city ?? "Orbit tak terdeteksi 🌑";
      _locating = false;
    });
  }

  void _searchNow() {
    setState(() {
      _future = _api.fetchArticles(query: _search.text.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = sessionService;
    final pages = [
      _buildNews(context, session),
      const ProfilePage(),
      const SuggestionsPage(),
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D0D0F), Color(0xFF1A1A1D), Color(0xFF2A2A35)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(child: pages[_tab]),
      ),
      drawer: _buildDrawer(session),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  AppBar _buildAppBar() {
    if (_tab == 0) {
      return AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          children: [
            const Text(
              '🌌 Berita Antariksa',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: galaxyAccent,
                fontSize: 22,
                letterSpacing: 0.5,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                child: _locating
                    ? const Text(
                        '🛰️ Mendeteksi orbit kamu...',
                        key: ValueKey('loading'),
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                        ),
                      )
                    : Text(
                        '📍 ${_cityName ?? "Lokasi tidak diketahui"}',
                        key: const ValueKey('loaded'),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
              ),
            ),
          ],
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _search,
              style: const TextStyle(color: Colors.white),
              onSubmitted: (_) => _searchNow(),
              decoration: InputDecoration(
                hintText: '🔭 Cari berita luar angkasa...',
                hintStyle: const TextStyle(color: Colors.white60),
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white38),
                ),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white54),
                  onPressed: () {
                    _search.clear();
                    _searchNow();
                  },
                ),
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _searchNow,
            icon: const Icon(Icons.search, color: galaxyAccent),
          ),
        ],
      );
    } else if (_tab == 1) {
      return AppBar(
        backgroundColor: const Color(0xFF3D3D5C),
        title: const Text('🚀 Profil Penjelajah'),
        centerTitle: true,
      );
    } else {
      return AppBar(
        backgroundColor: const Color(0xFF2C2C54),
        title: const Text('💫 Kesan & Pesan Galaksi'),
        centerTitle: true,
      );
    }
  }

  Widget _buildDrawer(SessionService session) {
    final userName = session.user?.name ?? "Penjelajah";

    return Drawer(
      backgroundColor: const Color(0xFF1A1A1D),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF2C2C54),
                    Color(0xFF3D3D5C),
                    Color(0xFF4B0082),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundImage: AssetImage('assets/addbar.jpeg'),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '🪐 Selamat datang, $userName!',
                    style: const TextStyle(
                      color: galaxyAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const Text(
                    'Ayo jelajahi berita luar angkasa 🚀',
                    style: TextStyle(color: Colors.white60),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.logout, color: galaxyAccent),
              title: const Text(
                'Logout',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                session.logout();
                if (!mounted) return;
                Navigator.pushReplacementNamed(context, '/masuk');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B1B2F), Color(0xFF2C2C54), Color(0xFF3D3D5C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        selectedItemColor: galaxyAccent,
        unselectedItemColor: Colors.white60,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.public_outlined),
            label: 'Berita',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star_outline),
            label: 'Kesan',
          ),
        ],
      ),
    );
  }

  Widget _buildNews(BuildContext context, SessionService session) {
    return FutureBuilder<List<Article>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: galaxyAccent),
          );
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              '🛸 Gagal memuat berita: ${snapshot.error}',
              style: const TextStyle(color: Colors.redAccent),
            ),
          );
        }

        final items = snapshot.data ?? [];
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (items.isNotEmpty) {
            _notif.show(
              title: '🪐 Berita Terbaru!',
              body: 'Ada ${items.length} berita menarik di galaksi ini 🌠',
            );
          }
        });

        if (items.isEmpty) {
          return const Center(
            child: Text(
              '🌑 Tidak ada berita di orbit saat ini.',
              style: TextStyle(color: Colors.white60),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (_, i) {
            final a = items[i];
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ArticleDetailPage(article: a),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF1A1A1D),
                      Color(0xFF2A2A35),
                      Color(0xFF3B3B58),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: galaxyAccent.withOpacity(0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (a.imageUrl.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.network(a.imageUrl, fit: BoxFit.cover),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Text(
                      a.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: galaxyAccent,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatDateShort(a.publishedAt.toLocal(), withComma: true),
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      a.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, height: 1.4),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        child: const Text(
                          'Baca selengkapnya 🚀',
                          style: TextStyle(color: galaxyAccent),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ArticleDetailPage(article: a),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
