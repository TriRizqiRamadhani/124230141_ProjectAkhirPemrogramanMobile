import 'package:flutter/material.dart';
import 'db_service.dart';
import 'session_service.dart';

/// Inisialisasi global services agar bisa diakses dari seluruh aplikasi
final DbService dbService = DbService();
final SessionService sessionService = SessionService(dbService);

/// Pastikan init() ini dipanggil di main() sebelum runApp()
Future<void> initAppServices() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dbService.init(); // 🔹 Inisialisasi database SQLite
  await sessionService.init(); // 🔹 Inisialisasi session user (jika ada)
}
