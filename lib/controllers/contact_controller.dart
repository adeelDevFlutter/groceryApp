import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';

class ContactController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth      _auth      = FirebaseAuth.instance;

  User? get _user => _auth.currentUser;

  // ── STATE ────────────────────────────────────────────
  bool isSending = false;

  /// Client-side throttle: block sends within this window.
  DateTime? _lastSentAt;

  static const _collection = 'contact_messages';

  // ── SEND MESSAGE ─────────────────────────────────────
  Future<bool> sendMessage({
    required String subject,
    required String message,
  }) async {
    if (_user == null) {
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        'login_required_to_contact'.tr,
      );
      return false;
    }

    final trimmedSubject = subject.trim();
    final trimmedMessage = message.trim();

    if (trimmedSubject.isEmpty || trimmedMessage.isEmpty) {
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        'fill_all_fields'.tr,
      );
      return false;
    }

    if (trimmedMessage.length < 10) {
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        'message_too_short'.tr,
      );
      return false;
    }

    // ── Rate limit ─────────────────────────────────────
    if (_lastSentAt != null) {
      final diff = DateTime.now().difference(_lastSentAt!);
      if (diff.inSeconds < 60) {
        final wait = 60 - diff.inSeconds;
        WidgetHelpers.errorSnackbar(
          'error'.tr,
          'please_wait_before_sending'.trParams({'s': '$wait'}),
        );
        return false;
      }
    }

    // ── Online check ───────────────────────────────────
    final online =
        Get.find<ConnectivityService>().isOnline.value;
    if (!online) {
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        'connect_to_internet'.tr,
      );
      return false;
    }

    isSending = true;
    update();

    try {
      // Pull user snapshot from local ProfileController — no
      // extra Firestore read needed.
      final profile = Get.find<ProfileController>();

      final payload = <String, dynamic>{
        'userId':     _user!.uid,
        'name':       profile.name.trim(),
        'email':      profile.email.trim().isNotEmpty
            ? profile.email.trim()
            : (_user!.email ?? ''),
        'phone':      profile.phone.trim(),
        'subject':    trimmedSubject,
        'message':    trimmedMessage,
        'status':     'new',
        'platform':   _platformName(),
        'appVersion': '1.0.0',   // replace with package_info_plus if you want real version
        'createdAt':  FieldValue.serverTimestamp(),
      };

      await _firestore.collection(_collection).add(payload);

      _lastSentAt = DateTime.now();

      WidgetHelpers.successSnackbar(
        'success'.tr,
        'message_sent'.tr,
      );

      return true;
    } catch (e) {
      debugPrint('❌ sendMessage: $e');
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        'message_send_failed'.tr,
      );
      return false;
    } finally {
      isSending = false;
      update();
    }
  }

  String _platformName() {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    return 'unknown';
  }
}