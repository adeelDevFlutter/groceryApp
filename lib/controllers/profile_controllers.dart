// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:get/get.dart';

// class ProfileController extends GetxController {
//   // Firebase
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // User Data
//   String uid = '';
//   String name = '';
//   String email = '';
//   String phone = '';
//   String avatarUrl = '';

//   // States
//   bool isLoading = false;
//   bool isRefreshing = false;
//   bool hasError = false;
//   String errorMessage = '';

//   // Stats
//   int totalOrders = 0;
//   int totalFavourites = 0;
//   double totalSpent = 0.0;

//   // Preferences
//   bool notificationsEnabled = true;
//   bool darkModeEnabled = false;
//   String selectedLanguage = 'English';

//   @override
//   void onInit() {
//     super.onInit();
//     loadUserData();
//   }

//   Future<void> loadUserData() async {
//   try {
//     print("Loading user data...");

//     final user = FirebaseAuth.instance.currentUser;

//     print("Current User: ${user?.uid}");

//     if (user == null) {
//       print("User is null");
//       return;
//     }

//     final doc = await FirebaseFirestore.instance
//         .collection('users')
//         .doc(user.uid)
//         .get();
//     print("Firebase UID: ${FirebaseAuth.instance.currentUser?.uid}");
//     print("Document exists: ${doc.exists}");
//     print("Document data: ${doc.data()}");

//     if (doc.exists) {
//       final data = doc.data()!;

//       name = data['name'] ?? '';
//       email = data['email'] ?? '';
//       phone = data['phone'] ?? '';

//       update();
//     }
//   } catch (e) {
//     print("Firestore Error: $e");
//   }
// }

//   Future<void> refreshProfile() async {
//     try {
//       isRefreshing = true;
//       update();

//       await loadUserData();
//     } finally {
//       isRefreshing = false;
//       update();
//     }
//   }

//   Future<void> updateProfile({
//     String? name,
//     String? phone,
//     String? avatarUrl,
//   }) async {
//     try {
//       isLoading = true;
//       update();

//       await _firestore
//           .collection('users')
//           .doc(uid)
//           .update({
//         if (name != null) 'name': name,
//         if (phone != null) 'phone': phone,
//         if (avatarUrl != null) 'avatarUrl': avatarUrl,
//       });

//       await loadUserData();

//       Get.snackbar(
//         'Success',
//         'Profile updated successfully',
//       );
//     } catch (e) {
//       Get.snackbar(
//         'Error',
//         e.toString(),
//       );
//     } finally {
//       isLoading = false;
//       update();
//     }
//   }

//   void toggleNotifications(bool value) {
//     notificationsEnabled = value;
//     update();
//   }

//   void toggleDarkMode(bool value) {
//     darkModeEnabled = value;
//     update();
//   }

//   void setLanguage(String language) {
//     selectedLanguage = language;
//     update();
//   }

//   Future<void> logout() async {
//     try {
//       await _auth.signOut();

//       Get.offAllNamed('/login');
//     } catch (e) {
//       Get.snackbar(
//         'Error',
//         e.toString(),
//       );
//     }
//   }

//   bool get isLoggedIn =>
//       _auth.currentUser != null;

//   bool get hasProfile =>
//       name.isNotEmpty || email.isNotEmpty;
// }














import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';

class ProfileController extends GetxController {
  final FirebaseAuth      _auth      = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── USER DATA ─────────────────────────────────────────
  String name      = '';
  String email     = '';
  String phone     = '';
  String avatarUrl = '';

  // ── STATE ─────────────────────────────────────────────
  bool isLoading    = false;
  bool isRefreshing = false;

  // ── PREFS ─────────────────────────────────────────────
  bool   notificationsEnabled = true;
  bool   darkModeEnabled      = false;
  String selectedLanguage     = 'English';

  User?  get _user     => _auth.currentUser;
  bool   get isLoggedIn => _user != null;
  bool   get hasProfile => name.isNotEmpty || email.isNotEmpty;
  bool   get _online   => Get.find<ConnectivityService>().isOnline.value;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  // ── LOAD ──────────────────────────────────────────────
  // Future<void> loadUserData() async {
  //   if (_user == null || !_online || hasProfile) return;

  //   try {
  //     final doc = await _firestore
  //         .collection('users')
  //         .doc(_user!.uid)
  //         .get();

