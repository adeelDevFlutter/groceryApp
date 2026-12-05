// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// // ── Background message handler (top-level function) ──
// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(
//     RemoteMessage message) async {
//   print('📬 Background message: ${message.messageId}');
// }

// class NotificationService {
//   static final _fcm = FirebaseMessaging.instance;

//   static Future<void> init() async {
//     // Request permission
//     await _fcm.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//     );

//     // Register background handler
//     FirebaseMessaging.onBackgroundMessage(
//         _firebaseMessagingBackgroundHandler);

//     // Auto-subscribe to restock topic
//     await _fcm.subscribeToTopic('restock_alerts');
//     print('✅ Subscribed to restock_alerts topic');

//     // Get FCM token (useful for testing)
//     final token = await _fcm.getToken();
//     print('📱 FCM Token: $token');

//     // Handle foreground messages
//     FirebaseMessaging.onMessage.listen(_onForegroundMessage);

//     // Handle notification tap when app in background
//     FirebaseMessaging.onMessageOpenedApp.listen(_onNotificationTap);

//     // Handle notification tap when app was terminated
//     final initial = await _fcm.getInitialMessage();
//     if (initial != null) _onNotificationTap(initial);
//   }

//   static void _onForegroundMessage(RemoteMessage message) {
//     final title = message.notification?.title ?? '';
//     final body  = message.notification?.body  ?? '';
//     final data  = message.data;

//     print('📬 Foreground: $title — $body');

//     // Show in-app snackbar for foreground notifications
//     Get.snackbar(
//       title,
//       body,
//       snackPosition: SnackPosition.TOP,
//       backgroundColor: const Color(0xFF4CAF50),
//       colorText: Colors.white,
//       margin: const EdgeInsets.all(16),
//       borderRadius: 14,
//       duration: const Duration(seconds: 5),
//       icon: const Padding(
//         padding: EdgeInsets.only(left: 8),
//         child: Icon(Icons.notifications_active_rounded,
//             color: Colors.white, size: 26),
//       ),
//       shouldIconPulse: true,
//       mainButton: data['type'] == 'restock'
//           ? TextButton(
//               onPressed: () {
//                 Get.back(); // close snackbar
//                 // Navigate to home to see restocked product
//               },
//               child: const Text('View',
//                   style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w700)),
//             )
//           : null,
//     );
//   }

//   static void _onNotificationTap(RemoteMessage message) {
//     print('👆 Notification tapped: ${message.data}');
//     // Add navigation logic here if needed
//   }

//   /// Call this when user explicitly unsubscribes
//   static Future<void> unsubscribeRestock() async {
//     await _fcm.unsubscribeFromTopic('restock_alerts');
//   }

//   static Future<void> subscribeRestock() async {
//     await _fcm.subscribeToTopic('restock_alerts');
//   }
// }






import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/favourate_controller.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/theme/app_colors.dart';


@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(
    RemoteMessage message) async {
  debugPrint(
    '📬 Background notification: ${message.messageId}',
  );
}

class NotificationService {
  NotificationService._();

  static final FirebaseMessaging _fcm =
      FirebaseMessaging.instance;

  /// Legacy global restock topic. Kept only so old installs can
  /// be unsubscribed from it (see unsubscribeRestock). New
  /// restock notifications MUST use a per-product topic instead
  /// — see restockTopicFor() — so only users who favourited
  /// THAT product (and have notifications on) get the alert.
  static const String restockTopic = 'restock_alerts';

  /// Per-product restock topic, e.g. 'restock_6a14c8ec...'.
  /// The admin / backend must send a restock push to exactly
  /// this topic when a product comes back in stock.
  ///
  /// LIMITATION (important): favourites live only in Hive on
  /// the user's own phone. The server does NOT know who
  /// favourited what, so the app can only subscribe this device
  /// to the topics of its own favourites. The backend cannot
  /// target "users who favourited product X" from the server
  /// side — it can only publish to the product's topic, and
  /// only subscribed devices receive it.
  static String restockTopicFor(String productId) =>
      'restock_$productId';

  static bool _initialized = false;

  static bool _permissionGranted = false;

  static bool get permissionGranted => _permissionGranted;

  // ─────────────────────────────────────────────
  // INITIALIZE
  // ─────────────────────────────────────────────

