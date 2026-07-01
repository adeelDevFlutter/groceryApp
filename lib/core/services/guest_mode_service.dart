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
  required String action,
}) {
  if (Get.isDialogOpen == true) return;

  Get.dialog(
    Dialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Close button row
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: Colors.grey[500],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),

            // Icon
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.lock_outline_rounded,
                color: Color(0xFF4CAF50),
                size: 30,
              ),
            ),
            const SizedBox(height: 14),

            // Title
            const Text(
              'Login Required',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 6),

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
            const SizedBox(height: 20),

            // Login button
            SizedBox(
              width: double.infinity,
              height: 46,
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
              height: 46,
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
          ],
        ),
      ),
    ),
    barrierDismissible: true,
  );
}
}