// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/core/routes/app_routes.dart';

// class AuthController extends GetxController {

//   final FirebaseAuth auth = FirebaseAuth.instance;

//   final FirebaseFirestore firestore =
//       FirebaseFirestore.instance;

//   bool isLoading = false;

//   /// LOGIN
//   Future<void> login({
//     required String email,
//     required String password,
//   }) async {

//     try {

//       isLoading = true;
//       update();

//       await auth.signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );

//       Get.offAllNamed(AppRoutes.navigation);

//     } on FirebaseAuthException catch (e) {

//       Get.snackbar(
//         "Error",
//         e.message ?? "Login failed",
//       );

//     } catch (e) {

//       Get.snackbar(
//         "Error",
//         e.toString(),
//       );

//     } finally {

//       isLoading = false;
//       update();
//     }
//   }

//   /// SIGNUP
//   Future<void> signup({
//     required String name,
//     required String phone,
//     required String email,
//     required String password,
//   }) async {

//     try {

//       isLoading = true;
//       update();

//       /// CREATE USER IN FIREBASE AUTH
//       UserCredential userCredential =
//           await auth.createUserWithEmailAndPassword(
//         email: email,
//         password: password,
//       );

//       /// USER UID
//       String uid = userCredential.user!.uid;

//       /// SAVE USER DATA IN FIRESTORE
//       await firestore
//           .collection('users')
//           .doc(uid)
//           .set({

//         'uid': uid,
//         'name': name,
//         'phone': phone,
//         'email': email,

//         'createdAt':
//             FieldValue.serverTimestamp(),
//       });

//       Get.snackbar(
//         "Success",
//         "Account created successfully",
//       );

//       Get.offAllNamed(AppRoutes.login);

//     } on FirebaseAuthException catch (e) {

//       Get.snackbar(
//         "Error",
//         e.message ?? "Signup failed",
//       );

//     } catch (e) {

//       Get.snackbar(
//         "Error",
//         e.toString(),
//       );

//     } finally {

//       isLoading = false;
//       update();
//     }
//   }

//   /// LOGOUT
//   Future<void> logout() async {

//     await auth.signOut();

//     Get.offAllNamed(AppRoutes.login);
//   }

//   /// GOOGLE SIGN IN
//   Future<void> signInWithGoogle() async {

//     Get.snackbar(
//       "Coming Soon",
//       "Google Login not implemented yet",
//     );
//   }

//   /// FACEBOOK SIGN IN
//   Future<void> signInWithFacebook() async {

//     Get.snackbar(
//       "Coming Soon",
//       "Facebook Login not implemented yet",
//     );
//   }
// }



