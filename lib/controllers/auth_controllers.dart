import 'package:appwrite/appwrite.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/appwrite_auth_service.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/core/services/credentials_storage.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/services/notification_service.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;
  bool isDeleting = false;

  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // ─────────────────────────────────────────────────────────────
  // STATE
  // ─────────────────────────────────────────────────────────────
  bool isGoogleLoading = false;

  User? get _user => _auth.currentUser;

  // ─────────────────────────────────────────────────────────────
  // RELOAD PROFILE
  // ─────────────────────────────────────────────────────────────
  void _reloadProfile() {
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().loadUserData();
    }
  }

  // ─────────────────────────────────────────────────────────────
  // LOGIN
  // ─────────────────────────────────────────────────────────────
  Future<void> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      isLoading = true;
      update();

      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (rememberMe) {
        await CredentialsStorage.save(
          email: email,
          password: password,
        );
      } else {
        await CredentialsStorage.clear();
      }

      // FIX 15 (muse branch): Firebase login ke saath Appwrite
      // session bhi banao, taaki order user: permission ke saath
      // ban sake. Best-effort hai — Appwrite session na ban sake
      // to Firebase login phir bhi chalta hai (order us waqt
      // saaf message ke saath rok diya jata hai).
      await AppwriteAuthService.signInWithEmail(
        email: email,
        password: password,
      );

      _reloadProfile();

      Get.find<GuestService>().exitGuestMode();

      Get.offAllNamed(AppRoutes.navigation);
    } on FirebaseAuthException catch (e) {
      WidgetHelpers.errorSnackbar(
        'auth_login_failed'.tr,
        _authErrorMessage(e.code),
      );
    } catch (e) {
      WidgetHelpers.errorSnackbar(
        'auth_error'.tr,
        e.toString(),
      );
    } finally {
      isLoading = false;
      update();
    }
  }

  // ─────────────────────────────────────────────────────────────
  // SIGNUP
  // ─────────────────────────────────────────────────────────────
  Future<void> signup({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    try {
      isLoading = true;
      update();

      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = cred.user!.uid;

      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'name': name,
        'phone': phone,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // FIX 15 (muse branch): usi email/password se Appwrite
      // account bhi banao, taaki login par session ban sake.
      // Best-effort hai — na ban sake to Firebase signup phir
      // bhi kamyab rehta hai.
      await AppwriteAuthService.createAccount(
        email: email,
        password: password,
        name: name,
      );

      WidgetHelpers.successSnackbar(
        'auth_success'.tr,
        'auth_account_created'.tr,
      );

      Get.offAllNamed(AppRoutes.login);
    } on FirebaseAuthException catch (e) {
      WidgetHelpers.errorSnackbar(
        'auth_error'.tr,
        _authErrorMessage(e.code),
      );
    } catch (e) {
      WidgetHelpers.errorSnackbar(
        'auth_error'.tr,
        e.toString(),
      );
    } finally {
      isLoading = false;
      update();
    }
  }

  // ─────────────────────────────────────────────────────────────
  // LOGOUT
  // ─────────────────────────────────────────────────────────────
  Future<void> logout() async {
     await NotificationService.unsubscribeRestock();
    // FIX 15 (muse branch): Appwrite session bhi khatm karo, taaki
    // isi phone par agla user pehle user ke session se uske orders
    // na dekh sake. Guest browsing ke liye anonymous session wapas
    // ban jata hai.
    await AppwriteAuthService.signOut();
    await _auth.signOut();

    if (Get.isRegistered<ProfileController>()) {
      Get.delete<ProfileController>(force: true);
    }

    Get.find<GuestService>().enterGuestMode();
  }

  // ─────────────────────────────────────────────────────────────
  // DELETE ACCOUNT
  // ─────────────────────────────────────────────────────────────
  Future<void> deleteAccount() async {
    if (_user == null || isDeleting) return;

    isDeleting = true;
    update();

    try {
      final uid = _user!.uid;

      // Delete Appwrite orders — Appwrite user ID se (orders ab
      // usi ID par hain, Firebase UID par nahi). Session na ho to
      // kuch delete nahi hota, lekin account delete phir bhi
      // chalta hai.
      final appwriteUserId = AppwriteAuthService.currentUserId;
      if (appwriteUserId != null) {
        await _deleteAppwriteOrders(appwriteUserId);
      }

      // Delete Firestore user
      await _firestore.collection('users').doc(uid).delete();

      debugPrint('✅ Firestore user document deleted');

      // FIX 15 (muse branch): Appwrite account bhi delete karo
      // (orders delete karne KE BAAD — delete ke liye session
      // chahiye hota hai). Best-effort hai.
      await AppwriteAuthService.deleteAccount();

      // Delete Firebase Auth account
      await _user!.delete();

      debugPrint('✅ Firebase Auth account deleted');

      // Remove profile controller if registered
      if (Get.isRegistered<ProfileController>()) {
        Get.delete<ProfileController>(force: true);
      }

      // Close delete dialog if still open
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }

      // Success notification
      WidgetHelpers.successSnackbar(
        'auth_account_deleted'.tr,
        'auth_account_deleted_message'.tr,
      );

      // Small delay so the user sees the snackbar
      await Future.delayed(
        const Duration(milliseconds: 700),
      );

      // Enter guest mode
      Get.find<GuestService>().enterGuestMode();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        _showReAuthDialog();
        return;
      }

      WidgetHelpers.errorSnackbar(
        'auth_delete_failed'.tr,
        e.message ?? 'auth_unable_to_delete'.tr,
      );
    } catch (e) {
      debugPrint('❌ deleteAccount: $e');

      WidgetHelpers.errorSnackbar(
        'auth_delete_failed'.tr,
        'auth_something_wrong'.tr,
      );
    } finally {
      isDeleting = false;
      update();
    }
  }

  // ─────────────────────────────────────────────────────────────
  // DELETE ALL APPWRITE ORDERS (SDK session ke saath)
  // ─────────────────────────────────────────────────────────────
  // Pehle ye method raw HTTP se SAARE orders download karke phone
  // par filter karta tha (security risk). Ab SDK se sirf is user
  // ke orders mangwaye jate hain (userId filter Appwrite par hi
  // lagta hai) aur aik-aik karke delete kiye jate hain.
  // `appwriteUserId` Appwrite user ID hai — Firebase UID nahi.
  Future<void> _deleteAppwriteOrders(String appwriteUserId) async {
    try {
      var offset = 0;

      while (true) {
        final response =
            await AppwriteService.databases.listDocuments(
          databaseId: AppwriteConstants.databaseId,
          collectionId: AppwriteConstants.ordersCollectionId,
          queries: [
            Query.equal('userId', [appwriteUserId]),
            Query.limit(100),
            Query.offset(offset),
          ],
        );

        if (response.documents.isEmpty) break;

        debugPrint(
          '🗑️ Deleting ${response.documents.length} orders '
          'for user $appwriteUserId',
        );

        for (final doc in response.documents) {
          try {
            await AppwriteService.databases.deleteDocument(
              databaseId: AppwriteConstants.databaseId,
              collectionId: AppwriteConstants.ordersCollectionId,
              documentId: doc.$id,
            );
            debugPrint('✅ Deleted order ${doc.$id}');
          } catch (e) {
            debugPrint(
              '❌ Failed to delete order ${doc.$id}: $e',
            );
          }
        }

        if (response.documents.length < 100) break;
        offset += response.documents.length;
      }

      debugPrint(
        '✅ All Appwrite orders deleted for $appwriteUserId',
      );
    } catch (e) {
      debugPrint(
        '❌ _deleteAppwriteOrders error: $e',
      );
    }
  }

  // ─────────────────────────────────────────────────────────────
  // RE-AUTH DIALOG
  // ─────────────────────────────────────────────────────────────
  void _showReAuthDialog() {
    final passwordCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: AppText(
          'auth_confirm_identity'.tr,
          isTitle: true,
          fontWeight: FontWeight.w800,
          fontSize: 16,
          color: Get.context != null
              ? Theme.of(Get.context!)
                  .colorScheme
                  .onSurface
              : Colors.black,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              'auth_confirm_identity_message'.tr,
              isBody: true,
              color: Colors.grey,
              fontSize: 13,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordCtrl,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'auth_enter_password'.tr,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: AppText(
              'auth_cancel'.tr,
              isButton: true,
              color: Colors.grey,
            ),
          ),
          TextButton(
            onPressed: () async {
              Get.back();

              await _reAuthAndDelete(
                passwordCtrl.text.trim(),
              );
            },
            child: AppText(
              'auth_confirm_delete'.tr,
              isButton: true,
              color: const Color(0xFFE53935),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  // ─────────────────────────────────────────────────────────────
  // RE-AUTHENTICATE AND DELETE
  // ─────────────────────────────────────────────────────────────
  Future<void> _reAuthAndDelete(String password) async {
    if (_user?.email == null) return;

    try {
      // Re-authenticate with current credentials
      final cred = EmailAuthProvider.credential(
        email: _user!.email!,
        password: password,
      );

      await _user!.reauthenticateWithCredential(
        cred,
      );

      debugPrint(
        '✅ Re-authenticated successfully',
      );

      // Now retry deletion
      await deleteAccount();
    } on FirebaseAuthException catch (e) {
      WidgetHelpers.errorSnackbar(
        'auth_error'.tr,
        e.message ??
            'auth_reauthentication_failed'.tr,
      );
    } catch (e) {
      WidgetHelpers.errorSnackbar(
        'auth_error'.tr,
        e.toString(),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────
  // GOOGLE SIGN IN
  // ─────────────────────────────────────────────────────────────
  Future<void> signInWithGoogle() async {
    isGoogleLoading = true;
    update();

    try {
      // Full cleanup before showing picker
      try {
        await _googleSignIn.disconnect();
      } catch (_) {}

      try {
        await _googleSignIn.signOut();
      } catch (_) {}

      try {
        await _auth.signOut();
      } catch (_) {}

      // Small delay to let Firebase clear session fully
      await Future.delayed(
        const Duration(milliseconds: 300),
      );

      final GoogleSignInAccount? googleUser =
          await _googleSignIn.signIn();

      if (googleUser == null) {
        isGoogleLoading = false;
        update();
        return;
      }

      // Force fresh auth tokens
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      if (googleAuth.idToken == null) {
        throw Exception(
          'Failed to get Google ID token',
        );
      }

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );

      // Sign in to Firebase with selected account
      final userCredential =
          await _auth.signInWithCredential(
        credential,
      );

      final user = userCredential.user;

      if (user == null) {
        throw Exception(
          'Firebase returned null user',
        );
      }

      debugPrint(
        '✅ Signed in as: ${user.email}',
      );

      // Save to Firestore if new user
      final doc = _firestore
          .collection('users')
          .doc(user.uid);

      final snap = await doc.get();

      if (!snap.exists) {
        await doc.set({
          'uid': user.uid,
          'name': user.displayName ?? '',
          'email': user.email ?? '',
          'phone': user.phoneNumber ?? '',
          'photoUrl': user.photoURL ?? '',
          'createdAt':
              FieldValue.serverTimestamp(),
        });
      }

      // FIX 15 (muse branch): Google user ke liye bhi Appwrite
      // session banao (device par random password se account
      // banta hai — AppwriteAuthService dekhein). Best-effort hai.
      if (user.email != null && user.email!.isNotEmpty) {
        await AppwriteAuthService.signInWithGoogle(
          email: user.email!,
          name: user.displayName,
        );
      }

      _reloadProfile();

      Get.offAllNamed(
        AppRoutes.navigation,
      );
    } on FirebaseAuthException catch (e) {
      WidgetHelpers.errorSnackbar(
        'auth_google_failed'.tr,
        _authErrorMessage(e.code),
      );
    } catch (e) {
      WidgetHelpers.errorSnackbar(
        'auth_google_failed'.tr,
        'auth_something_wrong'.tr,
      );

      debugPrint(
        '❌ Google Sign In: $e',
      );
    } finally {
      isGoogleLoading = false;
      update();
    }
  }

  // ─────────────────────────────────────────────────────────────
  // FORGOT PASSWORD
  // ─────────────────────────────────────────────────────────────
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(
        email: email,
      );

      WidgetHelpers.successSnackbar(
        'auth_success'.tr,
        'auth_password_reset_sent'.tr,
      );

      debugPrint(
        '✅ Password reset email sent to $email',
      );
    } on FirebaseAuthException catch (e) {
      WidgetHelpers.errorSnackbar(
        'auth_error'.tr,
        _authErrorMessage(e.code),
      );
    } catch (e) {
      WidgetHelpers.errorSnackbar(
        'auth_error'.tr,
        e.toString(),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────
  // FIREBASE AUTH ERROR MESSAGES
  // ─────────────────────────────────────────────────────────────
  String _authErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'auth_user_not_found'.tr;

      case 'wrong-password':
        return 'auth_wrong_password'.tr;

      case 'invalid-email':
        return 'auth_invalid_email'.tr;

      case 'email-already-in-use':
        return 'auth_email_in_use'.tr;

      case 'weak-password':
        return 'auth_weak_password'.tr;

      case 'user-disabled':
        return 'auth_user_disabled'.tr;

      case 'too-many-requests':
        return 'auth_too_many_requests'.tr;

      case 'network-request-failed':
        return 'auth_network_failed'.tr;

      case 'invalid-credential':
        return 'auth_invalid_credential'.tr;

      case 'account-exists-with-different-credential':
        return 'auth_account_exists_different'.tr;

      default:
        return 'auth_failed'.tr;
    }
  }

  // ─────────────────────────────────────────────────────────────
  // FACEBOOK
  // ─────────────────────────────────────────────────────────────
  Future<void> signInWithFacebook() async {
    WidgetHelpers.infoSnackbar(
      'auth_coming_soon'.tr,
      'auth_facebook_not_implemented'.tr,
    );
  }
}