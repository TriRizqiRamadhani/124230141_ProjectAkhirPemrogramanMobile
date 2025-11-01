import 'package:flutter/foundation.dart';
import '../models/user.dart';
import 'db_service.dart';

class SessionService extends ChangeNotifier {
  final DbService db;
  AppUser? _user;
  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;

  SessionService(this.db);

  /// Load session user terakhir dari database
  Future<void> init() async {
    try {
      _user = await db.getCurrentUser(); // ✅ pakai await karena async
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading session: $e');
    }
  }

  /// Login user dengan email dan password
  Future<bool> login(String email, String password) async {
    try {
      final u = await db.login(email, password); // ✅ await juga
      if (u != null) {
        _user = u;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error during login: $e');
      return false;
    }
  }

  /// Registrasi user baru
  Future<bool> register(String email, String name, String password) async {
    try {
      final ok = await db.register(email, name, password);
      if (ok) {
        // auto-login setelah register
        return await login(email, password);
      }
      return false;
    } catch (e) {
      debugPrint('Error during registration: $e');
      return false;
    }
  }

  /// Logout user aktif
  Future<void> logout() async {
    try {
      db.logout(); // ✅ hapus await
      _user = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Error during logout: $e');
    }
  }

  /// Aktivasi langganan premium
  Future<bool> activateSubscription() async {
    if (_user == null) return false;
    try {
      final updatedUser = _user!.copyWith(isSubscribed: true);
      await db.updateUser(updatedUser);
      _user = updatedUser;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error activating subscription: $e');
      return false;
    }
  }
}
