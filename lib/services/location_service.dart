import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  /// 🔹 Mengecek izin dan status layanan lokasi
  Future<bool> _checkPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint("⚠️ Layanan lokasi tidak aktif.");
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint("🚫 Izin lokasi ditolak oleh pengguna.");
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint("❌ Izin lokasi permanen ditolak.");
      return false;
    }

    return true;
  }

  /// 🛰️ Ambil posisi pengguna (latitude & longitude)
  Future<Position?> getCurrentPosition() async {
    try {
      final allowed = await _checkPermission();
      if (!allowed) return null;

      // ✅ Gunakan LocationSettings sesuai versi terbaru geolocator
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low, // ganti desiredAccuracy
          distanceFilter: 10, // update posisi bila pindah ≥ 10 meter
        ),
      );

      debugPrint(
        "📍 Posisi didapat: ${position.latitude}, ${position.longitude}",
      );
      return position;
    } catch (e) {
      debugPrint("💥 Error saat mengambil posisi: $e");
      return null;
    }
  }

  /// 🌍 Ambil nama kota dari koordinat pengguna
  Future<String?> getCityName() async {
    try {
      final position = await getCurrentPosition();
      if (position == null) return null;

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) return null;

      final city = placemarks.first.locality ?? "Orbit Tak Teridentifikasi 🌌";
      debugPrint("🌆 Lokasi pengguna: $city");
      return city;
    } catch (e) {
      debugPrint("💥 Gagal mendeteksi nama kota: $e");
      return null;
    }
  }

  /// 🔒 Mengecek apakah lokasi aktif dan diizinkan
  Future<bool> isLocationAvailable() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }
}