  //     if (!doc.exists) return;

  //     final data = doc.data()!;
  //     name  = data['name']  ?? '';
  //     email = data['email'] ?? '';
  //     phone = data['phone'] ?? '';
  //     update();
  //   } catch (e) {
  //     print('❌ ProfileController: $e');
  //   }
  // }

  // ── LOAD ──────────────────────────────────────────────
Future<void> loadUserData() async {
  if (_user == null) return;          // no user = nothing to do
  if (hasProfile) return;             // already loaded = skip
  // ✅ Removed !_online check — Firestore reads from local cache when offline

  isLoading = true;
  update();

  try {
    final doc = await _firestore
        .collection('users')
        .doc(_user!.uid)
        .get();                       // uses cache automatically when offline

    if (!doc.exists) return;

    final data = doc.data()!;
    name  = data['name']  ?? '';
    email = data['email'] ?? '';
    phone = data['phone'] ?? '';
  } catch (e) {
    print('❌ ProfileController: $e');
  } finally {
    isLoading = false;                // ✅ always reset loading
    update();
  }
}

  // ── REFRESH ───────────────────────────────────────────
  Future<void> refreshProfile() async {
    if (!_online) return;
    // ✅ Reset hasProfile guard so refresh actually fetches
    name = email = phone = '';
    isRefreshing = true;
    update();
    await loadUserData();
    isRefreshing = false;
    update();
  }

  // ── UPDATE ────────────────────────────────────────────
  Future<void> updateProfile({String? name, String? phone}) async {
    if (_user == null || !_online) return;

    isLoading = true;
    update();

    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        if (name  != null) 'name':  name,
        if (phone != null) 'phone': phone,
      });
      // Reset so loadUserData re-fetches fresh data
      this.name = this.phone = '';
      await loadUserData();
      Get.snackbar('✅ Updated', 'Profile saved successfully');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading = false;
      update();
    }
  }

  // ── PREFS ─────────────────────────────────────────────
  void toggleNotifications(bool v) { notificationsEnabled = v; update(); }
  void toggleDarkMode(bool v)      { darkModeEnabled = v;      update(); }
  void setLanguage(String lang)    { selectedLanguage = lang;  update(); }

  // ── LOGOUT ────────────────────────────────────────────
  Future<void> logout() async {
    try {
      await _auth.signOut();
      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }
}



// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/core/routes/app_routes.dart';

// class ProfileController extends GetxController {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // ── STATE ──────────────────────────────────────────────
//   bool isLoading = false;
//   bool isSaving = false;

//   // ── BUG FIX: guard flag to prevent re-entrant calls ───
//   bool _isFetching = false;

//   // ── FROM FIREBASE AUTH (read-only) ────────────────────
//   String uid = '';
//   String name = '';
//   String email = '';
//   String phone = '';

//   // ── FROM FIRESTORE (editable by user) ─────────────────
//   String avatarUrl = '';
//   String bio = '';
//   String instagramHandle = '';
//   String facebookHandle = '';
//   String twitterHandle = '';

//   // ── APP STATS (from Firestore) ────────────────────────
//   int totalOrders = 0;
//   int totalFavourites = 0;
//   double totalSpent = 0.0;
//   String membershipLevel = '🥉 Bronze Member';

//   // ── PREFERENCES ───────────────────────────────────────
//   bool notificationsEnabled = true;
//   bool darkModeEnabled = false;
//   String selectedLanguage = 'English';

//   @override
//   void onInit() {
//     super.onInit();
//     loadProfile();
//   }

//   // ── LOAD PROFILE FROM FIREBASE ────────────────────────
//   // FIX 1: _isFetching guard — prevents infinite loop
//   // FIX 2: single update() only at the very end (not in the middle)
//   Future<void> loadProfile() async {
//     // 🔒 If already running, do nothing — this was the infinite loop cause
//     if (_isFetching) return;
//     _isFetching = true;

//     try {
//       isLoading = true;
//       update(); // only one update() to show loader

//       final User? user = _auth.currentUser;
//       if (user == null) return;

//       uid = user.uid;
//       email = user.email ?? '';

//       final doc = await _firestore.collection('users').doc(uid).get();

//       if (doc.exists) {
//         final data = doc.data()!;

