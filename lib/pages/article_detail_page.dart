// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/article.dart';
import '../models/exchange_rates.dart';
import '../services/currency_service.dart';
import '../services/time_service.dart';
import '../services/app_scope.dart';
import '../utils/format.dart';
import 'profile_page.dart';

class ArticleDetailPage extends StatefulWidget {
  final Article article;
  const ArticleDetailPage({super.key, required this.article});

  @override
  State<ArticleDetailPage> createState() => _ArticleDetailPageState();
}

class _ArticleDetailPageState extends State<ArticleDetailPage> {
  final _currency = CurrencyService();
  final _time = TimeService();
  final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  String _tz = 'WIB';
  bool _allowed = false;
  ExchangeRates? _rates;
  String _selectedPlan = 'monthly';
  String _selectedCurrency = 'IDR';
  Future<DateTime>? _convertedTimeFuture;

  static const double _monthlyPriceIdr = 35000;
  static const double _yearlyPriceIdr = 350000;

  @override
  void initState() {
    super.initState();
    _initLocalNotifications();
    _ensurePermission();
    _convertedTimeFuture = _time.convertToTZ(widget.article.publishedAt, _tz);
  }

  Future<void> _initLocalNotifications() async {
    final status = await Permission.notification.status;
    if (!status.isGranted) await Permission.notification.request();
    if (!mounted) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _localNotif.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) async {
        if (!mounted) return;
        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProfilePage()),
          );
        }
      },
    );
  }

  Future<void> _showLocalNotification(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'premium_channel_id',
      'Premium Subscription',
      channelDescription: 'Notifikasi langganan PREMIUMISME',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );
    const iosDetails = DarwinNotificationDetails();
    const platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotif.show(0, title, body, platformDetails);
  }

  Future<void> _ensurePermission() async {
    setState(() => _allowed = sessionService.user?.isSubscribed ?? false);
    final rates = await _currency.fetchRates();
    if (!mounted) return;
    setState(() => _rates = rates);
  }

  Future<void> _showSubscriptionDialog() async {
    if (!mounted) return;
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (_) => _buildSubscriptionDialog(),
        barrierDismissible: true,
      );
    }
  }

  Widget _buildPlanRadioTile({
    required String value,
    required String title,
    required StateSetter setDialogState,
  }) {
    return RadioListTile<String>(
      dense: true,
      value: value,
      groupValue: _selectedPlan,
      onChanged: (v) {
        if (!mounted) return;
        setDialogState(() => _selectedPlan = v ?? 'monthly');
      },
      title: Text(title, style: const TextStyle(color: Colors.white70)),
      activeColor: const Color(0xFFB497FF), // 💜 Lavender Accent
    );
  }

  Widget _buildSubscriptionDialog() {
    final rates = _rates;
    if (rates == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return StatefulBuilder(
      builder: (context, setDialogState) {
        final basePrice = _selectedPlan == 'monthly'
            ? _monthlyPriceIdr
            : _yearlyPriceIdr;
        final convertedPrice = _currency.convertToTarget(
          basePrice,
          _selectedCurrency,
          rates,
        );
        final formattedPrice = _currency.formatCurrency(
          convertedPrice,
          _selectedCurrency,
        );

        return AlertDialog(
          backgroundColor: const Color(0xff181820),
          title: const Text(
            '🌌 Berlangganan Premium',
            style: TextStyle(color: Color(0xFFB497FF)),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dapatkan akses ke seluruh galaksi artikel eksklusif 🚀:',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                _buildFeature(
                  Icons.auto_awesome,
                  'Artikel lengkap tanpa batas',
                ),
                _buildFeature(
                  Icons.star_border,
                  'Akses konten eksklusif & update cepat',
                ),
                const Divider(color: Colors.white24, height: 32),
                const Text(
                  'Pilih Paket Langganan:',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xff252530),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      _buildPlanRadioTile(
                        value: 'monthly',
                        title: 'Bulanan',
                        setDialogState: setDialogState,
                      ),
                      const Divider(height: 1, color: Colors.white12),
                      _buildPlanRadioTile(
                        value: 'yearly',
                        title: 'Tahunan',
                        setDialogState: setDialogState,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pilih Mata Uang:',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xff252530),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      dropdownColor: const Color(0xff252530),
                      value: _selectedCurrency,
                      isExpanded: true,
                      items: _currency.getAvailableCurrencies().map((currency) {
                        return DropdownMenuItem(
                          value: currency['code'],
                          child: Row(
                            children: [
                              Text(
                                currency['symbol']!,
                                style: const TextStyle(
                                  color: Color(0xFFB497FF),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${currency['code']} - ${currency['name']}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (!mounted) return;
                        setDialogState(() => _selectedCurrency = v!);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Total Pembayaran:',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xff302A4A),
                        Color(0xff564D7C),
                        Color(0xff8B7CD6),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        formattedPrice,
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Langganan ${_selectedPlan == "monthly" ? "Bulanan" : "Tahunan"}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (!mounted) return;
                Navigator.pop(context);
              },
              child: const Text(
                'Batal',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB497FF),
                foregroundColor: Colors.black,
              ),
              onPressed: _showPaymentConfirmation,
              child: const Text('Lanjutkan 🚀'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFeature(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFB497FF)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  Future<void> _showPaymentConfirmation() async {
    if (!mounted) return;
    Navigator.pop(context);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xff181820),
        title: const Text(
          '🪙 Konfirmasi Pembayaran QRIS',
          style: TextStyle(color: Color(0xFFB497FF)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/qris_placeholder.png', height: 200),
            const SizedBox(height: 16),
            const Text(
              'Silakan scan kode QRIS di atas untuk melanjutkan langganan premium 🌌',
              style: TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (!mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Batal', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB497FF),
              foregroundColor: Colors.black,
            ),
            onPressed: _completeSubscription,
            child: const Text('Selesai ✅'),
          ),
        ],
      ),
    );
  }

  Future<void> _completeSubscription() async {
    final user = sessionService.user;
    if (user == null) return;

    final ok = await sessionService.activateSubscription();
    if (!mounted) return;

    if (ok) {
      final name = user.name.isNotEmpty ? user.name : "Explorer";
      await _showLocalNotification(
        'Berlangganan Berhasil 🌟',
        'Selamat $name! Kini kamu memiliki akses Premium ke seluruh galaksi berita!',
      );
      if (!mounted) return;
      Navigator.pop(context);
      setState(() => _allowed = true);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProfilePage()),
      );
    }
  }

  Future<void> _openSourceUrl() async {
    String url = widget.article.url.trim();
    if (url.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Artikel ini tidak memiliki tautan sumber'),
        ),
      );
      return;
    }
    if (!url.startsWith('http')) url = 'https://$url';
    final uri = Uri.tryParse(url);
    if (uri == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('URL tidak valid')));
      return;
    }
    try {
      final success = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!mounted) return;
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka tautan')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          widget.article.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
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
            opacity: 0.08,
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
            left: 16,
            right: 16,
            bottom: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.article.imageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    widget.article.imageUrl,
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                widget.article.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 18,
                    color: Color(0xFFB497FF),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    dropdownColor: const Color(0xff252530),
                    value: _tz,
                    style: const TextStyle(color: Colors.white70),
                    items: const [
                      DropdownMenuItem(value: 'WIB', child: Text('WIB')),
                      DropdownMenuItem(value: 'WITA', child: Text('WITA')),
                      DropdownMenuItem(value: 'WIT', child: Text('WIT')),
                      DropdownMenuItem(value: 'LONDON', child: Text('London')),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _tz = v;
                        _convertedTimeFuture = _time.convertToTZ(
                          widget.article.publishedAt,
                          _tz,
                        );
                      });
                    },
                    underline: Container(),
                  ),
                  const SizedBox(width: 8),
                  FutureBuilder<DateTime>(
                    future: _convertedTimeFuture,
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Text(
                          '...',
                          style: TextStyle(color: Colors.white70),
                        );
                      }
                      final dt = snap.data ?? DateTime.now();
                      return Text(
                        '${formatDateShort(dt)} ($_tz)',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (!_allowed) ...[
                const Text(
                  '🌌 Artikel ini hanya tersedia untuk pelanggan premium.',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (_rates == null) {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => const AlertDialog(
                            backgroundColor: Color(0xff181820),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(
                                  color: Color(0xFFB497FF),
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Memuat informasi harga...',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        );
                        await _ensurePermission();
                        if (!mounted) return;
                        if (context.mounted) Navigator.of(context).pop();
                      }
                      _showSubscriptionDialog();
                    },
                    icon: const Icon(Icons.star, color: Colors.black),
                    label: const Text('Langganan Premium'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB497FF),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.article.summary,
                  style: const TextStyle(color: Colors.white70, height: 1.6),
                ),
              ] else ...[
                Text(
                  widget.article.summary,
                  style: const TextStyle(color: Colors.white, height: 1.6),
                ),
                const SizedBox(height: 24),
                Center(
                  child: OutlinedButton.icon(
                    onPressed: _openSourceUrl,
                    icon: const Icon(
                      Icons.open_in_new,
                      color: Color(0xFFB497FF),
                    ),
                    label: const Text(
                      'Buka Sumber Berita',
                      style: TextStyle(color: Color(0xFFB497FF)),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFB497FF)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
