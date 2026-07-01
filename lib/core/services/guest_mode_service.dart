// lib/core/services/guest_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/app_dialogues.dart';
import 'package:grocery_app/core/routes/app_routes.dart';

class GuestService extends GetxService {
  static GuestService get to => Get.find();

  final RxBool _isGuest = false.obs;

  bool get isGuest => _isGuest.value;
  bool get isLoggedIn =>
      FirebaseAuth.instance.currentUser != null && !_isGuest.value;

  // ── Enter guest mode ──────────────────────────────────
  void enterGuestMode() {
    _isGuest.value = true;
    Get.offAllNamed(AppRoutes.navigation);
  }

  // ── Exit guest mode (on login) ────────────────────────
  void exitGuestMode() {
    _isGuest.value = false;
  }

  // ── Show login prompt dialog ──────────────────────────
  // Call this whenever guest tries a restricted action
 static void showLoginPrompt({required String action}) {
  AppDialogs.showLoginRequired(action: action); // ✅
}
}