
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:grocery_app/controllers/profile_controllers.dart';
// import 'package:grocery_app/core/constants/appwrite_constants.dart';
// import 'package:grocery_app/core/routes/app_routes.dart';
// import 'package:grocery_app/core/services/appwrite_service.dart';
// import 'package:grocery_app/core/services/credentials_storage.dart';
// import 'package:grocery_app/core/services/guest_mode_service.dart';
// import 'package:grocery_app/shared/widgets/app_text.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class AuthController extends GetxController {
//   final FirebaseAuth      _auth      = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   bool isLoading       = false;
//   bool isDeleting      = false;

//   final GoogleSignIn      _googleSignIn = GoogleSignIn();
 
//   // ── STATE ─────────────────────────────────────────────

//   bool isGoogleLoading = false; // google button loading

//   User? get _user => _auth.currentUser;

//   Map<String, String> get _appwriteHeaders => {
//     'X-Appwrite-Project': AppwriteService.projectId,
//     'Content-Type': 'application/json',
//   };

//   void _reloadProfile() {
//     if (Get.isRegistered<ProfileController>()) {
//       Get.find<ProfileController>().loadUserData();
//     }
//   }

//   // ── LOGIN ─────────────────────────────────────────────
//   Future<void> login({
//     required String email,
//     required String password,
//     bool rememberMe = false,
//   }) async {
//     try {
//       isLoading = true;
//       update();

//       await _auth.signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );

//       if (rememberMe) {
//         await CredentialsStorage.save(email: email, password: password);
//       } else {
//         await CredentialsStorage.clear();
//       }

//       _reloadProfile();
//       Get.find<GuestService>().exitGuestMode();
//       Get.offAllNamed(AppRoutes.navigation);

//     } on FirebaseAuthException catch (e) {
//       Get.snackbar(
//         'auth_login_failed'.tr,
//         _authErrorMessage(e.code),
//         backgroundColor: const Color(0xFFE53935),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.TOP,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//       );
//     } catch (e) {
//       Get.snackbar('auth_error'.tr, e.toString(),
//           snackPosition: SnackPosition.TOP,);
//     } finally {
//       isLoading = false;
//       update();
//     }
//   }

//   // ── SIGNUP ────────────────────────────────────────────
//   Future<void> signup({
//     required String name,
//     required String phone,
//     required String email,
//     required String password,
//   }) async {
//     try {
//       isLoading = true;
//       update();

//       final cred = await _auth.createUserWithEmailAndPassword(
//           email: email, password: password);
//       final uid = cred.user!.uid;

//       await _firestore.collection('users').doc(uid).set({
//         'uid':       uid,
//         'name':      name,
//         'phone':     phone,
//         'email':     email,
//         'createdAt': FieldValue.serverTimestamp(),
//       });

//       Get.snackbar(
//         'auth_success'.tr, 
//         'auth_account_created'.tr,
//         backgroundColor: const Color(0xFF2E7D32),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.TOP,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//       );
//       Get.offAllNamed(AppRoutes.login);
//     } on FirebaseAuthException catch (e) {
//       Get.snackbar(
//         'auth_error'.tr, 
//         _authErrorMessage(e.code),
//         backgroundColor: const Color(0xFFE53935),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.TOP,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//       );
//     } catch (e) {
//       Get.snackbar('auth_error'.tr, e.toString(),
//         backgroundColor: const Color(0xFFE53935),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.TOP,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//       );
//     } finally {
//       isLoading = false;
//       update();
//     }
//   }

//   // ── LOGOUT ────────────────────────────────────────────
//   Future<void> logout() async {
//     await _auth.signOut();
//     if (Get.isRegistered<ProfileController>()) {
//       Get.delete<ProfileController>(force: true);
//     }
//     Get.find<GuestService>().enterGuestMode();
//   }

//   // ── DELETE ACCOUNT ────────────────────────────────────
//   Future<void> deleteAccount() async {
//     if (_user == null || isDeleting) return;

//     isDeleting = true;
//     update();

//     try {
//       final uid = _user!.uid;

//       // Delete Appwrite orders
//       await _deleteAppwriteOrders(uid);

//       // Delete Firestore user
//       await _firestore.collection('users').doc(uid).delete();
//       debugPrint('✅ Firestore user document deleted');

//       // Delete Firebase Auth account
//       await _user!.delete();
//       debugPrint('✅ Firebase Auth account deleted');

