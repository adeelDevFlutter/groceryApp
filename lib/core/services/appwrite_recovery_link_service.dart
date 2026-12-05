// lib/core/services/appwrite_recovery_link_service.dart
//
// PASSWORD RECOVERY DEEP LINK — Fix 21 (muse branch).
//
// Appwrite ki recovery email mein link hota hai:
//   appwrite-callback-<project-id>://reset-password
//     ?userId=...&secret=...&expire=...
// Email client mein link par click karne se OS app kholta hai
// (AndroidManifest mein intent-filter + Info.plist mein URL scheme),
// aur ye service link ko parh kar reset-password screen par le
// jati hai (userId + secret arguments mein).
//
// `app_links` package istemal hota hai (uni_links deprecated hai):
// - getInitialLink(): app band ho aur link se khuli ho (cold start)
// - uriLinkStream: app pehle se khuli ho aur link aaye
// Cold start par navigation thora ruk kar hoti hai (1 second) taaki
// GetMaterialApp pehle mount ho jaye — warna Get.toNamed kaam nahi
// karta.

import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/appwrite_auth_service.dart';

class AppwriteRecoveryLinkService {
  static final _appLinks = AppLinks();
  static StreamSubscription<Uri>? _subscription;
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      _subscription = _appLinks.uriLinkStream.listen(
        _handleUri,
        onError: (Object e) {
          debugPrint('⚠️ Recovery link error: $e');
        },
      );
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        // Cold start: pehle GetMaterialApp mount ho jaye, phir
        // navigate karo — foran navigate karne se route nahi banta.
        Future.delayed(
          const Duration(seconds: 1),
          () => _handleUri(initialLink),
        );
      }
    } catch (e) {
      debugPrint('⚠️ Recovery link init error: $e');
    }
  }

  static void _handleUri(Uri uri) {
    // Sirf recovery link: scheme appwrite-callback-<project-id>,
    // host reset-password, userId + secret query mein hon.
    // Koi aur link (ya khaali query) ho to kuch mat karo.
    if (uri.scheme != AppwriteAuthService.recoveryScheme) return;
    if (uri.host != 'reset-password') return;

    final userId = uri.queryParameters['userId'] ?? '';
    final secret = uri.queryParameters['secret'] ?? '';
    if (userId.isEmpty || secret.isEmpty) {
      debugPrint('⚠️ Recovery link mein userId/secret nahi mila');
      return;
    }

    // Pehle se usi screen par hon to dobara navigate mat karo.
    if (Get.currentRoute == AppRoutes.resetPassword) return;

    Get.toNamed(
      AppRoutes.resetPassword,
      arguments: {'userId': userId, 'secret': secret},
    );
  }
}
