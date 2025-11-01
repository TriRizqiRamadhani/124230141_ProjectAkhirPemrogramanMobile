import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user.dart';

class DbService {
  Database? _db;
  String? _currentUser; // in-memory

  // PBKDF2 constants
  static const int _pbkdf2Iterations = 100000;
  static const int _derivedKeyLength = 32; // bytes

  // Reuse algoritma PBKDF2
  final Pbkdf2 _pbkdf2Algo = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: _pbkdf2Iterations,
    bits: _derivedKeyLength * 8,
  );

  // ---------- DB INIT ----------
  Future<void> init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'users.db');

    _db = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON;');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            email TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            photoPath TEXT NOT NULL,
            isSubscribed INTEGER NOT NULL,
            isAdmin INTEGER NOT NULL
          );
        ''');

        await db.execute('''
          CREATE TABLE auth (
            email TEXT PRIMARY KEY,
            passwordHash TEXT NOT NULL,
            FOREIGN KEY(email) REFERENCES users(email) ON DELETE CASCADE
          );
        ''');

        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);',
        );
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_auth_email ON auth(email);',
        );
      },
    );

    await _ensureDefaultAdmin();
  }

  Future<Database> get _database async {
    final db = _db;
    if (db == null) {
      throw StateError(
        'Database belum di-init. Panggil dbService.init() di main().',
      );
    }
    return db;
  }

  Future<void> _ensureDefaultAdmin() async {
    const adminEmail = 'admin@example.com';
    const adminPassword = 'admin';
    final db = await _database;

    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [adminEmail],
    );
    if (existing.isEmpty) {
      final hash = await _hash(adminPassword);
      await db.insert('users', {
        'email': adminEmail,
        'name': 'Administrator',
        'photoPath': 'assets/profile_placeholder.jpeg',
        'isSubscribed': 0,
        'isAdmin': 1,
      });
      await db.insert('auth', {'email': adminEmail, 'passwordHash': hash});
      debugPrint('✅ Default admin dibuat ($adminEmail / $adminPassword)');
    }
  }

  // ---------- REGISTER ----------
  Future<bool> register(String email, String name, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    final db = await _database;

    final check = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
    );
    if (check.isNotEmpty) return false;

    final hash = await _hash(password);
    await db.insert('users', {
      'email': normalizedEmail,
      'name': name,
      'photoPath': 'assets/profile_placeholder.jpeg',
      'isSubscribed': 0,
      'isAdmin': 0,
    });
    await db.insert('auth', {'email': normalizedEmail, 'passwordHash': hash});
    debugPrint('✅ User registered: $normalizedEmail');
    return true;
  }

  // ---------- LOGIN ----------
  Future<AppUser?> login(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    final db = await _database;

    final userRes = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
    );
    if (userRes.isEmpty) return null;

    final authRes = await db.query(
      'auth',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
    );
    if (authRes.isEmpty) return null;

    final storedHash = authRes.first['passwordHash'] as String;
    final ok = await _verifyPassword(password, storedHash);
    if (!ok) return null;

    final user = AppUser.fromMap(Map<String, dynamic>.from(userRes.first));
    _currentUser = normalizedEmail;
    return user;
  }

  // ---------- LOGOUT ----------
  void logout() {
    _currentUser = null;
  }

  // ---------- CURRENT USER ----------
  Future<AppUser?> getCurrentUser() async {
    if (_currentUser == null) return null;
    final db = await _database;
    final res = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [_currentUser],
    );
    if (res.isEmpty) return null;
    return AppUser.fromMap(Map<String, dynamic>.from(res.first));
  }

  // ---------- GET ALL USERS ----------
  Future<List<AppUser>> getAllUsers() async {
    final db = await _database;
    final result = await db.query('users');
    return result
        .map((e) => AppUser.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  // ---------- UPDATE USER ----------
  Future<void> updateUser(AppUser user) async {
    final db = await _database;
    await db.update(
      'users',
      user.toMap(),
      where: 'email = ?',
      whereArgs: [user.email.trim().toLowerCase()],
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------- PASSWORD HASHING (PBKDF2 via cryptography) ----------

  String _generateSaltBase64([int length = 16]) {
    final rnd = Random.secure();
    final bytes = List<int>.generate(length, (_) => rnd.nextInt(256));
    return base64Encode(bytes);
  }

  Future<String> _hash(String password) async {
    final saltB64 = _generateSaltBase64();
    final salt = base64Decode(saltB64);
    final key = await _pbkdf2Algo.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    final hashBytes = await key.extractBytes();
    final dkB64 = base64Encode(hashBytes);
    return '$_pbkdf2Iterations\$$saltB64\$$dkB64';
  }

  Future<bool> _verifyPassword(String password, String storedHash) async {
    try {
      final parts = storedHash.split('\$');
      if (parts.length != 3) return false;
      final iterations = int.tryParse(parts[0]) ?? _pbkdf2Iterations;
      final salt = base64Decode(parts[1]);
      final expected = base64Decode(parts[2]);

      final algo = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: iterations,
        bits: expected.length * 8,
      );
      final derivedKey = await algo.deriveKey(
        secretKey: SecretKey(utf8.encode(password)),
        nonce: salt,
      );
      final derived = await derivedKey.extractBytes();

      // constant-time comparison
      if (derived.length != expected.length) return false;
      int diff = 0;
      for (int i = 0; i < derived.length; i++) {
        diff |= derived[i] ^ expected[i];
      }
      return diff == 0;
    } catch (e) {
      debugPrint('❌ Password verification failed: $e');
      return false;
    }
  }

  // ---------- ADMIN: HASH PREVIEW ----------
  Future<String?> getPasswordHashPreview(
    String email, {
    int length = 12,
  }) async {
    try {
      final db = await _database;
      final res = await db.query(
        'auth',
        columns: ['passwordHash'],
        where: 'email = ?',
        whereArgs: [email.trim().toLowerCase()],
        limit: 1,
      );

      if (res.isEmpty) return null;
      final stored = (res.first['passwordHash'] ?? '').toString();
      if (stored.isEmpty) return '(kosong)';

      final preview = stored.substring(
        0,
        stored.length < length ? stored.length : length,
      );
      return '$preview...';
    } catch (e) {
      debugPrint('❌ Error reading password hash preview: $e');
      return '(error)';
    }
  }
}