//       // Remove profile controller if registered
//       if (Get.isRegistered<ProfileController>()) {
//         Get.delete<ProfileController>(force: true);
//       }

//       // Close delete dialog if still open
//       if (Get.isDialogOpen ?? false) {
//         Get.back();
//       }

//       // Success notification
//       Get.snackbar(
//         'auth_account_deleted'.tr,
//         'auth_account_deleted_message'.tr,
//         snackPosition: SnackPosition.TOP,
//         backgroundColor: const Color(0xFF2E7D32),
//         colorText: Colors.white,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 14,
//         duration: const Duration(seconds: 3),
//         icon: const Icon(
//           Icons.check_circle_rounded,
//           color: Colors.white,
//         ),
//         shouldIconPulse: false,
//       );

//       // Small delay so the user sees the snackbar
//       await Future.delayed(const Duration(milliseconds: 700));

//       // Enter guest mode
//       Get.find<GuestService>().enterGuestMode();
//     } on FirebaseAuthException catch (e) {
//       if (e.code == 'requires-recent-login') {
//         _showReAuthDialog();
//         return;
//       }

//       Get.snackbar(
//         'auth_delete_failed'.tr,
//         e.message ?? 'auth_unable_to_delete'.tr,
//         snackPosition: SnackPosition.TOP,
//         backgroundColor: const Color(0xFFE53935),
//         colorText: Colors.white,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 14,
//         icon: const Icon(
//           Icons.error_outline_rounded,
//           color: Colors.white,
//         ),
//       );
//     } catch (e) {
//       debugPrint('❌ deleteAccount: $e');

//       Get.snackbar(
//         'auth_delete_failed'.tr,
//         'auth_something_wrong'.tr,
//         snackPosition: SnackPosition.TOP,
//         backgroundColor: const Color(0xFFE53935),
//         colorText: Colors.white,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 14,
//         icon: const Icon(
//           Icons.error_outline_rounded,
//           color: Colors.white,
//         ),
//       );
//     } finally {
//       isDeleting = false;
//       update();
//     }
//   }

//   // ── DELETE ALL APPWRITE ORDERS ────────────────────────
//   Future<void> _deleteAppwriteOrders(String userId) async {
//     try {
//       // Step 1 — Fetch all orders for this user
//       final rawUrl =
//           '${AppwriteService.endpoint}'
//           '/databases/${AppwriteConstants.databaseId}'
//           '/collections/${AppwriteConstants.ordersCollectionId}'
//           '/documents';

//       final request = http.Request('GET', Uri.parse(rawUrl));
//       request.headers.addAll(_appwriteHeaders);

//       final streamed  = await request.send();
//       final response  = await http.Response.fromStream(streamed);

//       if (response.statusCode != 200) {
//         print('❌ Failed to fetch orders: ${response.statusCode}');
//         return;
//       }

//       final json = jsonDecode(response.body) as Map<String, dynamic>;
//       final docs = (json['documents'] as List)
//           .where((d) => (d as Map<String, dynamic>)['userId'] == userId)
//           .toList();

//       print('🗑️ Deleting ${docs.length} orders for user $userId');

//       // Step 2 — Delete each order
//       for (final doc in docs) {
//         final docId = doc['\$id'] as String;
//         final deleteUrl =
//             '${AppwriteService.endpoint}'
//             '/databases/${AppwriteConstants.databaseId}'
//             '/collections/${AppwriteConstants.ordersCollectionId}'
//             '/documents/$docId';

//         final deleteResponse = await http.delete(
//           Uri.parse(deleteUrl),
//           headers: _appwriteHeaders,
//         );

//         if (deleteResponse.statusCode == 204) {
//           print('✅ Deleted order $docId');
//         } else {
//           print('❌ Failed to delete order $docId: ${deleteResponse.statusCode}');
//         }
//       }

//       print('✅ All Appwrite orders deleted for $userId');
//     } catch (e) {
//       print('❌ _deleteAppwriteOrders error: $e');
//     }
//   }

//   // ── RE-AUTH DIALOG (required by Firebase for deletion) ──
//   void _showReAuthDialog() {
//     final passwordCtrl = TextEditingController();

