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














import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:image_picker/image_picker.dart';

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
  bool isUpdating = false;
final ImagePicker _picker = ImagePicker();


// ── PICK IMAGE ─────────────────────────────────────────
Future<File?> pickImage(ImageSource source) async {
  try {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 512,
    );
    if (picked == null) return null;
    return File(picked.path);
  } catch (e) {
    Get.snackbar('Error', 'Could not pick image: $e');
    return null;
  }
}



// ── UPDATE PROFILE (name, phone, email, avatarUrl) ────
Future<bool> updateProfileFull({
  required String name,
  required String phone,
  required String email,
  File? imageFile,
}) async {
  if (_user == null) return false;

  isUpdating = true;
  update();

  try {
    String? newAvatarUrl;

    // ── Store image as base64 in Firestore ────────────
    // (No Firebase Storage — encode locally)
    if (imageFile != null) {
      final bytes = await imageFile.readAsBytes();
      newAvatarUrl = base64Encode(bytes); 
    }

    await _firestore.collection('users').doc(_user!.uid).set({
      'name':  name.trim(),
      'phone': phone.trim(),
      'email': email.trim(),
      if (newAvatarUrl != null) 'avatarUrl': newAvatarUrl,
    }, SetOptions(merge: true));

    // Update local state
    this.name  = name.trim();
    this.phone = phone.trim();
    this.email = email.trim();
    if (newAvatarUrl != null) avatarUrl = newAvatarUrl;

    Get.snackbar(
      '✅ Profile Updated',
      'Your changes have been saved.',
      backgroundColor: const Color(0xFF4CAF50),
      colorText: Colors.white,
    );
    return true;
  } catch (e) {
    Get.snackbar('Error', e.toString());
    return false;
  } finally {
    isUpdating = false;
    update();
  }
}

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

  void _clearLocalData() {
  name         = '';
  email        = '';
  phone        = '';
  avatarUrl    = '';
  // favoriteArea = '';
  notificationsEnabled = true;
  darkModeEnabled      = false;
  selectedLanguage     = 'English';
  update();
}

  // ── LOAD ──────────────────────────────────────────────
// ── LOAD ──────────────────────────────────────────────
Future<void> loadUserData() async {
  if (_user == null) return;

  // ✅ REMOVED: if (hasProfile) return; 
  // This was the bug — it kept old account's data when switching accounts

  isLoading = true;
  update();

  try {
    final doc = await _firestore
        .collection('users')
        .doc(_user!.uid)
        .get();

    if (!doc.exists) return;

    final data = doc.data()!;
    name      = data['name']      ?? '';
    email     = data['email']     ?? '';
    phone     = data['phone']     ?? '';
    avatarUrl = data['avatarUrl'] ?? ''; // ✅ also load avatar
    // favoriteArea = data['favoriteArea'] ?? ''; // if you added this field
  } catch (e) {
    print('❌ ProfileController: $e');
  } finally {
    isLoading = false;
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
      _clearLocalData();
      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }
}



