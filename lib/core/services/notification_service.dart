

//       alert: true,
//       badge: true,
//       sound: true,

//     FirebaseMessaging.onBackgroundMessage(


import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/favourate_controller.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'dart:convert';
import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:appwrite/appwrite.dart';
import 'package:grocery_app/core/services/appwrite_auth_service.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';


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

  /// Is device ka FCM token.
  static Future<String?> currentToken() async {
    try {
      return await _fcm.getToken();
    } catch (_) {
      return null;
    }
  }

  /// FCM token user_tokens collection mein save karo —
  /// document ID = Appwrite user ID (aik user, aik document).
  /// Orders par token nahi rakha ja sakta (row size limit
  /// poori hai), Function yahin se token parhti hai.
  /// Collection console mein na bani ho ya user login na ho
  /// to khamoshi — app kabhi crash nahi hogi.
  static Future<void> saveTokenForCurrentUser() async {
    try {
      final userId = AppwriteAuthService.currentUserId;
      if (userId == null || userId.isEmpty) return;
      final token = await currentToken();
      if (token == null || token.isEmpty) return;
      await AppwriteService.ensureReady();
      final data = {'userId': userId, 'fcmToken': token};
      // Pehle CREATE, phir zaroorat par UPDATE. Pehle update
      // karne par document na honay par 404 ke bajaye
      // permission error (401/403) aa sakta hai — purana
      // code wahin ruk jata tha aur token kabhi save nahi
      // hota tha (2026-12-27 test mein pakra gaya).
      try {
        await AppwriteService.databases.createDocument(
          databaseId: AppwriteConstants.databaseId,
          collectionId: AppwriteConstants.userTokensCollectionId,
          documentId: userId,
          data: data,
          permissions: [
            Permission.read(Role.user(userId)),
            Permission.write(Role.user(userId)),
          ],
        );
      } on AppwriteException catch (e) {
        if (e.code != 409) rethrow;
        await AppwriteService.databases.updateDocument(
          databaseId: AppwriteConstants.databaseId,
          collectionId: AppwriteConstants.userTokensCollectionId,
          documentId: userId,
          data: data,
        );
      }
    } catch (e) {
      debugPrint('FCM token save failed (skip): $e');
    }
  }

  /// Order place honay ke baad Function ko kaho ke customer
  /// ko "order mil gaya" notification bheje. Function ID set
  /// na ho ya call fail ho to khamoshi — order par asar nahi.
  static Future<void> notifyOrderPlaced(String orderId) async {
    const functionId = AppwriteConstants.orderNotificationFunctionId;
    if (functionId.isEmpty) return;
    try {
      await AppwriteService.ensureReady();
      await AppwriteService.functions.createExecution(
        functionId: functionId,
        body: jsonEncode({'type': 'placed', 'orderId': orderId}),
      );
    } catch (e) {
      debugPrint('Order notification call failed: $e');
    }
  }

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

      // Login user ka token user_tokens mein — peeche,
      // app start nahi rukta. Token badle to dobara save.
      saveTokenForCurrentUser();
      _fcm.onTokenRefresh.listen((_) {
        saveTokenForCurrentUser();
      });

      // IMPORTANT:
      // We DO NOT subscribe here.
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
          AppColors.primary,
          
      icon:
          Icons.notifications_active_rounded,
      duration:
          const Duration(seconds: 5),
    );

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