//     Get.dialog(
//       AlertDialog(
//         shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20)),
//         title: AppText(
//           'auth_confirm_identity'.tr,
//           isTitle: true,
//           fontWeight: FontWeight.w800,
//           fontSize: 16,
//           color: Get.context != null 
//               ? Theme.of(Get.context!).colorScheme.onSurface 
//               : Colors.black,
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             AppText(
//               'auth_confirm_identity_message'.tr,
//               isBody: true,
//               color: Colors.grey,
//               fontSize: 13,
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               controller: passwordCtrl,
//               obscureText: true,
//               decoration: InputDecoration(
//                 hintText: 'auth_enter_password'.tr,
//                 border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12)),
//                 contentPadding: const EdgeInsets.symmetric(
//                     horizontal: 14, vertical: 12),
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(),
//             child: AppText(
//               'auth_cancel'.tr,
//               isButton: true,
//               color: Colors.grey,
//             ),
//           ),
//           TextButton(
//             onPressed: () async {
//               Get.back();
//               await _reAuthAndDelete(passwordCtrl.text.trim());
//             },
//             child: AppText(
//               'auth_confirm_delete'.tr,
//               isButton: true,
//               color: const Color(0xFFE53935),
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//         ],
//       ),
//       barrierDismissible: false,
//     );
//   }

//   Future<void> _reAuthAndDelete(String password) async {
//     if (_user?.email == null) return;
//     try {
//       // Re-authenticate with current credentials
//       final cred = EmailAuthProvider.credential(
//         email: _user!.email!,
//         password: password,
//       );
//       await _user!.reauthenticateWithCredential(cred);
//       print('✅ Re-authenticated successfully');

//       // Now retry deletion
//       await deleteAccount();
//     } on FirebaseAuthException catch (e) {
//       Get.snackbar(
//         'auth_error'.tr, 
//         e.message ?? 'auth_reauthentication_failed'.tr,
//         backgroundColor: const Color(0xFFE53935),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.TOP,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//       );
//     } catch (e) {
//       Get.snackbar(
//         'auth_error'.tr, 
//         e.toString(),
//         backgroundColor: const Color(0xFFE53935),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.TOP,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//       );
//     }
//   }

//   Future<void> signInWithGoogle() async {
//     isGoogleLoading = true;
//     update();

//     try {
//       // ✅ Full cleanup before showing picker
//       try {
//         await _googleSignIn.disconnect();
//       } catch (_) {}
//       try {
//         await _googleSignIn.signOut();
//       } catch (_) {}
//       try {
//         await _auth.signOut();
//       } catch (_) {}

//       // ✅ Small delay to let Firebase clear session fully
//       await Future.delayed(const Duration(milliseconds: 300));

//       final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

//       if (googleUser == null) {
//         isGoogleLoading = false;
//         update();
//         return;
//       }

//       // ✅ Force fresh auth tokens — don't use cached ones
//       final GoogleSignInAuthentication googleAuth =
//           await googleUser.authentication;

//       if (googleAuth.idToken == null) {
//         throw Exception('Failed to get Google ID token');
//       }

//       final credential = GoogleAuthProvider.credential(
//         idToken:     googleAuth.idToken,
//         accessToken: googleAuth.accessToken,
//       );

//       // ✅ Sign in to Firebase with the SELECTED account's credential
//       final userCredential = await _auth.signInWithCredential(credential);
//       final user = userCredential.user;

//       if (user == null) throw Exception('Firebase returned null user');

//       print('✅ Signed in as: ${user.email}');

//       // Save to Firestore if new user
//       final doc  = _firestore.collection('users').doc(user.uid);
//       final snap = await doc.get();

//       if (!snap.exists) {
//         await doc.set({
//           'uid':       user.uid,
//           'name':      user.displayName ?? '',
//           'email':     user.email ?? '',
//           'phone':     user.phoneNumber ?? '',
//           'photoUrl':  user.photoURL ?? '',
//           'createdAt': FieldValue.serverTimestamp(),
//         });
//       }
//       _reloadProfile();

//       Get.offAllNamed(AppRoutes.navigation);

//     } on FirebaseAuthException catch (e) {
//       Get.snackbar(
//         'auth_google_failed'.tr,
//         _authErrorMessage(e.code),
//         backgroundColor: const Color(0xFFE53935),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.TOP,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//       );
//     } catch (e) {
//       Get.snackbar(
//         'auth_google_failed'.tr,
//         'auth_something_wrong'.tr,
//         backgroundColor: const Color(0xFFE53935),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.TOP,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//       );
//       print('❌ Google Sign In: $e');
//     } finally {
//       isGoogleLoading = false;
//       update();
//     }
//   }

//   // ── FORGOT PASSWORD ───────────────────────────────────
//   Future<void> resetPassword(String email) async {
//     try {
//       await _auth.sendPasswordResetEmail(email: email);
//       Get.snackbar(
//         'auth_success'.tr,
//         'auth_password_reset_sent'.tr,
//         backgroundColor: const Color(0xFF2E7D32),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.TOP,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//       );
//       print('✅ Password reset email sent to $email');
//     } on FirebaseAuthException catch (e) {
//       Get.snackbar(
//         'auth_error'.tr,
//         _authErrorMessage(e.code),
//         backgroundColor: const Color(0xFFE53935),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.TOP,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//       );
//     } catch (e) {
//       Get.snackbar(
//         'auth_error'.tr, 
//         e.toString(),
//         backgroundColor: const Color(0xFFE53935),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.TOP,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//       );
//     }
//   }

//   String _authErrorMessage(String code) {
//     switch (code) {
//       case 'user-not-found':
//         return 'auth_user_not_found'.tr;
//       case 'wrong-password':
//         return 'auth_wrong_password'.tr;
//       case 'invalid-email':
//         return 'auth_invalid_email'.tr;
//       case 'email-already-in-use':
//         return 'auth_email_in_use'.tr;
//       case 'weak-password':
//         return 'auth_weak_password'.tr;
//       case 'user-disabled':
//         return 'auth_user_disabled'.tr;
//       case 'too-many-requests':
//         return 'auth_too_many_requests'.tr;
//       case 'network-request-failed':
//         return 'auth_network_failed'.tr;
//       case 'invalid-credential':
//         return 'auth_invalid_credential'.tr;
//       case 'account-exists-with-different-credential':
//         return 'auth_account_exists_different'.tr;
//       default:
//         return 'auth_failed'.tr;
//     }
//   }

//   Future<void> signInWithFacebook() async =>
//       Get.snackbar(
//         'auth_coming_soon'.tr, 
//         'auth_facebook_not_implemented'.tr,
//         backgroundColor: const Color(0xFFF57C00),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.TOP,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//       );
// }



import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/core/services/credentials_storage.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/services/notification_service.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

import 'package:http/http.dart' as http;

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

  Map<String, String> get _appwriteHeaders => {
        'X-Appwrite-Project': AppwriteService.projectId,
        'Content-Type': 'application/json',
      };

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

      // Delete Appwrite orders
      await _deleteAppwriteOrders(uid);

      // Delete Firestore user
      await _firestore.collection('users').doc(uid).delete();

      debugPrint('✅ Firestore user document deleted');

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
  // DELETE ALL APPWRITE ORDERS
  // ─────────────────────────────────────────────────────────────

  Future<void> _deleteAppwriteOrders(String userId) async {
    try {
      // Step 1 — Fetch all orders for this user
      final rawUrl =
          '${AppwriteService.endpoint}'
          '/databases/${AppwriteConstants.databaseId}'
          '/collections/${AppwriteConstants.ordersCollectionId}'
          '/documents';

      final request = http.Request(
        'GET',
        Uri.parse(rawUrl),
      );

      request.headers.addAll(_appwriteHeaders);

      final streamed = await request.send();

      final response = await http.Response.fromStream(
        streamed,
      );

      if (response.statusCode != 200) {
        debugPrint(
          '❌ Failed to fetch orders: ${response.statusCode}',
        );
        return;
      }

      final json =
          jsonDecode(response.body) as Map<String, dynamic>;

      final docs = (json['documents'] as List)
          .where(
            (d) =>
                (d as Map<String, dynamic>)['userId'] ==
                userId,
          )
          .toList();

      debugPrint(
        '🗑️ Deleting ${docs.length} orders for user $userId',
      );

      // Step 2 — Delete each order
      for (final doc in docs) {
        final docId = doc['\$id'] as String;

        final deleteUrl =
            '${AppwriteService.endpoint}'
            '/databases/${AppwriteConstants.databaseId}'
            '/collections/${AppwriteConstants.ordersCollectionId}'
            '/documents/$docId';

        final deleteResponse = await http.delete(
          Uri.parse(deleteUrl),
          headers: _appwriteHeaders,
        );

        if (deleteResponse.statusCode == 204) {
          debugPrint(
            '✅ Deleted order $docId',
          );
        } else {
          debugPrint(
            '❌ Failed to delete order $docId: '
            '${deleteResponse.statusCode}',
          );
        }
      }

      debugPrint(
        '✅ All Appwrite orders deleted for $userId',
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