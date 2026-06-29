// lib/core/services/guest_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
  static void showLoginPrompt({
    required String action, // e.g. 'add items to cart'
  }) {
    if (Get.isDialogOpen == true) return;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: Color(0xFF4CAF50),
                  size: 34,
                ),
              ),
              const SizedBox(height: 16),

              // Title
              const Text(
                'Login Required',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 8),

              // Message
              Text(
                'You need to login to $action.\nJoin us — it\'s quick and free!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              // Login button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Get.back();
                    Get.find<GuestService>().exitGuestMode();
                    Get.offAllNamed(AppRoutes.login);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Login',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Signup button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () {
                    Get.back();
                    Get.find<GuestService>().exitGuestMode();
                    Get.offAllNamed(AppRoutes.signup);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF4CAF50),
                    side: const BorderSide(
                        color: Color(0xFF4CAF50), width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text(
                    'Create Account',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Continue as guest
              TextButton(
                onPressed: () => Get.back(),
                child: Text(
                  'Continue as Guest',
                  style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 13,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}