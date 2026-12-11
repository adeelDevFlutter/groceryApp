// lib/core/services/appwrite_auth_service.dart
//
// APPWRITE SESSION — orders ki security ke liye (Fix 15, muse branch).
//
// MASLA (401 "Permissions must be one of: (any, guests)"):
// OrderRepository pehle order par `read/write("user:<Firebase UID>")`
// permission lagata tha, lekin request mein koi Appwrite session nahi
// bheja jata tha — sirf X-Appwrite-Project header. Appwrite us request
// ko unauthenticated guest samajhta tha, aur guest ke liye sirf
// "any"/"guests" permission allowed hai, is liye har order 401 par
// fail hota tha (manual bhi, voice agent bhi).
//
// HAL (is file mein, ek jagah):
// - Firebase login/signup ke saath Appwrite mein bhi account/session
//   banta hai (usi email/password se). Order ka `userId` aur uski
//   permissions mein ab Appwrite user ID jati hai — Firebase UID NAHI,
//   kyunki Appwrite `user:` permission sirf apni user ID se match karta
//   hai.
// - Firebase ka link khatm NAHI hua: login ab bhi Firebase Auth se,
//   user profile ab bhi Firestore mein, notifications ab bhi FCM se.
//   Appwrite session sirf orders ke liye izafi pehchan hai.
// - Ye service kabhi Firebase login/signup ko fail NAHI karti:
//   Appwrite session na ban sake (offline, purana password, waghera)
//   to sirf `false` return hota hai aur Firebase login waisa hi
//   chalta hai; order us waqt saaf message ke saath rok diya jata hai
//   (OrderController dekhein).
//
// LIMITS (jaan boojh kar, code mein bhi likhe hain):
// - Google se login karne walon ka koi password nahi hota, is liye
//   unke liye is device par aik random Appwrite password banakar
//   save kiya jata hai. Agar wohi Google user doosre phone par login
//   kare to wahan uska Appwrite account pehle se bana hoga aur
//   password maloom nahi hoga.
//   FIX 21 (muse branch): us waqt Appwrite session banane ki bajaye
//   khud-ba-khud recovery email bhej di jati hai — user email wale
//   link se naya password lagata hai (completeRecovery), purana
//   account aur uski history waisi hi rehti hai, account delete
//   nahi hota aur naya account nahi banta. Part B (Dec 2026):
//   link ab https reset page par jata hai (browser mein reset),
//   "Open in app" se app ki reset screen bhi khulti hai.
// - Firebase password reset karne se Appwrite password NAHI badalta.
//   Pehle se bana hua Appwrite session chalta rehta hai; naya session
//   (naya phone / logout ke baad) tabhi banega jab purana Appwrite
//   password yaad ho. Zaroorat pare to admin Appwrite console
//   (Auth -> Users) se us user ka password reset kar sakta hai.
//   FIX 18 (muse branch): is ke liye app mein Change Password screen
//   hai — wahan se dono ka password ek saath ek hi naya password par
//   badal jata hai (AuthController.changePassword dekhein), taaki
//   dobara ye masla na ho.
// - FIX 28 (muse branch): logout ke baad doosre account se login par
//   "401 Creation of a session is prohibited when a session is
//   active" aata tha. Wajah: _dropCurrentSession() delete ka error
//   silently ignore kar deta tha (delete fail ho to session active
//   rehta hai), aur signInWithGoogle step 2 mein account banane se
//   pehle session drop hi nahi hota tha — logout par anonymous
//   session wapas ban jata hai, to naya email session ban hi nahi
//   sakta tha. Ab har session/account banane se pehle current
//   session pakka delete + verify hota hai, aur session-active 401
//   par ek dafa dobara drop karke retry hota hai. Session delete
//   karna sirf session khatm karta hai — account, orders ya koi
//   data delete NAHI hota.
// - NATIVE Google sign-in (Dec 2026, muse branch): Google users
//   ke liye Appwrite session ka pehla rasta ab ID-token session
//   hai (signInWithGoogle mein) — Firebase Google sign-in se mila
//   fresh ID token seedha Appwrite ko bheja jata hai: no browser,
//   no redirect, no secret, no mail. Purana user email-match se
//   apne existing account mein aata hai. Native na ho sake to
//   browser OAuth2 (Fix 30) FALLBACK hai, phir purana
//   random-password + recovery flow — delete nahi hua. Kamyab
//   login par aik hi Google prompt hota hai (Firebase) — Appwrite
//   ke liye alag browser prompt nahi khulta.
//   Email users ke liye AUTO-HEAL: login par typed (Firebase)
//   password se session na bane lekin save hue Appwrite password
//   se ban jaye to Appwrite password ko typed password par update
//   kar diya jata hai, taaki dono phir sync ho jayein. Dono fail
//   hon aur account pehle se bana ho to login ke waqt hi recovery
//   email bhej di jati hai (order-time calls se NAHI — warna har
//   order try par email jayegi).
// - FIX 30 ANALYZE FIX: `_createEmailSession` ka return type
//   `Session` hai — SDK 24.2.0 mein `Session` sirf
//   `package:appwrite/models.dart` mein hota hai, `appwrite.dart`
//   se export NAHI hota, is liye models.dart import zaroori hai
//   (aur `OAuthProvider` ke liye `enums.dart`).

import 'dart:convert';
import 'dart:math';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart';
import 'package:appwrite/models.dart';
// FIX 34 (muse branch): `HttpMethod` SDK ki public `appwrite.dart`
// se export nahi hota — `Client.call` ke liye seedha
// `src/enums.dart` se lo (SDK pinned 24.2.0, pubspec.lock).
// Is file mein sirf HttpMethod + ResponseType hain, enums.dart
// wale naam (OAuthProvider waghera) se koi clash nahi.
import 'package:appwrite/src/enums.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/core/services/credentials_storage.dart';

/// Appwrite password change ka natija (Fix 18).
enum AppwritePasswordChange {
  /// Dono — password badal gaya.
  changed,

  /// Server ne purana password manga (ya purana ghalat tha) —
  /// caller user se purana password mang kar dobara try kare.
  needsOldPassword,

  /// Koi Appwrite session nahi — pehle dobara login karna hoga.
  noSession,

  /// Koi aur wajah se fail (network waghera).
  failed,
}

/// Google login ke baad Appwrite session ka natija (Fix 21).
enum GoogleAppwriteResult {
  /// Session ban gaya — order/history chalenge.
  sessionOk,

  /// Account pehle se bana hua tha aur is device par password
  /// save nahi tha — recovery email bhej di gayi hai, user ko
  /// email mein link par click karna hai.
  recoverySent,

  /// Session nahi bana aur recovery email bhi nahi bheji ja saki.
  failed,
}

/// Appwrite password recovery (Fix 21) mukammal karne ka natija.
class RecoveryCompletion {
  /// Appwrite password badal gaya (aur session banane ki koshish
  /// ki gayi — email maloom ho to foran, warna agli login par
  /// save hue password se).
  final bool ok;

  /// Link ghalat ya expire ho gaya (1 ghanta) — dobara email bhejo.
  final bool invalidLink;

  /// Firebase ka password bhi naye par sync hua ya nahi (email
  /// users ke liye; Google users ke liye hamesha true — un ka
  /// Firebase password hota hi nahi).
  final bool firebaseSynced;

  const RecoveryCompletion({
    required this.ok,
    required this.invalidLink,
    required this.firebaseSynced,
  });
}

class AppwriteAuthService {
  static final _box = GetStorage('appwrite_auth');

