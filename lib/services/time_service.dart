class TimeService {
  // Offset dari UTC untuk setiap zona waktu (dalam jam)
  static const Map<String, Duration> offsets = {
    'WIB': Duration(hours: 7),
    'WITA': Duration(hours: 8),
    'WIT': Duration(hours: 9),
    'LONDON': Duration(hours: 0), // UTC
  };

  /// Konversi waktu ke zona tertentu berdasarkan offset-nya
  Future<DateTime> convertToTZ(DateTime baseTime, String label) async {
    final utc = baseTime.toUtc();
    final offset = offsets[label] ?? const Duration(hours: 7); // Default: WIB
    return utc.add(offset);
  }
}
