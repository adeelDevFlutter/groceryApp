import 'dart:async';
import 'dart:io';

import 'package:appwrite/appwrite.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Query;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/appwrite_auth_service.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/core/services/credentials_storage.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/services/notification_service.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;
  bool isDeleting = false;

  // NATIVE Google sign-in (Dec 2026): serverClientId = Appwrite
  // native sign-in wala Web client — Google ID token isi client
  // ke liye issue hota hai, jo Appwrite accept karta hai (Native
  // sign-in ki "Web client IDs" list mein hai). Firebase bhi yehi
  // token accept karta hai — ye client usi GCP project
  // (grocery-app-26cc7) ka hai. Android client ID yahan nahi
  // dalni.
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: AppwriteAuthService.googleServerClientId,
  );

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

      // LOGIN NO-INTERNET (Dec 2026): offline ho to sign-in try
      // hi mat karo — seedha "Internet nahi hai" snackbar.
      if (!await _checkOnlineBeforeLogin()) return;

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
      // FIX 30: login ke waqt allowRecoveryEmail true hai — typed
      // + save hue dono passwords fail hon aur Appwrite account
      // pehle se bana ho to recovery email bhej di jati hai, aur
      // user ko bataya jata hai (order-time calls se email NAHI
      // bhejta, warna har order try par email jayegi).
      final appwriteOk = await AppwriteAuthService.signInWithEmail(
        email: email,
        password: password,
        allowRecoveryEmail: true,
      );
      if (!appwriteOk &&
          AppwriteAuthService.lastRecoveryEmailSent) {
        // RECOVERY (Part B, Dec 2026): Appwrite session nahi bana,
        // recovery mail bheji gayi. Imaandaar message dikhao aur
        // LOGIN par hi raho — home par drop mat karo jaise login
        // ho gaya ho. User mail wale link se password reset kar
        // ke dobara login karega. Firebase session bhi khatam
        // karo taaki app state "logged in" na samjhe.
        WidgetHelpers.infoSnackbar(
          'recovery_email_sent_title'.tr,
          'recovery_email_sent_message'.tr,
        );
        try {
          await _auth.signOut();
        } catch (_) {}
        return;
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
      // LOGIN NO-INTERNET (Dec 2026): network error ho to raw
      // exception text ki bajaye seedha "Internet nahi hai" dikhao.
      if (_isNetworkError(e)) {
        WidgetHelpers.errorSnackbar(
          'auth_no_internet_title'.tr,
          'auth_no_internet'.tr,
        );
      } else {
        WidgetHelpers.errorSnackbar(
          'auth_error'.tr,
          e.toString(),
        );
      }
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
  // CHANGE PASSWORD — Fix 18 (muse branch)
  // ─────────────────────────────────────────────────────────────
  /// Dono passwords ko ek saath ek hi naye password par badalta hai
  /// (Change Password screen se call hota hai), taaki Firebase se
  /// "forgot password" reset ke baad Appwrite ka password purana
  /// reh kar order na roke.
  ///
  /// Tarteeb (jaan boojh kar):
  /// 1) Firebase pehle. `requires-recent-login` aaye to kuch bhi
  ///    change kiye baghair ruko — Appwrite ko chhedo hi mat, taaki
  ///    dono ka password alag na ho jaye. Purana password mile to
  ///    usi se dobara authenticate kar ke retry karo.
  /// 2) Phir Appwrite (AppwriteAuthService.changePassword).
  /// 3) Appwrite na badla to Firebase ko wapas purane password par
  ///    lao (rollback) — sirf tab jab purana password maloom ho
  ///    (user ne diya ho ya Remember Me se save ho). Is se dono
  ///    sync rehte hain (dono purane), user dobara koshish kar
  ///    sakta hai. Rollback na ho sake to natija `partial` batata
  ///    hai — khamoshi se aadha kaam nahi chhoda jata.
  /// 4) Dono badal jayein to Remember Me wale save hue credentials
  ///    bhi naye password par update karo, warna agli dafa
  ///    auto-login / Appwrite session purane password se banega.
  ///
  /// Google se login karne walon ka Firebase mein koi password
  /// nahi hota — un ke liye Firebase wala step skip hota hai
  /// (`firebaseSkipped`), sirf Appwrite ka (random) password
  /// badalta hai. User logout NAHI hota, session waisa hi rehta
  /// hai. Kabhi throw NAHI karta — har natija result mein hai.
  Future<PasswordChangeResult> changePassword({
    required String newPassword,
    String? oldPassword,
  }) async {
    final user = _user;
    if (user == null || user.email == null) {
      return const PasswordChangeResult(
        firebaseChanged: false,
        appwriteChanged: false,
        needsReauth: true,
        needsOldPassword: false,
      );
    }

    final email = user.email!;
    final hasPasswordProvider = user.providerData.any(
      (info) => info.providerId == 'password',
    );
    final oldPw =
        oldPassword?.trim().isNotEmpty == true ? oldPassword!.trim() : null;

    // ── 1) Firebase ──
    bool firebaseOk = false;
    bool firebaseSkipped = false;
    if (!hasPasswordProvider) {
      // Google (ya kisi aur) se login — Firebase mein badalne ke
      // liye koi password hi nahi hai.
      firebaseSkipped = true;
    } else {
      try {
        await user.updatePassword(newPassword);
        firebaseOk = true;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'requires-recent-login' && oldPw != null) {
          try {
            final cred = EmailAuthProvider.credential(
              email: email,
              password: oldPw,
            );
            await user.reauthenticateWithCredential(cred);
            await user.updatePassword(newPassword);
            firebaseOk = true;
          } on FirebaseAuthException catch (e2) {
            debugPrint(
              '❌ Firebase password re-auth ke baad bhi nahi badla: '
              '${e2.code}',
            );
            return const PasswordChangeResult(
              firebaseChanged: false,
              appwriteChanged: false,
              needsReauth: true,
              needsOldPassword: false,
            );
          }
        } else if (e.code == 'requires-recent-login') {
          return const PasswordChangeResult(
            firebaseChanged: false,
            appwriteChanged: false,
            needsReauth: true,
            needsOldPassword: false,
          );
        } else {
          debugPrint(
            '❌ Firebase password nahi badla: ${e.code} ${e.message}',
          );
          return const PasswordChangeResult(
            firebaseChanged: false,
            appwriteChanged: false,
            needsReauth: false,
            needsOldPassword: false,
          );
        }
      } catch (e) {
        debugPrint('❌ Firebase change-password error: $e');
        return const PasswordChangeResult(
          firebaseChanged: false,
          appwriteChanged: false,
          needsReauth: false,
          needsOldPassword: false,
        );
      }
    }

    // ── 2) Appwrite ──
    final appwriteResult = await AppwriteAuthService.changePassword(
      newPassword: newPassword,
      oldPassword: oldPw,
    );
    final appwriteOk =
        appwriteResult == AppwritePasswordChange.changed;

    // ── 3) Rollback: Appwrite na badla to Firebase bhi wapas ──
    if (!appwriteOk && firebaseOk) {
      final rollbackOld = oldPw ??
          CredentialsStorage.getSaved()?['password'];
      if (rollbackOld != null &&
          rollbackOld.isNotEmpty &&
          rollbackOld != newPassword) {
        try {
          await user.updatePassword(rollbackOld);
          firebaseOk = false;
          debugPrint(
            '↩️ Firebase password wapas purane par kar diya '
            '(Appwrite sync nahi hua)',
          );
        } catch (e) {
          // Rollback na ho saka — natija `partial` batayega ke
          // Firebase naya hai aur Appwrite purana hai.
          debugPrint('❌ Firebase rollback nahi ho saka: $e');
        }
      }
    }

    // ── 4) Remember Me credentials naye password par ──
    if (firebaseOk && appwriteOk) {
      final saved = CredentialsStorage.getSaved();
      if (saved != null && saved['email'] == email) {
        await CredentialsStorage.save(
          email: email,
          password: newPassword,
        );
      }
    }

    return PasswordChangeResult(
      firebaseChanged: firebaseOk,
      firebaseSkipped: firebaseSkipped,
      appwriteChanged: appwriteOk,
      needsReauth: false,
      needsOldPassword:
          appwriteResult == AppwritePasswordChange.needsOldPassword,
    );
  }

  // ─────────────────────────────────────────────────────────────
  // PASSWORD RECOVERY — Fix 21 (muse branch)
  // ─────────────────────────────────────────────────────────────
  /// Recovery email dobara bhejo (reset screen se "dobara bhejein").
  /// Kabhi throw NAHI karta.
  Future<bool> resendAppwriteRecoveryEmail(String email) =>
      AppwriteAuthService.sendRecoveryEmail(email);

  /// Email wale link se aaye userId/secret se Appwrite password
  /// lagao (reset screen se call hota hai), aur Firebase ka
  /// password bhi usi naye par sync karo taaki dono ek rahein.
  ///
  /// - Appwrite pehle (AppwriteAuthService.completeRecovery):
  ///   password badalta hai, save hota hai, session ban jata hai.
  /// - Phir Firebase (sirf email/password users): updatePassword
  ///   best-effort hai — `requires-recent-login` aaye to Firebase
  ///   purana hi rehta hai, lekin Appwrite session phir bhi chalta
  ///   hai (save hue Appwrite password se agli login par bhi), aur
  ///   natija `firebaseSynced: false` batata hai taaki screen user
  ///   ko bata sake. Google users ke liye Firebase step hota hi
  ///   nahi (un ka Firebase password hai hi nahi).
  /// - Dono sync ho jayein to Remember Me credentials bhi naye
  ///   password par update karo.
  /// Kabhi throw NAHI karta — har natija result mein hai.
  Future<RecoveryCompletion> completeAppwriteRecovery({
    required String userId,
    required String secret,
    required String newPassword,
  }) async {
    final email = _user?.email;
    final result = await AppwriteAuthService.completeRecovery(
      userId: userId,
      secret: secret,
      newPassword: newPassword,
      email: email,
    );
    if (!result.ok) return result;

    final user = _user;
    if (user == null || email == null) {
      return const RecoveryCompletion(
        ok: true,
        invalidLink: false,
        firebaseSynced: true,
      );
    }

    final hasPasswordProvider = user.providerData.any(
      (info) => info.providerId == 'password',
    );
    if (!hasPasswordProvider) {
      // Google user — Firebase password hota hi nahi.
      return const RecoveryCompletion(
        ok: true,
        invalidLink: false,
        firebaseSynced: true,
      );
    }

    try {
      await user.updatePassword(newPassword);
      final saved = CredentialsStorage.getSaved();
      if (saved != null && saved['email'] == email) {
        await CredentialsStorage.save(
          email: email,
          password: newPassword,
        );
      }
      return const RecoveryCompletion(
        ok: true,
        invalidLink: false,
        firebaseSynced: true,
      );
    } catch (e) {
      debugPrint(
        '⚠️ Recovery: Firebase password sync nahi hua: $e',
      );
      return const RecoveryCompletion(
        ok: true,
        invalidLink: false,
        firebaseSynced: false,
      );
    }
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

      // FIX 37 (muse branch): Appwrite USER record bhi server-side
      // delete karo (Appwrite Function se) — orders + Firestore
      // delete ke BAAD, session delete se PEHLE (Function call ke
      // liye session zinda hona chahiye). Best-effort hai: Function
      // fail ho ya abhi setup na hui ho to bhi Firebase/session
      // delete hota hai — user phansna nahi chahiye. LEKIN is surat
      // mein "all data deleted" poora sach nahi hota: Appwrite user
      // record reh jata hai aur dobara usi Google ID se register
      // par 400 general_bad_request aa sakta hai (lingering OAuth
      // identity). Function setup ke console steps PR #1 ki body
      // mein (Fix 37) aur functions/delete-appwrite-user/README.md
      // mein dekhein.
      final appwriteUserDeleted =
          await AppwriteAuthService.deleteUserRecordViaFunction();
      if (!appwriteUserDeleted) {
        debugPrint(
          '⚠️ FIX 37: Appwrite user record delete nahi hua — '
          'Function fail ya setup pending; Firebase/session delete '
          'phir bhi hoga.',
        );
      }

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
      // LOGIN NO-INTERNET (Dec 2026): offline ho to Google
      // picker kholo hi mat — seedha "Internet nahi hai" snackbar.
      if (!await _checkOnlineBeforeLogin()) return;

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
      // FIX 21: account pehle se bana ho aur password is device
      // par save na ho to recovery email bhej di jati hai — user
      // ko batana zaroori hai, warna wo samjhega login ho gaya
      // aur order karte waqt rok diya jayega.
      if (user.email != null && user.email!.isNotEmpty) {
        final appwriteResult =
            await AppwriteAuthService.signInWithGoogle(
          email: user.email!,
          name: user.displayName,
          // NATIVE (Dec 2026): Firebase se mila fresh ID token —
          // Appwrite session browser khole baghair.
          idToken: googleAuth.idToken,
        );
        if (appwriteResult == GoogleAppwriteResult.recoverySent) {
          // RECOVERY (Part B, Dec 2026): Appwrite session nahi bana,
          // recovery mail bheji gayi. Imaandaar message dikhao aur
          // LOGIN par hi raho — home par drop mat karo jaise login
          // ho gaya ho. User mail wale link se password reset kar
          // ke dobara login karega. Firebase session bhi khatam
          // karo taaki app state "logged in" na samjhe.
          WidgetHelpers.infoSnackbar(
            'recovery_email_sent_title'.tr,
            'recovery_email_sent_message'.tr,
          );
          try {
            await _auth.signOut();
          } catch (_) {}
          return;
        }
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
      // LOGIN NO-INTERNET (Dec 2026): offline ho to "Google sign
      // in failed" ki bajaye seedha "Internet nahi hai" dikhao.
      // Cancel yahan kabhi nahi aata — googleUser == null pehle
      // hi silent return ho jata hai.
      if (_isNetworkError(e)) {
        WidgetHelpers.errorSnackbar(
          'auth_no_internet_title'.tr,
          'auth_no_internet'.tr,
        );
      } else {
        WidgetHelpers.errorSnackbar(
          'auth_google_failed'.tr,
          'auth_something_wrong'.tr,
        );
      }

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
  // LOGIN NO-INTERNET (Dec 2026)
  // ─────────────────────────────────────────────────────────────
  /// Login se pehle internet check karo (ConnectivityService —
  /// connectivity_plus + asal DNS lookup). Offline ho to
  /// "Internet nahi hai" snackbar dikhata hai aur `false` deta
  /// hai — caller sign-in try hi na kare. Service register na ho
  /// to `true` (check skip — exception mapping phir bhi pakdega).
  Future<bool> _checkOnlineBeforeLogin() async {
    if (!Get.isRegistered<ConnectivityService>()) return true;
    return Get.find<ConnectivityService>().checkAndAlert(
      message: 'auth_no_internet'.tr,
    );
  }

  /// Login mein network error pehchano: SocketException, usay
  /// lapaitne wala ClientException, "Failed host lookup" /
  /// "No address associated with hostname", Firebase Google
  /// sign-in ka PlatformException network_error / ApiException 7,
  /// aur timeouts. Ghalat password, user-not-found, cancel waghera
  /// kabhi `true` nahi dete — un ke message waisay hi rehte hain.
  bool _isNetworkError(Object e) {
    if (e is SocketException) return true;
    if (e is TimeoutException) return true;
    if (e is PlatformException) {
      if (e.code == 'network_error') return true;
      // Google Sign-In ApiException 7 = NETWORK_ERROR.
      if (e.message != null && e.message!.contains('ApiException: 7')) {
        return true;
      }
      return false;
    }
    final text = e.toString();
    return text.contains('SocketException') ||
        text.contains('Failed host lookup') ||
        text.contains('No address associated with hostname') ||
        text.contains('Network is unreachable');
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

/// Change Password ka natija (Fix 18) — screen isi se faisla
/// karti hai ke success dikhaye, purana password mange, ya dobara
/// login karwaye.
class PasswordChangeResult {
  /// Firebase ka password badal gaya.
  final bool firebaseChanged;

  /// Firebase mein badalne ke liye password hi nahi tha (Google se
  /// login) — ye fail nahi, skip hai.
  final bool firebaseSkipped;

  /// Appwrite ka password badal gaya.
  final bool appwriteChanged;

  /// Firebase ne dobara login manga (`requires-recent-login`) —
  /// user ko ek dafa dobara login karwana hoga.
  final bool needsReauth;

  /// Appwrite ko purana password chahiye — user se purana password
  /// mang kar dobara try karo.
  final bool needsOldPassword;

  const PasswordChangeResult({
    required this.firebaseChanged,
    this.firebaseSkipped = false,
    required this.appwriteChanged,
    required this.needsReauth,
    required this.needsOldPassword,
  });

  /// Dono (jo lagoo hon) badal gaye — order ab chalna chahiye.
  bool get success =>
      (firebaseChanged || firebaseSkipped) && appwriteChanged;

  /// Aik badla, doosra nahi — user ko saaf batana zaroori hai.
  bool get partial =>
      (firebaseChanged || firebaseSkipped) != appwriteChanged;
}