  static const _keyUserId = 'appwrite_user_id';
  static const _keyGooglePassword = 'google_appwrite_password';

  /// Recovery se badla hua Appwrite password (Firebase password se
  /// alag ho gaya ho to bhi) — signInWithEmail / ensureSession mein
  /// fallback ke liye (Fix 21). Sirf casual reading se bachne ke
  /// liye XOR obfuscation hai — ye encryption NAHI hai.
  static const _keyAppwritePassword = 'appwrite_password';

  /// Recovery email wala link kis scheme par app kholta hai.
  /// Appwrite ko createRecovery mein yehi URL diya jata hai.
  /// Live test se verify (2026-12-06): Appwrite ne is URL ko
  /// accept kiya (createRecovery → 201).
  static String get recoveryScheme =>
      'appwrite-callback-${AppwriteService.projectId}';

  /// Recovery email wala link kis https page par jata hai (Part B,
  /// Dec 2026). Pehle custom scheme tha
  /// (appwrite-callback-...://reset-password) jo Gmail se tap
  /// karne par khulta hi nahi tha (dead end). Ab link Firebase
  /// Hosting page par jata hai — user browser mein hi password
  /// reset kar leta hai (app khulna zaroori nahi). Page par
  /// "Open in app" button bhi hai jo purane custom-scheme deep
  /// link se app ki reset screen kholta hai.
  /// ZAROORI: page deploy hone se pehle recovery mail ke links
  /// 404 denge — pehle `firebase deploy --only hosting` karo
  /// (PR body mein steps hain). Aur Appwrite console mein
  /// `grocery-app-26cc7.firebaseapp.com` ko Web platform add
  /// karna zaroori hai, warna browser se updateRecovery CORS
  /// error dega. Appwrite is URL ke aage ?userId=...&secret=...
  /// lagata hai (expire 1 ghanta).
  static const String recoveryUrl =
      'https://grocery-app-26cc7.firebaseapp.com/reset-password';

  /// Google OAuth2 session ke liye success/failure URLs (Fix 30).
  /// Scheme wahi hai jo recovery link ka hai (AndroidManifest /
  /// Info.plist mein pehle se registered). Hosts alag hain
  /// (oauth-success / oauth-failure) taaki Android par har deep
  /// link sirf ek activity ko mile (CallbackActivity ko OAuth,
  /// MainActivity ko reset-password) — koi chooser dialog nahi.
  static String get oauthSuccessUrl => '$recoveryScheme://oauth-success';
  static String get oauthFailureUrl => '$recoveryScheme://oauth-failure';

  /// NATIVE Google sign-in (Dec 2026) — Google Cloud Web client ID.
  /// `google_sign_in` ko `serverClientId` ke tor par diya jata hai
  /// (AuthController) taaki Google ID token isi client ke liye
  /// issue ho; Appwrite console mein Google provider ke Native
  /// sign-in mein yehi ID "Web client IDs" mein hai, is liye
  /// Appwrite token accept karta hai. YE SECRET NAHI — client ID
  /// public hoti hai, is liye code mein rakhna theek hai. Android
  /// client ID yahan NAHI dalni (wo sirf package + SHA-1 ke liye
  /// hoti hai, token ke liye nahi).
  static const String googleServerClientId =
      '720929258816-2iupp0oocp00evv1mi6c0t12qpv0sss7.apps.googleusercontent.com';

  /// Aakhri signInWithEmail call mein recovery email bheji gayi ya
  /// nahi — AuthController login par user ko batane ke liye. Har
  /// signInWithEmail call ke shuru mein false ho jata hai.
  static bool _lastRecoveryEmailSent = false;
  static bool get lastRecoveryEmailSent => _lastRecoveryEmailSent;

  // Sirf casual reading se bachne ke liye XOR obfuscation hai —
  // ye encryption NAHI hai (CredentialsStorage wala tareeqa).
  static const _xorKey = r'appwr1te-s3ssion-k3y';

  static String? _cachedUserId;
  static Future<String?>? _restoreInFlight;

  /// Abhi ke Appwrite (email) user ki ID, ya null agar session
  /// anonymous hai ya koi session nahi. YEHI id orders mein
  /// `userId` aur `user:` permissions ke liye istemal hoti hai —
  /// har jagah ek hi source, kahin alag logic nahi.
  static String? get currentUserId {
    _cachedUserId ??= _box.read<String>(_keyUserId);
    return _cachedUserId;
  }

  static bool get hasEmailSession => currentUserId != null;