  static Future<void> init() async {
    if (_initialized) return;

    _initialized = true;

    try {
      // Background handler
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      // Request notification permission.
      await requestPermission();

      // Foreground notifications
      FirebaseMessaging.onMessage.listen(
        _onForegroundMessage,
      );

      // Notification opened while app is in background
      FirebaseMessaging.onMessageOpenedApp.listen(
        _onNotificationTap,
      );

      // Notification opened from terminated state
      final initialMessage =
          await _fcm.getInitialMessage();

      if (initialMessage != null) {
        _onNotificationTap(initialMessage);
      }

      // Token
      final token = await _fcm.getToken();

      debugPrint('📱 FCM Token: $token');

      // IMPORTANT:
      // We DO NOT subscribe here.
      //
      // Subscription is controlled by ProfileController
      // after checking the user's preference.
    } catch (e) {
      debugPrint(
        '❌ NotificationService.init: $e',
      );
    }
  }

  // ─────────────────────────────────────────────
  // PERMISSION
  // ─────────────────────────────────────────────

  static Future<NotificationPermissionStatus>
      requestPermission() async {
    try {
      final settings =
          await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      _permissionGranted =
          settings.authorizationStatus ==
                  AuthorizationStatus.authorized ||
              settings.authorizationStatus ==
                  AuthorizationStatus.provisional;

      debugPrint(
        '🔔 Notification permission: '
        '${settings.authorizationStatus}',
      );

      return NotificationPermissionStatus(
        authorizationStatus:
            settings.authorizationStatus,
        isGranted: _permissionGranted,
      );
    } catch (e) {
      debugPrint(
        '❌ Notification permission error: $e',
      );

      _permissionGranted = false;

      return NotificationPermissionStatus(
        authorizationStatus:
            AuthorizationStatus.denied,
        isGranted: false,
      );
    }
  }

  // ─────────────────────────────────────────────
  // CHECK CURRENT PERMISSION
  // ─────────────────────────────────────────────

  static Future<bool> hasPermission() async {
    try {
      final settings =
          await _fcm.getNotificationSettings();

      final status =
          settings.authorizationStatus;

      _permissionGranted =
          status ==
                  AuthorizationStatus.authorized ||
              status ==
                  AuthorizationStatus.provisional;

      return _permissionGranted;
    } catch (e) {
      debugPrint(
        '❌ hasPermission: $e',
      );

      return false;
    }
  }

  // ─────────────────────────────────────────────
  // ENABLE NOTIFICATIONS
  // ─────────────────────────────────────────────

  static Future<void> enableNotifications() async {
  final settings = await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  final allowed =
      settings.authorizationStatus == AuthorizationStatus.authorized ||
      settings.authorizationStatus == AuthorizationStatus.provisional;

  if (!allowed) {
    Get.find<ProfileController>().notificationsEnabled = false;
    Get.find<ProfileController>().update();
    return;
  }

  await NotificationService.subscribeRestock();

  await saveNotificationPreference(true);

  Get.find<ProfileController>().update();
}

  static Future<void> saveNotificationPreference(bool enabled) async {
    Get.find<ProfileController>().notificationsEnabled = enabled;
  }

  // ─────────────────────────────────────────────
  // OPEN APP SETTINGS
  // ─────────────────────────────────────────────

  static Future<void> openNotificationSettings() async {
    final settings = await FirebaseMessaging.instance.getNotificationSettings();

if (settings.authorizationStatus ==
    AuthorizationStatus.authorized) {
  // Permission granted
}
  }

  // ─────────────────────────────────────────────
  // DISABLE NOTIFICATIONS
  // ─────────────────────────────────────────────

  static Future<void> disableNotifications() async {
  await NotificationService.unsubscribeRestock();

  Get.find<ProfileController>().notificationsEnabled = false;
  await saveNotificationPreference(false);

  Get.find<ProfileController>().update();
}

  // ─────────────────────────────────────────────
  // SUBSCRIBE
  // ─────────────────────────────────────────────

  /// Subscribes this device to the restock topics of the user's
  /// favourite products only (plus unsubscribes the legacy
  /// global topic, so an old install stops getting every
  /// restock). Called when notifications are turned on.
  static Future<void> subscribeRestock() async {
    // Migrate old installs off the global topic.
    await unsubscribeFromTopic(restockTopic);

    try {
      if (!Get.isRegistered<FavouritesController>()) {
        debugPrint(
          'ℹ️ subscribeRestock: no favourites controller yet',
        );
        return;
      }

      final favourites = Get.find<FavouritesController>().favourites;

      for (final product in favourites) {
        await subscribeRestockProduct(product.id);
      }
    } catch (e) {
      debugPrint(
        '❌ subscribeRestock: $e',
      );
    }
  }