import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/core/services/credentials_storage.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthController extends GetxController {
  final FirebaseAuth      _auth      = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading       = false;
  bool isDeleting      = false;

  final GoogleSignIn      _googleSignIn = GoogleSignIn();
 
  // ── STATE ─────────────────────────────────────────────

  bool isGoogleLoading = false; // google button loading

  User? get _user => _auth.currentUser;

  Map<String, String> get _appwriteHeaders => {
    'X-Appwrite-Project': AppwriteService.projectId,
    'Content-Type': 'application/json',
  };

  void _reloadProfile() {
  // If controller exists (shouldn't after delete, but just in case)
  if (Get.isRegistered<ProfileController>()) {
    Get.find<ProfileController>().loadUserData();
  }
}

  // ── LOGIN ─────────────────────────────────────────────
  // Future<void> login({
  //   required String email,
  //   required String password,
  // }) async {
  //   try {
  //     isLoading = true;
  //     update();
  //     await _auth.signInWithEmailAndPassword(
  //         email: email, password: password);
  //         _reloadProfile();
  //     Get.offAllNamed(AppRoutes.navigation);
  //   } on FirebaseAuthException catch (e) {
  //     Get.snackbar('Error', e.message ?? 'Login failed');
  //   } catch (e) {
  //     Get.snackbar('Error', e.toString());
  //   } finally {
  //     isLoading = false;
  //     update();
  //   }
  // }
  Future<void> login({
  required String email,
  required String password,
  bool rememberMe = false,   // ← new param, default false so nothing else breaks
}) async {
  try {
    isLoading = true;
    update();

    await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    // ── Save or clear credentials based on checkbox ──
    if (rememberMe) {
      await CredentialsStorage.save(email: email, password: password);
    } else {
      await CredentialsStorage.clear();
    }

    _reloadProfile();
    Get.find<GuestService>().exitGuestMode();
    Get.offAllNamed(AppRoutes.navigation);

  } on FirebaseAuthException catch (e) {
    Get.snackbar(
      'Login Failed',
      _authErrorMessage(e.code),
      backgroundColor: const Color(0xFFE53935),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  } catch (e) {
    Get.snackbar('Error', e.toString(),
        snackPosition: SnackPosition.BOTTOM);
  } finally {
    isLoading = false;
    update();
  }
}

  // ── SIGNUP ────────────────────────────────────────────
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
          email: email, password: password);
      final uid = cred.user!.uid;

      await _firestore.collection('users').doc(uid).set({
        'uid':       uid,
        'name':      name,
        'phone':     phone,
        'email':     email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      Get.snackbar('Success', 'Account created successfully');
      Get.offAllNamed(AppRoutes.login);
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', e.message ?? 'Signup failed');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading = false;
      update();
    }
  }

// lib/controllers/auth_controllers.dart

// ── LOGOUT ────────────────────────────────────────────
Future<void> logout() async {

  await _auth.signOut();
  if (Get.isRegistered<ProfileController>()) {
    Get.delete<ProfileController>(force: true);
  }
  // ← Enter guest mode instead of going to login
  Get.find<GuestService>().enterGuestMode();
}

// ── DELETE ACCOUNT ────────────────────────────────────
Future<void> deleteAccount() async {
  if (_user == null) return;

  isDeleting = true;
  update();

  try {
    final uid = _user!.uid;

    await _deleteAppwriteOrders(uid);
    await _firestore.collection('users').doc(uid).delete();
    print('✅ Firestore user doc deleted');

    await _user!.delete();
    print('✅ Firebase Auth account deleted');

    if (Get.isRegistered<ProfileController>()) {
      Get.delete<ProfileController>(force: true);
    }

    // ← Enter guest mode instead of going to login
    Get.find<GuestService>().enterGuestMode();

    Get.snackbar(
      '✅ Account Deleted',
      'Your account and all data have been permanently removed.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF1A1A2E),
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  } on FirebaseAuthException catch (e) {
    if (e.code == 'requires-recent-login') {
      isDeleting = false;
      update();
      _showReAuthDialog();
      return;
    }
    Get.snackbar('Error', e.message ?? 'Failed to delete account');
  } catch (e) {
    print('❌ deleteAccount error: $e');
    Get.snackbar('Error', 'Failed to delete account. Please try again.');
  } finally {
    isDeleting = false;
    update();
  }
}

  // ── DELETE ALL APPWRITE ORDERS ────────────────────────
  Future<void> _deleteAppwriteOrders(String userId) async {
    try {
      // Step 1 — Fetch all orders for this user
      final rawUrl =
          '${AppwriteService.endpoint}'
          '/databases/${AppwriteConstants.databaseId}'
          '/collections/${AppwriteConstants.ordersCollectionId}'
          '/documents';

      final request = http.Request('GET', Uri.parse(rawUrl));
      request.headers.addAll(_appwriteHeaders);

      final streamed  = await request.send();
      final response  = await http.Response.fromStream(streamed);

      if (response.statusCode != 200) {
        print('❌ Failed to fetch orders: ${response.statusCode}');
        return;
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final docs = (json['documents'] as List)
          .where((d) => (d as Map<String, dynamic>)['userId'] == userId)
          .toList();

      print('🗑️ Deleting ${docs.length} orders for user $userId');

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
          print('✅ Deleted order $docId');
        } else {
          print('❌ Failed to delete order $docId: ${deleteResponse.statusCode}');
        }
      }

      print('✅ All Appwrite orders deleted for $userId');
    } catch (e) {
      print('❌ _deleteAppwriteOrders error: $e');
    }
  }

  // ── RE-AUTH DIALOG (required by Firebase for deletion) ──
  void _showReAuthDialog() {
    final passwordCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Confirm Identity',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'For security, please enter your password to confirm account deletion.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordCtrl,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'Enter your password',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await _reAuthAndDelete(passwordCtrl.text.trim());
            },
            child: const Text(
              'Confirm Delete',
              style: TextStyle(
                  color: Color(0xFFE53935),
                  fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Future<void> _reAuthAndDelete(String password) async {
    if (_user?.email == null) return;
    try {
      // Re-authenticate with current credentials
      final cred = EmailAuthProvider.credential(
        email: _user!.email!,
        password: password,
      );
      await _user!.reauthenticateWithCredential(cred);
      print('✅ Re-authenticated successfully');

      // Now retry deletion
      await deleteAccount();
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', e.message ?? 'Re-authentication failed');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }







Future<void> signInWithGoogle() async {
  isGoogleLoading = true;
  update();

  try {
    // ✅ Full cleanup before showing picker
    try {
      await _googleSignIn.disconnect();
    } catch (_) {}
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    try {
      await _auth.signOut();
    } catch (_) {}

    // ✅ Small delay to let Firebase clear session fully
    await Future.delayed(const Duration(milliseconds: 300));

    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

    if (googleUser == null) {
      isGoogleLoading = false;
      update();
      return;
    }

    // ✅ Force fresh auth tokens — don't use cached ones
    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    if (googleAuth.idToken == null) {
      throw Exception('Failed to get Google ID token');
    }

    final credential = GoogleAuthProvider.credential(
      idToken:     googleAuth.idToken,
      accessToken: googleAuth.accessToken,
    );

    // ✅ Sign in to Firebase with the SELECTED account's credential
    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user;

    if (user == null) throw Exception('Firebase returned null user');

    print('✅ Signed in as: ${user.email}'); // verify correct account

    // Save to Firestore if new user
    final doc  = _firestore.collection('users').doc(user.uid);
    final snap = await doc.get();

    if (!snap.exists) {
      await doc.set({
        'uid':       user.uid,
        'name':      user.displayName ?? '',
        'email':     user.email ?? '',
        'phone':     user.phoneNumber ?? '',
        'photoUrl':  user.photoURL ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    _reloadProfile();

    Get.offAllNamed(AppRoutes.navigation);
   

  } on FirebaseAuthException catch (e) {
    Get.snackbar(
      'Google Sign In Failed',
      _authErrorMessage(e.code),
      backgroundColor: const Color(0xFFE53935),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  } catch (e) {
    Get.snackbar(
      'Google Sign In Failed',
      'Something went wrong. Please try again.',
      backgroundColor: const Color(0xFFE53935),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
    print('❌ Google Sign In: $e');
  } finally {
    isGoogleLoading = false;
    update();
  }
}

   // ── FORGOT PASSWORD ───────────────────────────────────
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      print('✅ Password reset email sent to $email');
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Error',
        _authErrorMessage(e.code),
        backgroundColor: const Color(0xFFE53935),
        colorText: const Color(0xFFFFFFFF),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: const Color(0xFFE53935),
          colorText: const Color(0xFFFFFFFF),
          snackPosition: SnackPosition.BOTTOM);
    }
  }


  String _authErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password. Please try again';
      case 'invalid-email':
        return 'Please enter a valid email address';
      case 'email-already-in-use':
        return 'An account already exists with this email';
      case 'weak-password':
        return 'Password must be at least 6 characters';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      case 'network-request-failed':
        return 'No internet connection. Please check your network';
      case 'invalid-credential':
        return 'Invalid credentials. Please check and try again';
      case 'account-exists-with-different-credential':
        return 'Account exists with a different sign-in method';
      default:
        return 'Authentication failed. Please try again';
    }
  }

  Future<void> signInWithFacebook() async =>
      Get.snackbar('Coming Soon', 'Facebook Login not implemented yet');
}