  static void _cacheUserId(String? id) {
    _cachedUserId = id;
    if (id == null) {
      _box.remove(_keyUserId);
    } else {
      _box.write(_keyUserId, id);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // RESTORE — app start par purana session wapas lao
  // ─────────────────────────────────────────────────────────────
  /// SDK mein save hue session se user lao. Anonymous session ho
  /// (startup par banta hai) to uski ID orders ke liye bekaar hai —
  /// anonymous user ka email khali hota hai, is liye null return
  /// hota hai. Aik hi waqt par do restore calls hon to aik hi
  /// network call hoti hai.
  static Future<String?> restoreSession() {
    if (_cachedUserId != null) return Future.value(_cachedUserId);
    _restoreInFlight ??=
        _restoreSessionImpl().whenComplete(() => _restoreInFlight = null);
    return _restoreInFlight!;
  }

  static Future<String?> _restoreSessionImpl() async {
    try {
      await AppwriteService.ensureReady();
      final user = await AppwriteService.account.get();
      if (user.email.isEmpty) {
        // Anonymous guest session — orders ke liye kaam ka nahi.
        _cacheUserId(null);
        return null;
      }
      _cacheUserId(user.$id);
      return user.$id;
    } catch (e) {
      _cacheUserId(null);
      return null;
    }
  }

  /// Pehle se Firebase mein logged-in user ke liye Appwrite
  /// session tayyar karo (order / order history se pehle call hota
  /// hai). Pehle restore try karta hai, phir Remember Me se save
  /// hue credentials se dobara sign-in karta hai. Kuch na mile to
  /// null — caller saaf message dikha kar order rok deta hai.
  static Future<String?> ensureSessionForCurrentUser({
    required String? firebaseEmail,
  }) async {
    final restored = await restoreSession();
    if (restored != null) return restored;

    final saved = CredentialsStorage.getSaved();
    if (saved != null) {
      final email = saved['email'] ?? '';
      final password = saved['password'] ?? '';
      // Save hue credentials kisi aur user ke hon to unse Appwrite
      // session bana kar ghalat user ke naam par order kabhi na bane.
      if (email.isNotEmpty &&
          password.isNotEmpty &&
          (firebaseEmail == null || email == firebaseEmail)) {
        final ok = await signInWithEmail(
          email: email,
          password: password,
        );
        if (ok) return currentUserId;
      }
    }

    if (firebaseEmail == null || firebaseEmail.isEmpty) return null;

    // FIX 21: recovery se badla hua Appwrite password (Firebase se
    // alag ho gaya ho) — is se bhi session banao, warna har login
    // par order ruk jayega.
    final appwritePw = _readAppwritePassword();
    if (appwritePw != null && appwritePw.isNotEmpty) {
      final ok = await signInWithEmail(
        email: firebaseEmail,
        password: appwritePw,
      );
      if (ok) return currentUserId;
    }

    // FIX 21: Google user ka is device par save hua random password
    // (recovery ke baad bhi yehi kaam aata hai). Recovery email
    // yahan se NAHI bhejta — login par pehle hi bhej di gayi hogi.
    if (await _trySavedGooglePassword(firebaseEmail)) {
      return currentUserId;
    }

    return null;
  }

  // ─────────────────────────────────────────────────────────────
  // EMAIL / PASSWORD — Firebase login/signup ke saath
  // ─────────────────────────────────────────────────────────────
  /// Firebase email login ke baad call karo. Pehle current session
  /// (aam taur par anonymous guest session) delete karta hai, phir
  /// email session banata hai. Purane Firebase user ka Appwrite
  /// account na bana ho to account bana kar phir session banata hai.
  /// Kabhi throw NAHI karta — na ban sake to false.
  ///
  /// FIX 30 (auto-heal): user ne abhi Firebase mein typed password
  /// se login kiya hai. Typed password se Appwrite session na bane
  /// lekin save hue password se ban jaye to Appwrite password ko
  /// typed password par update kar diya jata hai (session maujood
  /// hai to updatePassword chalta hai) — taaki dono phir sync ho
  /// jayein aur agli dafa typed password se hi session bane.
  /// Ye Firebase password reset ke baad wala masla theek karta hai.
  ///
  /// `allowRecoveryEmail` sirf LOGIN ke waqt true karo: typed +
  /// save hue dono passwords fail hon aur account pehle se bana ho
  /// (409) to recovery email bhej di jati hai, aur
  /// `lastRecoveryEmailSent` true ho jata hai taaki AuthController
  /// user ko bata sake. Order-time calls (ensureSession) se ye
  /// hamesha false rehta hai — warna har order try par email jayegi.
  static Future<bool> signInWithEmail({
    required String email,
    required String password,
    bool allowRecoveryEmail = false,
  }) async {
    _lastRecoveryEmailSent = false;
    try {
      await AppwriteService.ensureReady();

      try {
        final session = await _createEmailSession(
          email: email,
          password: password,
        );
        _cacheUserId(session.userId);
        debugPrint('✅ Appwrite session ban gaya: ${session.userId}');
        return true;
      } on AppwriteException catch (e) {
        // FIX 28: session-active 401 ka matlab account nahi bana
        // hua — matlab purana session ab bhi active hai. Is par
        // account banane ki koshish bekaar hai (wo bhi 401 dega),
        // is liye seedha fail karo — _createEmailSession ek dafa
        // retry kar chuka hai.
        if (_isSessionActiveError(e)) {
          debugPrint(
            '❌ Appwrite session nahi bana: purana session active '
            'hai (${e.code} ${e.message})',
          );
        } else if (e.code == 401) {
          // FIX 21: pehle recovery se badla hua Appwrite password
          // try karo — Firebase password se alag ho gaya ho to
          // session isi se banega (account banane ki zaroorat nahi).
          final savedAppwritePw = _readAppwritePassword();
          if (savedAppwritePw != null &&
              savedAppwritePw.isNotEmpty &&
              savedAppwritePw != password) {
            try {
              final retrySession = await _createEmailSession(
                email: email,
                password: savedAppwritePw,
              );
              _cacheUserId(retrySession.userId);
              debugPrint(
                '✅ Appwrite session (saved password) ban gaya',
              );
              // FIX 30 (auto-heal): Appwrite password ko typed
              // (Firebase) password par update kar do — dobara ye
              // masla na aaye. Best-effort hai.
              await _healAppwritePassword(
                newPassword: password,
                oldPassword: savedAppwritePw,
              );
              return true;
            } on AppwriteException catch (_) {
              // Neeche Google wala save hua password try karo.
            }
          }
          // FIX 30: Google login se save hua random password bhi
          // try karo (user ne pehle Google se login kiya ho, ab
          // email se kar raha ho — email wahi hai). Session bane
          // to typed password par heal kar do.
          final savedGooglePw = _readGooglePassword();
          if (savedGooglePw != null &&
              savedGooglePw.isNotEmpty &&
              savedGooglePw != password &&
              savedGooglePw != savedAppwritePw) {
            try {
              final googleSession = await _createEmailSession(
                email: email,
                password: savedGooglePw,
              );
              _cacheUserId(googleSession.userId);
              debugPrint(
                '✅ Appwrite session (Google saved password) '
                'ban gaya',
              );
              await _healAppwritePassword(
                newPassword: password,
                oldPassword: savedGooglePw,
              );
              return true;
            } on AppwriteException catch (_) {
              // Neeche account banane ki koshish karo.
            }
          }
          // Ghalat password NAHI — aksar matlab ye hai ke is user ka
          // Appwrite account abhi tak bana hi nahi (purana Firebase
          // user). Account banao, phir session banao.
          try {
            await _dropCurrentSession();
            await AppwriteService.account.create(
              userId: ID.unique(),
              email: email,
              password: password,
            );
            final session = await _createEmailSession(
              email: email,
              password: password,
            );
            _cacheUserId(session.userId);
            debugPrint(
              '✅ Appwrite account + session ban gaya: '
              '${session.userId}',
            );
            return true;
          } on AppwriteException catch (e2) {
            debugPrint(
              '❌ Appwrite account nahi ban saka: '
              '${e2.code} ${e2.message}',
            );
            if (e2.code == 409 && allowRecoveryEmail) {
              // FIX 30: typed + save hue dono passwords fail, aur
              // account pehle se bana hua hai — password is device
              // par maloom nahi. Login ke waqt hi recovery email
              // bhej do (order-time calls se NAHI).
              _lastRecoveryEmailSent =
                  await sendRecoveryEmail(email);
            }
          }
        } else {
          debugPrint(
            '❌ Appwrite session nahi bana: ${e.code} ${e.message}',
          );
        }
      }
    } catch (e) {
      debugPrint('❌ Appwrite sign-in error: $e');
    }

    // Session na bana to guest browsing waisi hi rahe — products
    // dekhna band na ho.
    await _ensureAnonymousSession();
    return false;
  }

  /// FIX 30 (auto-heal): Appwrite password ko Firebase (typed)
  /// password par update karo — sirf tab jab session maujood ho
  /// (is liye isay sirf session banne ke baad call karo).
  /// Best-effort hai: fail ho to kuch nahi bigarta (session waisa
  /// hi chalta hai, agli login par save hua password phir try
  /// hoga). Kabhi throw NAHI karta.
  static Future<void> _healAppwritePassword({
    required String newPassword,
    required String oldPassword,
  }) async {
    if (newPassword.isEmpty || newPassword == oldPassword) return;
    try {
      await AppwriteService.account.updatePassword(
        password: newPassword,
        oldPassword: oldPassword,
      );
      // Save hue passwords bhi naye par — warna agli dafa session
      // purane password se banega.
      _afterPasswordChanged(newPassword);
      debugPrint(
        '✅ Appwrite password Firebase se sync ho gaya (auto-heal)',
      );
    } catch (e) {
      debugPrint('⚠️ Appwrite auto-heal nahi ho saka: $e');
    }
  }

  /// Firebase signup ke baad call karo — sirf Appwrite account
  /// banata hai, session NAHI (user foran baad login karta hai to
  /// wahan session banta hai). Account pehle se ho (409) to theek
  /// hai. Kabhi throw NAHI karta.
  static Future<bool> createAccount({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      await AppwriteService.ensureReady();
      // FIX 28: account banate waqt bhi active session (startup par
      // bana anonymous session) Appwrite ko 401 "session is active"
      // de sakta hai — pehle current session pakka delete karo.
      // Signup ke baad login par waise bhi naya session banta hai.
      await _dropCurrentSession();
      await AppwriteService.account.create(
        userId: ID.unique(),
        email: email,
        password: password,
        name: name ?? '',
      );
      debugPrint('✅ Appwrite account ban gaya: $email');
      return true;
    } on AppwriteException catch (e) {
      if (e.code == 409) return true; // account pehle se maujood hai
      debugPrint(
        '❌ Appwrite account nahi bana: ${e.code} ${e.message}',
      );
      // Guest browsing ke liye anonymous session wapas banao.
      await _ensureAnonymousSession();
      return false;
    } catch (e) {
      debugPrint('❌ Appwrite create-account error: $e');
      await _ensureAnonymousSession();
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────
  // CHANGE PASSWORD — Fix 18 (muse branch)
  // ─────────────────────────────────────────────────────────────
  /// Dono passwords ko ek saath sync rakhne ke liye (Change Password
  /// screen se call hota hai). Sirf Appwrite wala hissa badalta hai —
  /// Firebase wala hissa AuthController.changePassword mein hai.
  ///
  /// Tarteeb:
  /// 1) Purana password mile (user ne diya ho, Remember Me se save
  ///    ho, ya Google wale random password se) to updatePassword
  ///    purane ke saath — ye sab se pakka rasta hai.
  /// 2) Purana na mile to bina purane ke try karo — OAuth se bane
  ///    Appwrite accounts ke liye purana password optional hota hai.
  /// 3) Server phir bhi purana mange (email/password wale accounts
  ///    ke liye Appwrite purana password mangta hai) to
  ///    `needsOldPassword` return karo — caller user se purana
  ///    password ek dafa mang kar dobara try karta hai. Kabhi throw
  ///    NAHI karta.
  ///
  /// NOTE: jis user ko purana Appwrite password bilkul yaad na ho,
  /// us ke liye FIX 21 recovery flow hai — sendRecoveryEmail se
  /// email jati hai, link se app khulti hai aur completeRecovery
  /// se naya password lagta hai (hosted reset page ki zaroorat
  /// nahi, deep link hi kaafi hai). Admin Appwrite console
  /// (Auth -> Users) se bhi password reset kar sakta hai.
  static Future<AppwritePasswordChange> changePassword({
    required String newPassword,
    String? oldPassword,
  }) async {
    try {
      await AppwriteService.ensureReady();

      final savedOld = oldPassword?.trim().isNotEmpty == true
          ? oldPassword!.trim()
          : _savedOldPassword();

      if (savedOld != null && savedOld.isNotEmpty) {
        try {
          await AppwriteService.account.updatePassword(
            password: newPassword,
            oldPassword: savedOld,
          );
          _afterPasswordChanged(newPassword);
          return AppwritePasswordChange.changed;
        } on AppwriteException catch (e) {
          if (e.code == 401) {
            return AppwritePasswordChange.noSession;
          }
          // Ghalat purana password ya server ne mana kiya — neeche
          // bina purane ke bhi try karo, phir caller ko batao.
          debugPrint(
            '⚠️ Appwrite password (purane ke saath) nahi badla: '
            '${e.code} ${e.message}',
          );
        }
      }

      try {
        await AppwriteService.account.updatePassword(
          password: newPassword,
        );
        _afterPasswordChanged(newPassword);
        return AppwritePasswordChange.changed;
      } on AppwriteException catch (e) {
        if (e.code == 401) {
          return AppwritePasswordChange.noSession;
        }
        debugPrint(
          '❌ Appwrite password nahi badla: ${e.code} ${e.message}',
        );
        return AppwritePasswordChange.needsOldPassword;
      }
    } catch (e) {
      debugPrint('❌ Appwrite change-password error: $e');
      return AppwritePasswordChange.failed;
    }
  }

  /// Password badalne ke baad save hue purane passwords ko naye par
  /// update karo, warna agli dafa session purane password se banega:
  /// Google wale random password ko naya password bana do, aur
  /// Remember Me wale ko AuthController update karta hai.
  static void _afterPasswordChanged(String newPassword) {
    // FIX 21: recovery wala fallback bhi naye password par, warna
    // agli login par purana Appwrite password try hoga.
    _saveAppwritePassword(newPassword);
    if (_readGooglePassword() != null) {
      _saveGooglePassword(newPassword);
    }
  }

  /// Purana Appwrite password kahan se mile: Remember Me se save hua
  /// Firebase password (dono sync hon to yehi purana Appwrite
  /// password hai), ya Google wale ka device par save hua random
  /// password. Kuch na mile to null.
  static String? _savedOldPassword() {
    final saved = CredentialsStorage.getSaved();
    if (saved != null) {
      final pw = saved['password'] ?? '';
      if (pw.isNotEmpty) return pw;
    }
    return _readGooglePassword();
  }

  // ─────────────────────────────────────────────────────────────
  // GOOGLE — pehle NATIVE ID-token session (Dec 2026), phir
  // browser OAuth2 (Fix 30), phir purana random-password flow
  // FALLBACK ke tor par (muse branch)
  // ─────────────────────────────────────────────────────────────

  /// NATIVE Google sign-in (Dec 2026) — browser OAuth ka behtareen
  /// badal. Firebase Google sign-in se mila fresh ID token seedha
  /// Appwrite ko bhejo: POST /v1/account/sessions/id-token — aik
  /// request mein session, na browser, na redirect, na secret, na
  /// callback URL. Purana user email-match se apne EXISTING
  /// account mein aata hai (naya account nahi banta).
  ///
  /// SDK 24.2.0 mein `createIdTokenSession` nahi hai (wo 27.1.0
  /// mein aaya) — is liye seedha REST call hai, Fix 34 wala
  /// `Client.call` pattern (transport wahi SDK ka, session cookie
  /// khud save hoti hai). SDK upgrade karne par is helper ko
  /// `account.createIdTokenSession(provider: IdTokenProvider.google,
  /// idToken: ...)` se badla ja sakta hai.
  ///
  /// Zaroori: pehle current (anonymous) session pakka delete karo
  /// (Fix 28) — warna Appwrite Google identity ko anonymous user
  /// se attach kar deta hai (native sign-in session convert karta
  /// hai) aur purana email-matched account nahi milta.
  ///
  /// Nonce: install hue google_sign_in (v6) mein nonce API nahi
  /// hai — Android par nonce ke baghair chalta hai (Appwrite
  /// thread ke mutabiq). iOS par agar "Nonce required" (401) aaye
  /// to google_sign_in v7 (initialize with nonce) ki zaroorat
  /// hogi — tab dobara dekha jayega.
  ///
  /// `true` = native session ban gaya + email match hua. `false` =
  /// native nahi ho saka — caller browser OAuth fallback chalata
  /// hai. Kabhi throw NAHI karta. Token kabhi log NAHI karta.
  static Future<bool> _tryNativeGoogleSession({
    required String email,
    required String idToken,
  }) async {
    if (idToken.isEmpty) return false;
    try {
      await AppwriteService.ensureReady();
      // FIX 28 helper: pehle current session pakka delete + verify.
      await _dropCurrentSession();
      await AppwriteService.client.call(
        HttpMethod.post,
        path: '/account/sessions/id-token',
        params: {
          'provider': 'google',
          'idToken': idToken,
        },
        headers: {'content-type': 'application/json'},
      );
      // Session bana ya nahi — account.get() se verify karo.
      final user = await AppwriteService.account.get();
      if (user.email.isEmpty) {
        debugPrint(
          '⚠️ Appwrite native: session bana lekin email khali hai',
        );
        await _dropCurrentSession();
        await _ensureAnonymousSession();
        return false;
      }
      if (user.email.toLowerCase() != email.toLowerCase()) {
        // Ghalat user ka session — safety: use khatam karo, taaki
        // is user ke naam par order na bane.
        debugPrint(
          '⚠️ Appwrite native: email match nahi hua (${user.email})',
        );
        await _dropCurrentSession();
        await _ensureAnonymousSession();
        return false;
      }
      _cacheUserId(user.$id);
      debugPrint(
        '✅ Google Appwrite session ban gaya (native ID token): '
        '${user.$id}',
      );
      return true;
    } on AppwriteException catch (e) {
      // 401 user_oauth2_token_invalid (audience/nonce/expired),
      // 412 project_provider_disabled (native off / ID list mein
      // nahi), network — sab par caller fallback chalata hai.
      debugPrint(
        '⚠️ Appwrite native ID-token session nahi bana: '
        '${e.code} ${e.type} ${e.message}',
      );
      await _ensureAnonymousSession();
      return false;
    } catch (e) {
      debugPrint(
        '⚠️ Appwrite native ID-token session error: $e',
      );
      await _ensureAnonymousSession();
      return false;
    }
  }

  /// GOOGLE OAUTH2 (Fix 30) — password ka chakkar hi khatam.
  ///
  /// Appwrite ka Google OAuth2 flow (browser mein Google account
  /// chuno) session banata hai — koi random password save nahi
  /// karna, koi recovery email nahi, reinstall / naya phone par
  /// bhi chalta hai. Appwrite OAuth mein user ko usi email se
  /// pehchanta hai, is liye purana account aur uski history waisi
  /// hi rehti hai (naya account nahi banta).
  ///
  /// Steps:
  /// 1) Pehle current session (aam taur par anonymous) pakka
  ///    delete + verify karo (Fix 28 helper) — warna naya OAuth
  ///    session anonymous account se attach ho jata hai (SDK docs),
  ///    ya 401 "session is active" aata hai.
  /// 2) `createOAuth2Session(provider: google, success/failure
  ///    URLs)` — SDK browser kholta hai, Google se login hota hai,
  ///    phir Appwrite success URL par wapas aata hai (key+secret
  ///    ke saath) aur SDK cookie jar mein session save kar leta
  ///    hai. `await` karna zaroori hai — Future complete hone se
  ///    pehle session tayyar nahi hota.
  /// 3) `account.get()` se verify karo ke session bana aur email
  ///    wahi hai jo Firebase Google login ki hai — ghalat user ke
  ///    naam par order kabhi na bane.
  ///
  /// `true` = OAuth session ban gaya. `false` = OAuth nahi ho saka
  /// (user ne browser mein cancel kiya, network, ya Google
  /// provider Appwrite console mein enable nahi) — caller purana
  /// random-password flow fallback ke tor par chalata hai. Web par
  /// OAuth nahi aazmaya jata (custom scheme sirf mobile par
  /// chalta hai) — seedha fallback. Kabhi throw NAHI karta.
  ///
  /// CONSOLE STEP (Aadi ke liye, zaroori — warna OAuth hamesha
  /// fail hoga aur fallback chalta rahega):
  /// 1) Google Cloud Console → OAuth client (Web application) →
  ///    Authorized redirect URI ye dalni hai:
  ///    https://fra.cloud.appwrite.io/v1/account/sessions/oauth2/callback/google/6a14bcf800093850cd34
  ///    (Appwrite console mein Google provider kholne par yehi URI
  ///    dikhti hai — wahan se copy kar lein).
  /// 2) Appwrite console → Auth → Settings → OAuth2 Providers →
  ///    Google → ON, aur Google wali client ID + secret dal kar
  ///    Update karein.
  static Future<bool> _tryOAuthGoogleSession({
    required String email,
  }) async {
    // Web par custom-scheme OAuth nahi chalta — seedha fallback.
    if (kIsWeb) return false;
    try {
      await AppwriteService.ensureReady();
      // FIX 28 helper: pehle current session pakka delete + verify.
      await _dropCurrentSession();
      await AppwriteService.account.createOAuth2Session(
        provider: OAuthProvider.google,
        success: oauthSuccessUrl,
        failure: oauthFailureUrl,
      );
      // Session bana ya nahi — account.get() se verify karo.
      final user = await AppwriteService.account.get();
      if (user.email.isEmpty) {
        debugPrint(
          '⚠️ Appwrite OAuth: session bana lekin email khali hai',
        );
        await _dropCurrentSession();
        await _ensureAnonymousSession();
        return false;
      }
      if (user.email.toLowerCase() != email.toLowerCase()) {
        // Ghalat user ka session — safety: use khatam karo, taaki
        // is user ke naam par order na bane.
        debugPrint(
          '⚠️ Appwrite OAuth: email match nahi hua (${user.email})',
        );
        await _dropCurrentSession();
        await _ensureAnonymousSession();
        return false;
      }
      _cacheUserId(user.$id);
      debugPrint('✅ Appwrite OAuth session ban gaya: ${user.$id}');
      return true;
    } catch (e) {
      // Cancel, network, ya provider console mein enable nahi —
      // caller fallback chalata hai.
      debugPrint('⚠️ Appwrite OAuth nahi ho saka: $e');
      await _ensureAnonymousSession();
      return false;
    }
  }

  /// Firebase Google login ke baad call karo. Tarteeb:
  /// 0) PEHLE NATIVE ID-token session (Dec 2026) — Firebase se
  ///    mila fresh ID token seedha Appwrite ko; no browser, no
  ///    redirect, no secret, no mail. `idToken` na mile to skip.
  /// 1) FALLBACK: browser OAuth2 session (Fix 30).
  /// 2) FALLBACK: is device par pehle save kiya gaya random
  ///    password (purana flow — delete nahi hua).
  /// 3) FALLBACK: naya random password se Appwrite account + session.
  /// 4) FALLBACK: account pehle se bana ho (409) to recovery email.
  /// Kabhi throw NAHI karta.
  static Future<GoogleAppwriteResult> signInWithGoogle({
    required String email,
    String? name,
    String? idToken,
  }) async {
    if (email.isEmpty) return GoogleAppwriteResult.failed;
    try {
      await AppwriteService.ensureReady();

      // NATIVE (Dec 2026), step 0: Firebase Google sign-in se
      // mila fresh ID token — browser khole baghair session.
      if (idToken != null && idToken.isNotEmpty) {
        if (await _tryNativeGoogleSession(
          email: email,
          idToken: idToken,
        )) {
          return GoogleAppwriteResult.sessionOk;
        }
      }

      // FIX 30, step 1: browser OAuth2 — password ki zaroorat hi nahi.
      if (await _tryOAuthGoogleSession(email: email)) {
        return GoogleAppwriteResult.sessionOk;
      }

      // FALLBACK 2) Is device par pehle save kiya gaya random password.
      if (await _trySavedGooglePassword(email)) {
        return GoogleAppwriteResult.sessionOk;
      }

      // FALLBACK 3) Naya random password se Appwrite account + session.
      // FIX 33: pehle wala code create aur session dono ko ek hi
      // try/catch mein pakarta tha, is liye 400 aane par pata hi
      // nahi chalta tha ke create fail hua ya session. Asal wajah
      // (live test + Appwrite issue #11908): OAuth se bana hua
      // account pehle se maujood ho to account.create 409 ki
      // bajaye generic 400 "There was an error processing your
      // request" deta hai (account enumeration rokne ke liye).
      // UPDATE (Fix 33 — delete ke baad bhi 400 aaya, is liye ye
      // theory poori nahi): Appwrite ke apne threads ke mutabiq
      // user delete karne par uski OAuth identity foran delete
      // nahi hoti — background mein delete hoti hai, waqt ki
      // guarantee nahi ("invisible user") — aur jab tak identity
      // maujood hai, account.create generic 400 deta hai, chahe
      // user Users list mein nazar na aaye. Is liye 400 ka matlab
      // sirf "account maujood hai" nahi — `type` dekho (neeche
      // log mein): `general_bad_request` = identity/account
      // maujood, `user_password_policy_violation` /
      // `password_pwned` = password policy, `general_argument_invalid`
      // = ghalat input. Naam kabhi khaali nahi bhejo (khaali naam
      // bhi 400 de sakta hai) — displayName na ho to email ka
      // pehla hissa naam hai. Create aur session alag-alag pakdo,
      // taaki agli dafa log se foran pata chale ke kaun sa call
      // fail hua.
      var password = _randomPassword();
      final effectiveName = (name == null || name.trim().isEmpty)
          ? email.split('@').first
          : name.trim();
      // FIX 28: account banane se pehle current session (logout
      // ke baad bana anonymous session, ya purana email session)
      // pakka delete karo — warna Appwrite 401 "Creation of a
      // session is prohibited when a session is active" deta hai.
      await _dropCurrentSession();

      // -- Pehle account banao --
      var created = false;
      try {
        await AppwriteService.account.create(
          userId: ID.unique(),
          email: email,
          password: password,
          name: effectiveName,
        );
        created = true;
      } on AppwriteException catch (createError) {
        debugPrint(
          '❌ Google Appwrite account nahi bana (create): '
          // FIX 33: `type` bhi log karo — code+message har 400
          // par aik jaise hote hain. `general_bad_request` =
          // OAuth identity/account maujood (delete ke baad bhi
          // identity reh sakti hai), `user_password_policy_violation`
          // / `password_pwned` = password policy, `general_argument_invalid`
          // = ghalat input. Type ke baghair asal wajah ka pata
          // hi nahi chalta.
          '${createError.code} ${createError.type} '
          '${createError.message}',
        );
        if (createError.code == 409) {
          // FIX 21: account pehle se bana hua hai (doosra phone /
          // dobara install) aur is device par password save nahi —
          // khud-ba-khud recovery email bhej do. User email wale
          // link se app mein naya password lagayega, purana account
          // aur uski history waisi hi rahegi. Account delete MAT
          // karo, naya account MAT banao.
          final sent = await sendRecoveryEmail(email);
          return sent
              ? GoogleAppwriteResult.recoverySent
              : GoogleAppwriteResult.failed;
        }
        if (createError.code == 400) {
          // FIX 33: dobara koshish mein NAYA password banao —
          // pehle wali koshish aur retry mein WAHI password tha,
          // is liye agar 400 password policy ki wajah se aaya ho
          // to retry ka koi faida hi nahi tha. Naya password
          // `_randomPassword` se aata hai jo har character class
          // ki guarantee deta hai. Naam bhi nahi bhejte (email
          // wale kamyab raste ki tarah). Retry kamyab ho to aage
          // session aur save isi naye password se honge — is liye
          // `password` ko update kar do.
          final retryPassword = _randomPassword();
          try {
            await AppwriteService.account.create(
              userId: ID.unique(),
              email: email,
              password: retryPassword,
            );
            created = true;
            password = retryPassword;
          } on AppwriteException catch (retryError) {
            debugPrint(
              '❌ Google Appwrite account dobara nahi bana '
              '(create, bina naam, naya password): '
              '${retryError.code} ${retryError.type} '
              '${retryError.message}',
            );
            if (retryError.code == 409) {
              final sent = await sendRecoveryEmail(email);
              return sent
                  ? GoogleAppwriteResult.recoverySent
                  : GoogleAppwriteResult.failed;
            }
            // Neeche session probe + recovery (400 = account
            // pehle se maujood ho sakta hai, OAuth wala case).
          }
        }
      }

      if (!created) {
        // Create nahi hua — ho sakta hai account asal mein ban
        // gaya ho lekin response na mila ho (network), ya account
        // pehle se maujood ho (409 ya OAuth-wala generic 400).
        // Pehle naye password se session try karo; na bane to
        // recovery email — dead-end `failed` kabhi nahi.
        if (await _trySessionWithPassword(email, password)) {
          _saveGooglePassword(password);
          debugPrint(
            '✅ Google user ka Appwrite session ban gaya '
            '(create fail ke baad session probe se)',
          );
          return GoogleAppwriteResult.sessionOk;
        }
        final sent = await sendRecoveryEmail(email);
        return sent
            ? GoogleAppwriteResult.recoverySent
            : GoogleAppwriteResult.failed;
      }

      // -- Account ban gaya — session banao --
      _saveGooglePassword(password);
      try {
        final session = await _createEmailSession(
          email: email,
          password: password,
        );
        _cacheUserId(session.userId);
        debugPrint('✅ Google user ka Appwrite session ban gaya');
        return GoogleAppwriteResult.sessionOk;
      } on AppwriteException catch (sessionError) {
        debugPrint(
          '❌ Google Appwrite session nahi bana '
          '(session, create ke baad): ${sessionError.code} '
          '${sessionError.message}',
        );
        // Transient ho sakta hai — ek dafa dobara try karo.
        if (await _trySessionWithPassword(email, password)) {
          debugPrint(
            '✅ Google user ka Appwrite session ban gaya '
            '(dobara try par)',
          );
          return GoogleAppwriteResult.sessionOk;
        }
      }
    } catch (e) {
      debugPrint('❌ Appwrite Google sign-in error: $e');
    }
    await _ensureAnonymousSession();
    return GoogleAppwriteResult.failed;
  }

  /// Sirf is device par save hue Google password se session banao
  /// (recovery email NAHI bhejta) — signInWithGoogle aur
  /// ensureSessionForCurrentUser dono isi ko call karte hain.
  static Future<bool> _trySavedGooglePassword(String email) async {
    final savedPassword = _readGooglePassword();
    if (savedPassword == null) return false;
    try {
      await AppwriteService.ensureReady();
      // FIX 28: _createEmailSession pehle current session pakka
      // delete + verify karta hai, aur session-active 401 par ek
      // dafa retry karta hai — pehle yahan sirf delete hota tha,
      // verify nahi, to delete fail ho to session ban hi nahi pata
      // tha.
      final session = await _createEmailSession(
        email: email,
        password: savedPassword,
      );
      _cacheUserId(session.userId);
      return true;
    } on AppwriteException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// FIX 32: kisi bhi password se seedha session banao (create ke
  /// baad, ya create fail hone par — ho sakta hai account asal
  /// mein ban gaya ho lekin response na mila ho). Kabhi throw
  /// NAHI karta — caller sirf true/false dekhta hai.
  static Future<bool> _trySessionWithPassword(
    String email,
    String password,
  ) async {
    try {
      final session = await _createEmailSession(
        email: email,
        password: password,
      );
      _cacheUserId(session.userId);
      return true;
    } catch (_) {
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────
  // PASSWORD RECOVERY — Fix 21 (muse branch)
  // ─────────────────────────────────────────────────────────────
  /// Recovery email bhejo. Appwrite user ko email bhejta hai jis
  /// mein link hota hai: recoveryUrl + ?userId=...&secret=...
  /// (expire 1 ghanta). Link https reset page par khulta hai
  /// (Part B, Dec 2026) — user browser mein hi naya password
  /// laga leta hai; page par "Open in app" button se app ki
  /// reset-password screen bhi khul sakti hai (deep link —
  /// AndroidManifest / Info.plist mein scheme registered hai).
  /// Kabhi throw NAHI karta.
  ///
  /// NOTE: ghalat / na-maujood email par bhi Appwrite 201 deta hai
  /// (account enumeration se bachne ke liye) — is liye `true` ka
  /// matlab sirf "request bhej di gayi" hai, email aana user ke
  /// account par depend karta hai.
  static Future<bool> sendRecoveryEmail(String email) async {
    if (email.trim().isEmpty) return false;
    try {
      await AppwriteService.ensureReady();
      await AppwriteService.account.createRecovery(
        email: email.trim(),
        url: recoveryUrl,
      );
      debugPrint('✅ Appwrite recovery email bhej di: $email');
      return true;
    } on AppwriteException catch (e) {
      debugPrint(
        '❌ Appwrite recovery email nahi bheji: '
        '${e.code} ${e.message}',
      );
      return false;
    } catch (e) {
      debugPrint('❌ Appwrite recovery email error: $e');
      return false;
    }
  }

  /// Email wale link se aaye userId + secret se naya password
  /// lagao, naya password save karo, aur foran session banao —
  /// user ko dobara login nahi karna pare.
  ///
  /// - `email` mile (Firebase se logged-in user) to session foran
  ///   ban jata hai; na mile to password badal kar save ho jata hai
  ///   aur agli login / ensureSession par save hue password se
  ///   session ban jata hai.
  /// - Firebase ka password yahan NAHI badalta — wo AuthController
  ///   karta hai (completeAppwriteRecovery), taaki dono sync rahein.
  /// - Link expire (1 ghanta) ya ghalat ho to invalidLink=true —
  ///   caller dobara email bhej sakta hai. Kabhi throw NAHI karta.
  static Future<RecoveryCompletion> completeRecovery({
    required String userId,
    required String secret,
    required String newPassword,
    String? email,
  }) async {
    const invalid = RecoveryCompletion(
      ok: false,
      invalidLink: true,
      firebaseSynced: false,
    );
    if (userId.trim().isEmpty || secret.trim().isEmpty) {
      return invalid;
    }
    try {
      await AppwriteService.ensureReady();
      await AppwriteService.account.updateRecovery(
        userId: userId.trim(),
        secret: secret.trim(),
        password: newPassword,
      );
    } on AppwriteException catch (e) {
      debugPrint(
        '❌ Appwrite recovery mukammal nahi hui: '
        '${e.code} ${e.message}',
      );
      return invalid;
    } catch (e) {
      debugPrint('❌ Appwrite recovery error: $e');
      return const RecoveryCompletion(
        ok: false,
        invalidLink: false,
        firebaseSynced: false,
      );
    }

    // Password badal gaya — naya password save karo taaki agli
    // dafa session isi se bane (Google wala random bhi, agar ho).
    _saveAppwritePassword(newPassword);
    if (_readGooglePassword() != null) {
      _saveGooglePassword(newPassword);
    }

    // Foran session banao (email maloom ho to) — user ko dobara
    // login nahi karna pare.
    if (email != null && email.trim().isNotEmpty) {
      try {
        // FIX 28: pehle current session pakka delete + verify, aur
        // session-active 401 par ek dafa retry — warna purana
        // session active ho to naya session nahi ban pata.
        final session = await _createEmailSession(
          email: email.trim(),
          password: newPassword,
        );
        _cacheUserId(session.userId);
        debugPrint('✅ Recovery ke baad Appwrite session ban gaya');
      } catch (e) {
        // Password badal gaya hai aur save bhi ho gaya — session
        // agli login / ensureSession par save hue password se ban
        // jayega, is liye ok hi return karo.
        debugPrint(
          '⚠️ Recovery ke baad session foran nahi bana: $e',
        );
      }
    }

    return const RecoveryCompletion(
      ok: true,
      invalidLink: false,
      firebaseSynced: false,
    );
  }

  // ─────────────────────────────────────────────────────────────
  // SIGN OUT / DELETE ACCOUNT
  // ─────────────────────────────────────────────────────────────
  /// Firebase logout ke saath call karo: Appwrite session delete,
  /// cache saaf, aur guest browsing ke liye anonymous session
  /// wapas banao — taaki isi phone par agla user pehle user ke
  /// Appwrite session se uske orders na dekh sake.
  static Future<void> signOut() async {
    try {
      await AppwriteService.ensureReady();
      // FIX 28: _dropCurrentSession ab verify karta hai — delete
      // fail ho to log mein likho, taaki agla login samajh sake
      // ke purana session ab bhi active ho sakta hai (agla login
      // dobara drop karke retry karta hai).
      final dropped = await _dropCurrentSession();
      if (!dropped) {
        debugPrint(
          '⚠️ Appwrite logout: purana session delete nahi hua — '
          'agla login dobara try karega',
        );
      }
    } catch (_) {}
    _cacheUserId(null);
    await _ensureAnonymousSession();
  }

  /// FIX 37 (muse branch): account delete par Appwrite USER record
  /// bhi server-side delete karo — Appwrite Function se
  /// (functions/delete-appwrite-user, Node.js). Client SDK ke
  /// Account mein `delete()` hai hi nahi (appwrite 24.2.0), is
  /// liye Function ke baghair user record reh jata hai aur dobara
  /// usi Google ID se register par 400 general_bad_request aata
  /// hai (lingering OAuth identity).
  ///
  /// Function sirf caller ko delete karti hai: woh
  /// `x-appwrite-user-id` header se pehchanti hai, body se userId
  /// kabhi nahi leti. Is liye call ke liye session ZINDA hona
  /// chahiye — is method ko `deleteAccount()` (session delete)
  /// se PEHLE call karo (AuthController.deleteAccount dekhein).
  ///
  /// Best-effort: `false` = Function fail hui ya abhi setup nahi
  /// hui (Function ID abhi placeholder hai) — caller phir bhi
  /// Firebase + session delete kare, user phansna nahi chahiye.
  /// LEKIN is surat mein "all data deleted" POORA sach nahi hota:
  /// Appwrite user record reh jata hai.
  static Future<bool> deleteUserRecordViaFunction() async {
    const functionId = AppwriteConstants.deleteAccountFunctionId;
    if (functionId.isEmpty ||
        functionId == 'REPLACE_WITH_FUNCTION_ID') {
      debugPrint(
        '⚠️ FIX 37: delete-appwrite-user Function ID abhi set nahi '
        '— console steps pending, Appwrite user record delete nahi hoga.',
      );
      return false;
    }
    try {
      await AppwriteService.ensureReady();
      // Synchronous execution (default): responseBody tabhi milta hai.
      final execution =
          await AppwriteService.functions.createExecution(
        functionId: functionId,
      );
      if (execution.responseStatusCode != 200) {
        debugPrint(
          '⚠️ FIX 37: Function HTTP ${execution.responseStatusCode} '
          '(status: ${execution.status}) — Appwrite user record '
          'delete nahi hua.',
        );
        return false;
      }
      try {
        final body = jsonDecode(execution.responseBody)
            as Map<String, dynamic>;
        if (body['ok'] == true) {
          debugPrint(
            '✅ FIX 37: Appwrite user record deleted via Function',
          );
          return true;
        }
        debugPrint(
          '⚠️ FIX 37: Function ne ok=false diya: ${body['error']}',
        );
        return false;
      } on FormatException {
        debugPrint(
          '⚠️ FIX 37: Function response parse nahi hua: '
          '${execution.responseBody}',
        );
        return false;
      }
    } catch (e) {
      debugPrint('⚠️ FIX 37: Function call fail: $e');
      return false;
    }
  }

  /// Account delete karne par call karo (orders delete karne KE
  /// BAAD — delete ke liye session chahiye hota hai). Best-effort:
  /// na ho sake to bhi Firebase account delete hone se nahi rukta.
  ///
  /// NOTE (analyze fix): client SDK ke Account mein `delete()`
  /// method hai hi nahi (appwrite 24.2.0) — Appwrite user account
  /// sirf server-side Users API ya Appwrite console (Auth -> Users)
  /// se delete hota hai. Is liye yahan sirf session delete karte
  /// hain; Firebase account AuthController mein delete hota hai.
  /// Appwrite USER record FIX 37 ki Function
  /// (deleteUserRecordViaFunction) se delete hota hai — is method
  /// se PEHLE call hoti hai; yahan sirf session khatam hota hai.
  static Future<void> deleteAccount() async {
    try {
      await AppwriteService.ensureReady();
      await AppwriteService.account.deleteSession(
        sessionId: 'current',
      );
    } catch (e) {
      debugPrint('⚠️ Appwrite session delete nahi hua: $e');
    }
    _cacheUserId(null);
    _box.remove(_keyGooglePassword);
  }

  // ─────────────────────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────────────────────
  /// Current session (aam taur par anonymous, ya logout ke baad
  /// bacha hua purana email session) pakka delete karo, aur VERIFY
  /// karo ke delete hua — pehle delete ka error silently ignore ho
  /// jata tha, to delete fail ho (network) to session active rehta
  /// tha aur naya session banate waqt Appwrite 401 "Creation of a
  /// session is prohibited when a session is active" deta tha
  /// (Fix 28 — user A logout → user B Google login wala case).
  ///
  /// `true` = ab koi session active nahi (ya pehle se nahi tha).
  /// `false` = 2 retry ke baad bhi session active hai — caller
  /// dobara try kare ya user ko bataye.
  ///
  /// NOTE: session delete karna sirf session khatm karta hai —
  /// account, orders ya koi data delete NAHI hota.
  static Future<bool> _dropCurrentSession() async {
    try {
      await AppwriteService.account.deleteSession(
        sessionId: 'current',
      );
    } catch (_) {
      // Session pehle se nahi tha, ya delete fail — neeche verify
      // karte hain ke asal mein koi session bacha to nahi.
    }
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        await AppwriteService.account.getSession(
          sessionId: 'current',
        );
      } catch (_) {
        return true; // koi session nahi — theek hai
      }
      // Session ab bhi maujood hai — dobara delete karo.
      try {
        await AppwriteService.account.deleteSession(
          sessionId: 'current',
        );
      } catch (_) {}
    }
    try {
      await AppwriteService.account.getSession(
        sessionId: 'current',
      );
      debugPrint(
        '⚠️ Appwrite session delete nahi ho raha '
        '(2 retry ke baad bhi active)',
      );
      return false;
    } catch (_) {
      return true;
    }
  }

  /// Appwrite ka 401 "Creation of a session is prohibited when a
  /// session is active" — matlab purana session ab bhi active hai,
  /// is liye naya session nahi ban sakta. Isko ghalat password ya
  /// na-bane hue account se alag pehchan-na zaroori hai (Fix 28),
  /// warna code bekaar mein account banane ki koshish karta hai.
  static bool _isSessionActiveError(AppwriteException e) {
    if (e.code != 401) return false;
    final message = e.message ?? '';
    return message.toLowerCase().contains('session is active');
  }

  /// Email session banao — pehle current session pakka delete +
  /// verify karo (Fix 28), phir session banao. Agar phir bhi 401
  /// "session is active" aaye to ek dafa dobara drop karke retry
  /// karo. Ghalat password jaisi koi aur AppwriteException waisi hi
  /// throw hoti hai — caller usi se faisla karta hai (401 = pehle
  /// save hua password try karo ya account banao).
  ///
  /// Caller ko pehle `ensureReady()` karna hai. Session na bane to
  /// AppwriteException throw hoti hai, null nahi.
  static Future<Session> _createEmailSession({
    required String email,
    required String password,
  }) async {
    await _dropCurrentSession();
    try {
      return await AppwriteService.account.createEmailPasswordSession(
        email: email,
        password: password,
      );
    } on AppwriteException catch (e) {
      if (_isSessionActiveError(e)) {
        // Delete pehli dafa kamyab nahi hua hoga — ek dafa dobara.
        await _dropCurrentSession();
        return await AppwriteService.account
            .createEmailPasswordSession(
          email: email,
          password: password,
        );
      }
      rethrow;
    }
  }

  /// Agar koi session na ho to anonymous guest session banao —
  /// products dekhne ke liye session chahiye hota hai.
  static Future<void> _ensureAnonymousSession() async {
    try {
      await AppwriteService.account.getSession(sessionId: 'current');
    } catch (_) {
      try {
        await AppwriteService.account.createAnonymousSession();
      } catch (_) {}
    }
  }

  // FIX 33: pehle wala generator 32 random characters banata tha
  // lekin is baat ki guarantee nahi thi ke usmein uppercase,
  // lowercase, digit aur special character — chaaron — hon.
  // Appwrite project mein password-strength policy (Auth >
  // Policies > Passwords) on ho to aisa password 400 par reject
  // ho jata hai. Ab har class se kam-az-kam ek character pakka
  // hai, baaki random, phir shuffle — taaki password hamesha
  // kisi bhi strength policy par poora utre. Sirf length ya
  // charset par bharosa nahi.
  static String _randomPassword() {
    const lower = 'abcdefghijklmnopqrstuvwxyz';
    const upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const digits = '0123456789';
    const special = '!@#%^*';
    const all = lower + upper + digits + special;
    final rand = Random.secure();
    final chars = <String>[
      lower[rand.nextInt(lower.length)],
      upper[rand.nextInt(upper.length)],
      digits[rand.nextInt(digits.length)],
      special[rand.nextInt(special.length)],
    ];
    for (var i = chars.length; i < 32; i++) {
      chars.add(all[rand.nextInt(all.length)]);
    }
    chars.shuffle(rand);
    return chars.join();
  }

  static void _saveGooglePassword(String password) {
    _box.write(_keyGooglePassword, _obfuscate(password));
  }

  static String? _readGooglePassword() {
    final raw = _box.read<String>(_keyGooglePassword);
    if (raw == null || raw.isEmpty) return null;
    final value = _deobfuscate(raw);
    return value.isEmpty ? null : value;
  }

  /// Recovery / Change Password se badla hua Appwrite password
  /// save karo — signInWithEmail / ensureSession mein fallback
  /// ke liye (Fix 21). Google wale password se alag key hai,
  /// taaki dono kabhi mix na hon.
  static void _saveAppwritePassword(String password) {
    _box.write(_keyAppwritePassword, _obfuscate(password));
  }

  static String? _readAppwritePassword() {
    final raw = _box.read<String>(_keyAppwritePassword);
    if (raw == null || raw.isEmpty) return null;
    final value = _deobfuscate(raw);
    return value.isEmpty ? null : value;
  }

  static String _obfuscate(String input) {
    final keyBytes = utf8.encode(_xorKey);
    final inputBytes = utf8.encode(input);
    final result = List<int>.generate(
      inputBytes.length,
      (i) => inputBytes[i] ^ keyBytes[i % keyBytes.length],
    );
    return base64.encode(result);
  }

  static String _deobfuscate(String input) {
    try {
      final keyBytes = utf8.encode(_xorKey);
      final inputBytes = base64.decode(input);
      final result = List<int>.generate(
        inputBytes.length,
        (i) => inputBytes[i] ^ keyBytes[i % keyBytes.length],
      );
      return utf8.decode(result);
    } catch (_) {
      return '';
    }
  }
}
