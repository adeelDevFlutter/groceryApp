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
import 'package:flutter/services.dart';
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

    // FIX 24 (muse branch): app_links MissingPluginException
    // dobara na aaye.
    //
    // WAJAH: phone par purana debug install rehta hai (hot
    // restart / purani APK) jis mein naya plugin register hi
    // nahi hota — `uriLinkStream.listen` EventChannel activate
    // karte waqt MissingPluginException phenkta hai, jo sirf
    // onError se nahi pakra jata (framework "Exception caught
    // by services library" ke tor par dikhata hai).
    //
    // HAL: pehle getInitialLink() aazmao — ye MethodChannel
    // call hai; plugin register na ho to ye foran
    // MissingPluginException de deta hai aur try/catch use
    // pakar leta hai. Us soorat mein stream subscribe hi mat
    // karo (recovery link band, baaki app bilkul theek chalegi).
    // Plugin maujood ho to hi listen karo — aur listen ko bhi
    // apni try/catch mein rakho. Startup/ordering kabhi is
    // wajah se nahi rukenge.
    try {
      final initialLink = await _appLinks.getInitialLink();
      try {
        _subscription = _appLinks.uriLinkStream.listen(
          _handleUri,
          onError: (Object e) {
            debugPrint('⚠️ Recovery link error: $e');
          },
        );
      } catch (e) {
        debugPrint('⚠️ Recovery link stream error: $e');
        return;
      }
      if (initialLink != null) {
        // Cold start: pehle GetMaterialApp mount ho jaye, phir
        // navigate karo — foran navigate karne se route nahi banta.
        Future.delayed(
          const Duration(seconds: 1),
          () => _handleUri(initialLink),
        );
      }
    } on MissingPluginException {
      // Plugin is install mein register nahi — app ko phone se
      // UNINSTALL karke dobara `flutter run` karein (sirf hot
      // restart kaafi nahi). Baaki app par koi asar nahi.
      debugPrint(
        '⚠️ app_links plugin not registered in this install — '
        'recovery links disabled. Reinstall the app.',
      );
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