  /// Subscribes to ONE product's restock topic.
  /// Call when the user favourites a product (and notifications
  /// are on — the caller checks that).
  static Future<void> subscribeRestockProduct(
    String productId,
  ) async {
    await _subscribeToTopic(restockTopicFor(productId));
  }

  /// Unsubscribes from ONE product's restock topic.
  /// Call when the user un-favourites a product.
  static Future<void> unsubscribeRestockProduct(
    String productId,
  ) async {
    await unsubscribeFromTopic(restockTopicFor(productId));
  }

  /// Unsubscribes from every restock topic this device may hold:
  /// the legacy global topic and every favourite product's
  /// topic. Called when notifications are turned off, and on
  /// logout. Same signature as before, so existing callers
  /// (ProfileController, AuthController) need no change.
  static Future<void> unsubscribeRestock() async {
    await unsubscribeFromTopic(restockTopic);

    try {
      if (!Get.isRegistered<FavouritesController>()) return;

      final favourites = Get.find<FavouritesController>().favourites;

      for (final product in favourites) {
        await unsubscribeFromTopic(restockTopicFor(product.id));
      }
    } catch (e) {
      debugPrint(
        '❌ unsubscribeRestock: $e',
      );
    }
  }

  static Future<void> _subscribeToTopic(String topic) async {
    try {
      final allowed = await hasPermission();

      if (!allowed) {
        debugPrint(
          '🚫 Cannot subscribe: notification permission denied',
        );
        return;
      }

      await _fcm.subscribeToTopic(topic);

      debugPrint(
        '✅ Subscribed to $topic',
      );
    } catch (e) {
      debugPrint(
        '❌ subscribe to $topic: $e',
      );
    }
  }

  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _fcm.unsubscribeFromTopic(topic);

      debugPrint(
        '🔕 Unsubscribed from $topic',
      );
    } catch (e) {
      debugPrint(
        '❌ unsubscribe from $topic: $e',
      );
    }
  }

  // ─────────────────────────────────────────────
  // UNSUBSCRIBE
  // ─────────────────────────────────────────────

  // NOTE: unsubscribeRestock() lives above, next to
  // subscribeRestock(). It unsubscribes the legacy global topic
  // AND every favourite product's topic.

  // ─────────────────────────────────────────────
  // FOREGROUND MESSAGE
  // ─────────────────────────────────────────────

  static void _onForegroundMessage(
    RemoteMessage message,
  ) {
    final title =
        message.notification?.title ??
            'Notification';

    final body =
        message.notification?.body ??
            '';

    final data = message.data;

    debugPrint(
      '📬 Foreground: $title — $body',
    );

    WidgetHelpers.customSnackbar(
      title: title,
      message: body,
      backgroundColor:
          // const Color(0xFF4CAF50),
          AppColors.primary,
          
      icon:
          Icons.notifications_active_rounded,
      duration:
          const Duration(seconds: 5),
    );

    // Future navigation can be added here.
    if (data['type'] == 'restock') {
      debugPrint(
        '🛒 Restock notification received',
      );
    }
  }

  // ─────────────────────────────────────────────
  // NOTIFICATION TAP
  // ─────────────────────────────────────────────

  static void _onNotificationTap(
    RemoteMessage message,
  ) {
    debugPrint(
      '👆 Notification tapped: ${message.data}',
    );

    final type = message.data['type'];

    if (type == 'restock') {
      // Later you can navigate to:
      //
      // Get.toNamed(
      //   AppRoutes.productDetails,
      //   arguments: message.data['productId'],
      // );
    }
  }
}


// ─────────────────────────────────────────────
// PERMISSION RESULT
// ─────────────────────────────────────────────

class NotificationPermissionStatus {
  final AuthorizationStatus authorizationStatus;
  final bool isGranted;

  const NotificationPermissionStatus({
    required this.authorizationStatus,
    required this.isGranted,
  });

  bool get isDenied =>
      authorizationStatus ==
      AuthorizationStatus.denied;

  bool get isAuthorized =>
      authorizationStatus ==
          AuthorizationStatus.authorized ||
      authorizationStatus ==
          AuthorizationStatus.provisional;
}