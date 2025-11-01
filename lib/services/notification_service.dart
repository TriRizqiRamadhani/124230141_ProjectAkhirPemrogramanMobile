
import 'package:flutter/foundation.dart';

class NotificationService {
  Future<void> init() async {
    debugPrint('NotificationService initialized');
  }

  Future<void> show({
    required String title,
    required String body,
    String? payload,
  }) async {
    // For now, just print the notification
    debugPrint('=== NOTIFICATION ===');
    debugPrint('Title: $title');
    debugPrint('Body: $body');
    if (payload != null) debugPrint('Payload: $payload');
    debugPrint('==================');
  }
}