//         name = data['name'] ?? '';
//         phone = data['phone'] ?? '';
//         avatarUrl = data['avatarUrl'] ?? '';
//         bio = data['bio'] ?? '';
//         instagramHandle = data['instagramHandle'] ?? '';
//         facebookHandle = data['facebookHandle'] ?? '';
//         twitterHandle = data['twitterHandle'] ?? '';
//         totalOrders = data['totalOrders'] ?? 0;
//         totalFavourites = data['totalFavourites'] ?? 0;
//         totalSpent = (data['totalSpent'] ?? 0).toDouble();
//         membershipLevel = _getMembershipLevel(totalSpent);
//         notificationsEnabled = data['notificationsEnabled'] ?? true;
//         darkModeEnabled = data['darkModeEnabled'] ?? false;
//         selectedLanguage = data['language'] ?? 'English';
//       }
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to load profile: $e');
//     } finally {
//       isLoading = false;
//       _isFetching = false; // 🔓 unlock
//       update(); // single update() at the end — no more loop
//     }
//   }

//   // ── REFRESH (pull-to-refresh) ─────────────────────────
//   // FIX 3: was `Future<void> refresh() => loadProfile();`
//   // That returned the same future object, causing the RefreshIndicator
//   // to call it again on every rebuild. Now it's a proper async method.
//   Future<void> refresh() async {
//     await loadProfile();
//   }

//   // ── SAVE EDITABLE FIELDS ──────────────────────────────
//   Future<void> updateEditableProfile({
//     String? avatarUrl,
//     String? bio,
//     String? instagramHandle,
//     String? facebookHandle,
//     String? twitterHandle,
//   }) async {
//     if (uid.isEmpty) return;

//     try {
//       isSaving = true;
//       update();

//       final Map<String, dynamic> updates = {};

//       if (avatarUrl != null) {
//         this.avatarUrl = avatarUrl;
//         updates['avatarUrl'] = avatarUrl;
//       }
//       if (bio != null) {
//         this.bio = bio;
//         updates['bio'] = bio;
//       }
//       if (instagramHandle != null) {
//         this.instagramHandle = instagramHandle;
//         updates['instagramHandle'] = instagramHandle;
//       }
//       if (facebookHandle != null) {
//         this.facebookHandle = facebookHandle;
//         updates['facebookHandle'] = facebookHandle;
//       }
//       if (twitterHandle != null) {
//         this.twitterHandle = twitterHandle;
//         updates['twitterHandle'] = twitterHandle;
//       }

//       if (updates.isNotEmpty) {
//         await _firestore.collection('users').doc(uid).update(updates);
//       }

//       Get.snackbar(
//         '✅ Saved',
//         'Profile updated successfully',
//         backgroundColor: const Color(0xFF4CAF50),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.BOTTOM,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//         duration: const Duration(seconds: 2),
//       );
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to save: $e');
//     } finally {
//       isSaving = false;
//       update();
//     }
//   }

//   // ── TOGGLE NOTIFICATIONS ──────────────────────────────
//   Future<void> toggleNotifications(bool value) async {
//     notificationsEnabled = value;
//     update();
//     if (uid.isEmpty) return;
//     await _firestore
//         .collection('users')
//         .doc(uid)
//         .update({'notificationsEnabled': value});
//   }

//   // ── TOGGLE DARK MODE ──────────────────────────────────
//   Future<void> toggleDarkMode(bool value) async {
//     darkModeEnabled = value;
//     update();
//     if (uid.isEmpty) return;
//     await _firestore
//         .collection('users')
//         .doc(uid)
//         .update({'darkModeEnabled': value});
//   }

//   // ── SET LANGUAGE ──────────────────────────────────────
//   Future<void> setLanguage(String lang) async {
//     selectedLanguage = lang;
//     update();
//     if (uid.isEmpty) return;
//     await _firestore
//         .collection('users')
//         .doc(uid)
//         .update({'language': lang});
//   }

//   // ── LOGOUT ────────────────────────────────────────────
//   Future<void> logout() async {
//     await _auth.signOut();
//     Get.offAllNamed(AppRoutes.login);
//   }

//   // ── MEMBERSHIP LEVEL ─────────────────────────────────
//   String _getMembershipLevel(double spent) {
//     if (spent >= 50000) return '💎 Diamond Member';
//     if (spent >= 20000) return '🥇 Gold Member';
//     if (spent >= 5000) return '🥈 Silver Member';
//     return '🥉 Bronze Member';
//   }
// }