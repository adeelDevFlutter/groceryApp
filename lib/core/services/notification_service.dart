import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// ── Background message handler (top-level function) ──
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(
    RemoteMessage message) async {
  print('📬 Background message: ${message.messageId}');
}

class NotificationService {
  static final _fcm = FirebaseMessaging.instance;

  static Future<void> init() async {
    // Request permission
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Register background handler
    FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler);

    // Auto-subscribe to restock topic
    await _fcm.subscribeToTopic('restock_alerts');
    print('✅ Subscribed to restock_alerts topic');

    // Get FCM token (useful for testing)
    final token = await _fcm.getToken();
    print('📱 FCM Token: $token');

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // Handle notification tap when app in background
    FirebaseMessaging.onMessageOpenedApp.listen(_onNotificationTap);

    // Handle notification tap when app was terminated
    final initial = await _fcm.getInitialMessage();
    if (initial != null) _onNotificationTap(initial);
  }

  static void _onForegroundMessage(RemoteMessage message) {
    final title = message.notification?.title ?? '';
    final body  = message.notification?.body  ?? '';
    final data  = message.data;

    print('📬 Foreground: $title — $body');

    // Show in-app snackbar for foreground notifications
    Get.snackbar(
      title,
      body,
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF4CAF50),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 5),
      icon: const Padding(
        padding: EdgeInsets.only(left: 8),
        child: Icon(Icons.notifications_active_rounded,
            color: Colors.white, size: 26),
      ),
      shouldIconPulse: true,
      mainButton: data['type'] == 'restock'
          ? TextButton(
              onPressed: () {
                Get.back(); // close snackbar
                // Navigate to home to see restocked product
              },
              child: const Text('View',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700)),
            )
          : null,
    );
  }

  static void _onNotificationTap(RemoteMessage message) {
    print('👆 Notification tapped: ${message.data}');
    // Add navigation logic here if needed
  }

  /// Call this when user explicitly unsubscribes
  static Future<void> unsubscribeRestock() async {
    await _fcm.unsubscribeFromTopic('restock_alerts');
  }

  static Future<void> subscribeRestock() async {
    await _fcm.subscribeToTopic('restock_alerts');
  }
}