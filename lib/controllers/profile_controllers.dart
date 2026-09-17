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














// import 'dart:convert';
// import 'dart:io';

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/core/constants/widgetHelpers.dart';
// import 'package:grocery_app/core/services/connectivity_service.dart';
// import 'package:grocery_app/core/services/notification_service.dart';
// import 'package:image_picker/image_picker.dart';

// class ProfileController extends GetxController {
//   final FirebaseAuth      _auth      = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // ── USER DATA ─────────────────────────────────────────
//   String name      = '';
//   String email     = '';
//   String phone     = '';
//   String avatarUrl = '';
//   String address   = '';

//   // ── STATE ─────────────────────────────────────────────
//   bool isLoading    = false;
//   bool isRefreshing = false;

//   // ── PREFS ─────────────────────────────────────────────
//   bool   notificationsEnabled = false;
//   bool   darkModeEnabled      = false;
//   String selectedLanguage     = 'English';

//   User?  get _user     => _auth.currentUser;
//   bool   get isLoggedIn => _user != null;
//   bool   get hasProfile => name.isNotEmpty || email.isNotEmpty;
//   bool   get _online   => Get.find<ConnectivityService>().isOnline.value;
//   bool isUpdating = false;
// final ImagePicker _picker = ImagePicker();


// // ── PICK IMAGE ─────────────────────────────────────────
// Future<File?> pickImage(ImageSource source) async {
//   try {
//     final picked = await _picker.pickImage(
//       source: source,
//       imageQuality: 80,
//       maxWidth: 512,
//     );
//     if (picked == null) return null;
//     return File(picked.path);
//   } catch (e) {
//     WidgetHelpers.errorSnackbar('error'.tr, 'Could not pick image: $e');
  
//     return null;
//   }
// }



// // ── UPDATE PROFILE (name, phone, email, avatarUrl) ────rl
// Future<bool> updateProfileFull({
//   required String name,
//   required String phone,
//   required String email,
//   String? address,          // ← ADD THIS
//   File? imageFile,
// }) async {
//   if (_user == null) return false;

//   isUpdating = true;
//   update();

//   try {
//     String? newAvatarUrl;

//     // ── Store image as base64 in Firestore ────────────
//     // (No Firebase Storage — encode locally)
//     if (imageFile != null) {
//       final bytes = await imageFile.readAsBytes();
//       newAvatarUrl = base64Encode(bytes);
//     }

//     await _firestore.collection('users').doc(_user!.uid).set({
//       'name':  name.trim(),
//       'phone': phone.trim(),
//       'email': email.trim(),
//       if (address != null) 'address': address.trim(),        // ← ADD THIS
//       if (newAvatarUrl != null) 'avatarUrl': newAvatarUrl,
//     }, SetOptions(merge: true));

//     // Update local state
//     this.name  = name.trim();
//     this.phone = phone.trim();
//     this.email = email.trim();
//     if (address != null) this.address = address.trim();       // ← ADD THIS
//     if (newAvatarUrl != null) avatarUrl = newAvatarUrl;

//     WidgetHelpers.successSnackbar('success'.tr, 'profile_updated'.tr);
//     return true;
//   } catch (e) {
//     WidgetHelpers.errorSnackbar(
//       'error'.tr,
//       e.toString(),
//     );
//     return false;
//   } finally {
//     isUpdating = false;
//     update();
//   }
// }

//   @override
//   void onInit() {
//     super.onInit();
   
//     loadUserData();
    
//   }

//   // ── LOAD ──────────────────────────────────────────────
//   // Future<void> loadUserData() async {
//   //   if (_user == null || !_online || hasProfile) return;

//   //   try {
//   //     final doc = await _firestore
//   //         .collection('users')
//   //         .doc(_user!.uid)
//   //         .get();

//   //     if (!doc.exists) return;

//   //     final data = doc.data()!;
//   //     name  = data['name']  ?? '';
//   //     email = data['email'] ?? '';
//   //     phone = data['phone'] ?? '';
//   //     update();
//   //   } catch (e) {
//   //     print('❌ ProfileController: $e');
//   //   }
//   // }

//   void _clearLocalData() {
//   name         = '';
//   email        = '';
//   phone        = '';
//   avatarUrl    = '';
//   address      = '';
//   // favoriteArea = '';
//   notificationsEnabled = true;
//   darkModeEnabled      = false;
//   selectedLanguage     = 'English';
//   update();
// }

//   // ── LOAD ──────────────────────────────────────────────
// // // ── LOAD ──────────────────────────────────────────────
// // Future<void> loadUserData() async {
// //   if (_user == null) return;

// //   // ✅ REMOVED: if (hasProfile) return; 
// //   // This was the bug — it kept old account's data when switching accounts

// //   isLoading = true;
// //   update();

// //   try {
// //     final doc = await _firestore
// //         .collection('users')
// //         .doc(_user!.uid)
// //         .get();

// //     if (!doc.exists) return;

// //     final data = doc.data()!;
// //     name      = data['name']      ?? '';
// //     email     = data['email']     ?? '';
// //     phone     = data['phone']     ?? '';
// //     avatarUrl = data['avatarUrl'] ?? ''; // ✅ also load avatar
// //     notificationsEnabled =
// //     data['notificationsEnabled'] == true;
// //     // favoriteArea = data['favoriteArea'] ?? ''; // if you added this field
// //   } catch (e) {
// //     print('❌ ProfileController: $e');
// //   } finally {
// //     isLoading = false;
// //     update();
// //   }
// // }
// Future<void> loadUserData() async {
//   if (_user == null) return;

//   isLoading = true;
//   update();

//   try {
//     final doc = await _firestore
//         .collection('users')
//         .doc(_user!.uid)
//         .get();

//     if (!doc.exists) {
//       notificationsEnabled = false;
//       return;
//     }

//     final data = doc.data()!;

//     name =
//         data['name'] ?? '';

//     email =
//         data['email'] ?? '';

//     phone =
//         data['phone'] ?? '';

//     avatarUrl =
//         data['avatarUrl'] ?? '';

//     address =
//     data['address'] ?? '';

//     notificationsEnabled =
//         data['notificationsEnabled'] == true;

//     // Keep FCM topic subscription synchronized
//     // with the user's saved preference.
//     await _syncNotificationSubscription();
//   } catch (e) {
//     debugPrint(
//       '❌ ProfileController.loadUserData: $e',
//     );
//   } finally {
//     isLoading = false;
//     update();
//   }
// }

// Future<void> _syncNotificationSubscription() async {
//   if (_user == null) return;

//   try {
//     final permissionGranted =
//         await NotificationService.hasPermission();

//     if (!permissionGranted) {
//       // OS permission is denied.
//       //
//       // Even if Firestore says true, we cannot
//       // actually deliver notifications.
//       notificationsEnabled = false;

//       await NotificationService
//           .unsubscribeRestock();

//       return;
//     }

//     if (notificationsEnabled) {
//       await NotificationService
//           .subscribeRestock();

//       debugPrint(
//         '✅ Notification subscription synchronized',
//       );
//     } else {
//       await NotificationService
//           .unsubscribeRestock();

//       debugPrint(
//         '🔕 User notifications are disabled',
//       );
//     }
//   } catch (e) {
//     debugPrint(
//       '❌ Notification sync error: $e',
//     );
//   }
// }

// Future<void> refreshNotificationPermission() async {
//   if (_user == null) return;

//   try {
//     final permissionGranted =
//         await NotificationService.hasPermission();

//     if (!permissionGranted) {
//       if (notificationsEnabled) {
//         notificationsEnabled = false;

//         await _firestore
//             .collection('users')
//             .doc(_user!.uid)
//             .set(
//           {
//             'notificationsEnabled': false,
//           },
//           SetOptions(merge: true),
//         );

//         await NotificationService
//             .unsubscribeRestock();

//         update();
//       }

//       return;
//     }

//     // Permission exists.
//     //
//     // Restore topic subscription if user preference
//     // is enabled.
//     if (notificationsEnabled) {
//       await NotificationService
//           .subscribeRestock();
//     }
//   } catch (e) {
//     debugPrint(
//       '❌ refreshNotificationPermission: $e',
//     );
//   }
// }
//   // ── REFRESH ───────────────────────────────────────────
//   Future<void> refreshProfile() async {
//     if (!_online) return;
//     // ✅ Reset hasProfile guard so refresh actually fetches
//     name = email = phone = '';
//     isRefreshing = true;
//     update();
//     await loadUserData();
//     isRefreshing = false;
//     update();
//   }

//   // ── UPDATE ────────────────────────────────────────────
//   Future<void> updateProfile({String? name, String? phone}) async {
//     if (_user == null || !_online) return;

//     isLoading = true;
//     update();

//     try {
//       await _firestore.collection('users').doc(_user!.uid).update({
//         if (name  != null) 'name':  name,
//         if (phone != null) 'phone': phone,
//       });
//       // Reset so loadUserData re-fetches fresh data
//       this.name = this.phone = '';
//       await loadUserData();
     
//        WidgetHelpers.successSnackbar('success'.tr, 'profile_updated'.tr);

//     } catch (e) {
//       WidgetHelpers.errorSnackbar('error'.tr, e.toString());
      
//     } finally {
//       isLoading = false;
//       update();
//     }
//   }

//   // ── PREFS ─────────────────────────────────────────────
//   // ─────────────────────────────────────────────
// // NOTIFICATION PREFERENCE
// // ─────────────────────────────────────────────

// Future<void> toggleNotifications(bool enabled) async {
//   if (_user == null) {
//     notificationsEnabled = false;
//     update();
//     return;
//   }

//   // ───────────────────────────────────────────
//   // USER WANTS TO ENABLE
//   // ───────────────────────────────────────────

//   if (enabled) {
//     try {
//       await NotificationService.enableNotifications();
//     } catch (_) {
//       notificationsEnabled = false;
//       update();

//       enableNotificationsWithSettingsFallback();

//       return;
//     }

//     // Permission is granted.
//     // Now persist the user's preference.
//     try {
//       await _firestore
//           .collection('users')
//           .doc(_user!.uid)
//           .set(
//         {
//           'notificationsEnabled': true,
//         },
//         SetOptions(merge: true),
//       );

//       notificationsEnabled = true;
//       update();

//       WidgetHelpers.successSnackbar(
//         'notifications'.tr,
//         'notifications_enabled'.tr,
//       );
//     } catch (e) {
//       // If Firestore fails, undo the topic subscription.
//       await NotificationService
//           .disableNotifications();

//       notificationsEnabled = false;
//       update();

//       WidgetHelpers.errorSnackbar(
//         'error'.tr,
//         'notification_preference_failed'.tr,
//       );
//     }

//     return;
//   }

  

//   // ───────────────────────────────────────────
//   // USER WANTS TO DISABLE
//   // ───────────────────────────────────────────

//   try {
//     await NotificationService
//         .disableNotifications();

//     await _firestore
//         .collection('users')
//         .doc(_user!.uid)
//         .set(
//       {
//         'notificationsEnabled': false,
//       },
//       SetOptions(merge: true),
//     );

//     notificationsEnabled = false;
//     update();

//     WidgetHelpers.infoSnackbar(
//       'notifications'.tr,
//       'notifications_disabled'.tr,
//     );
//   } catch (e) {
//     WidgetHelpers.errorSnackbar(
//       'error'.tr,
//       'notification_preference_failed'.tr,
//     );
//   }
// }

// Future<void> enableNotificationsWithSettingsFallback() async {
//   await NotificationService.enableNotifications();
// }
//   void toggleDarkMode(bool v)      { darkModeEnabled = v;      update(); }
//   void setLanguage(String lang)    { selectedLanguage = lang;  update(); }

//   // ── LOGOUT ────────────────────────────────────────────
//   Future<void> logout() async {
//     try {
//        await NotificationService.unsubscribeRestock();
//       await _auth.signOut();
//       _clearLocalData();
//       Get.offAllNamed('/login');
//     } catch (e) {
//       WidgetHelpers.errorSnackbar('error'.tr, e.toString());
//     }
//   }

//   // ── SYNC DEFAULT ADDRESS/PHONE FROM CHECKOUT ──────────
// /// Called after a successful order placement.
// ///
// /// Only writes to Firestore when the corresponding
// /// profile field is currently empty. This guarantees
// /// the user's saved defaults are never silently
// /// overwritten by a one-off checkout entry.
// Future<void> syncFromCheckoutIfEmpty({
//   required String address,
//   required String phone,
// }) async {
//   if (_user == null) return;

//   final trimmedAddress = address.trim();
//   final trimmedPhone   = phone.trim();

//   final updates = <String, dynamic>{};

//   if (this.address.trim().isEmpty &&
//       trimmedAddress.isNotEmpty) {
//     updates['address'] = trimmedAddress;
//   }

//   if (this.phone.trim().isEmpty && trimmedPhone.isNotEmpty) {
//     updates['phone'] = trimmedPhone;
//   }

//   if (updates.isEmpty) return;

//   try {
//     await _firestore
//         .collection('users')
//         .doc(_user!.uid)
//         .set(updates, SetOptions(merge: true));

//     // Update local state + notify GetBuilder listeners.
//     if (updates.containsKey('address')) {
//       this.address = updates['address'] as String;
//     }
//     if (updates.containsKey('phone')) {
//       this.phone = updates['phone'] as String;
//     }

//     update();   // ← GetBuilder<ProfileController> rebuilds automatically
//   } catch (e) {
//     debugPrint('❌ syncFromCheckoutIfEmpty: $e');
//   }
// }
// }






import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/core/services/notification_service.dart';
import 'package:image_picker/image_picker.dart';

class ProfileController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── USER DATA ─────────────────────────────────────────
  String name = '';
  String email = '';
  String phone = '';
  String avatarUrl = '';
  String address = '';

  // ── STATE ─────────────────────────────────────────────
  bool isLoading = false;
  bool isRefreshing = false;
  bool isUpdating = false;

  // ── PREFS ─────────────────────────────────────────────
  bool notificationsEnabled = false;
  bool darkModeEnabled = false;
  String selectedLanguage = 'English';

  User? get _user => _auth.currentUser;
  bool get isLoggedIn => _user != null;
  bool get hasProfile => name.isNotEmpty || email.isNotEmpty;
  bool get _online =>
      Get.find<ConnectivityService>().isOnline.value;

  final ImagePicker _picker = ImagePicker();

  // ─────────────────────────────────────────────────────
  // PICK IMAGE
  // ─────────────────────────────────────────────────────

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
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        'Could not pick image: $e',
      );

      return null;
    }
  }

  // ─────────────────────────────────────────────────────
  // UPDATE PROFILE
  // ─────────────────────────────────────────────────────

  Future<bool> updateProfileFull({
    required String name,
    required String phone,
    required String email,
    String? address,
    File? imageFile,

    // NEW:
    // true means the user explicitly wants
    // the currently stored profile image removed.
    bool removeImage = false,
  }) async {
    if (_user == null) return false;

    isUpdating = true;
    update();

    try {
      String? newAvatarUrl;

      // ─────────────────────────────────────────────
      // REMOVE EXISTING IMAGE
      // ─────────────────────────────────────────────

      if (removeImage) {
        newAvatarUrl = '';
      }

      // ─────────────────────────────────────────────
      // SAVE NEW IMAGE AS BASE64
      // ─────────────────────────────────────────────

      else if (imageFile != null) {
        final bytes = await imageFile.readAsBytes();
        newAvatarUrl = base64Encode(bytes);
      }

      // ─────────────────────────────────────────────
      // SAVE PROFILE TO FIRESTORE
      // ─────────────────────────────────────────────

      await _firestore
          .collection('users')
          .doc(_user!.uid)
          .set(
        {
          'name': name.trim(),
          'phone': phone.trim(),
          'email': email.trim(),

          if (address != null)
            'address': address.trim(),

          // IMPORTANT:
          // This writes '' when removing the image,
          // and Base64 when uploading a new image.
          if (newAvatarUrl != null)
            'avatarUrl': newAvatarUrl,
        },
        SetOptions(merge: true),
      );

      // ─────────────────────────────────────────────
      // UPDATE LOCAL STATE
      // ─────────────────────────────────────────────

      this.name = name.trim();
      this.phone = phone.trim();
      this.email = email.trim();

      if (address != null) {
        this.address = address.trim();
      }

      if (newAvatarUrl != null) {
        avatarUrl = newAvatarUrl;
      }

      return true;
    } catch (e) {
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        e.toString(),
      );

      return false;
    } finally {
      isUpdating = false;
      update();
    }
  }

  // ─────────────────────────────────────────────────────
  // INIT
  // ─────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();

    loadUserData();
  }

  // ─────────────────────────────────────────────────────
  // CLEAR LOCAL DATA
  // ─────────────────────────────────────────────────────

  void _clearLocalData() {
    name = '';
    email = '';
    phone = '';
    avatarUrl = '';
    address = '';

    notificationsEnabled = true;
    darkModeEnabled = false;
    selectedLanguage = 'English';

    update();
  }

  // ─────────────────────────────────────────────────────
  // LOAD USER DATA
  // ─────────────────────────────────────────────────────

  Future<void> loadUserData() async {
    if (_user == null) return;

    isLoading = true;
    update();

    try {
      final doc = await _firestore
          .collection('users')
          .doc(_user!.uid)
          .get();

      if (!doc.exists) {
        notificationsEnabled = false;
        return;
      }

      final data = doc.data()!;

      name = data['name'] ?? '';

      email = data['email'] ?? '';

      phone = data['phone'] ?? '';

      avatarUrl = data['avatarUrl'] ?? '';

      address = data['address'] ?? '';

      notificationsEnabled =
          data['notificationsEnabled'] == true;

      await _syncNotificationSubscription();
    } catch (e) {
      debugPrint(
        '❌ ProfileController.loadUserData: $e',
      );
    } finally {
      isLoading = false;
      update();
    }
  }

  // ─────────────────────────────────────────────────────
  // NOTIFICATION SYNC
  // ─────────────────────────────────────────────────────

  Future<void> _syncNotificationSubscription() async {
    if (_user == null) return;

    try {
      final permissionGranted =
          await NotificationService.hasPermission();

      if (!permissionGranted) {
        notificationsEnabled = false;

        await NotificationService.unsubscribeRestock();

        return;
      }

      if (notificationsEnabled) {
        await NotificationService.subscribeRestock();

        debugPrint(
          '✅ Notification subscription synchronized',
        );
      } else {
        await NotificationService.unsubscribeRestock();

        debugPrint(
          '🔕 User notifications are disabled',
        );
      }
    } catch (e) {
      debugPrint(
        '❌ Notification sync error: $e',
      );
    }
  }

  // ─────────────────────────────────────────────────────
  // REFRESH NOTIFICATION PERMISSION
  // ─────────────────────────────────────────────────────

  Future<void> refreshNotificationPermission() async {
    if (_user == null) return;

    try {
      final permissionGranted =
          await NotificationService.hasPermission();

      if (!permissionGranted) {
        if (notificationsEnabled) {
          notificationsEnabled = false;

          await _firestore
              .collection('users')
              .doc(_user!.uid)
              .set(
            {
              'notificationsEnabled': false,
            },
            SetOptions(merge: true),
          );

          await NotificationService.unsubscribeRestock();

          update();
        }

        return;
      }

      if (notificationsEnabled) {
        await NotificationService.subscribeRestock();
      }
    } catch (e) {
      debugPrint(
        '❌ refreshNotificationPermission: $e',
      );
    }
  }

  // ─────────────────────────────────────────────────────
  // REFRESH PROFILE
  // ─────────────────────────────────────────────────────

  Future<void> refreshProfile() async {
    if (!_online) return;

    name = email = phone = '';

    isRefreshing = true;
    update();

    await loadUserData();

    isRefreshing = false;
    update();
  }

  // ─────────────────────────────────────────────────────
  // SIMPLE PROFILE UPDATE
  // ─────────────────────────────────────────────────────

  Future<void> updateProfile({
    String? name,
    String? phone,
  }) async {
    if (_user == null || !_online) return;

    isLoading = true;
    update();

    try {
      await _firestore
          .collection('users')
          .doc(_user!.uid)
          .update({
        if (name != null) 'name': name,
        if (phone != null) 'phone': phone,
      });

      this.name = '';
      this.phone = '';

      await loadUserData();

      WidgetHelpers.successSnackbar(
        'success'.tr,
        'profile_updated'.tr,
      );
    } catch (e) {
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        e.toString(),
      );
    } finally {
      isLoading = false;
      update();
    }
  }

  // ─────────────────────────────────────────────────────
  // NOTIFICATION PREFERENCE
  // ─────────────────────────────────────────────────────

  Future<void> toggleNotifications(bool enabled) async {
    if (_user == null) {
      notificationsEnabled = false;
      update();
      return;
    }

    // ───────────────────────────────────────────
    // ENABLE
    // ───────────────────────────────────────────

    if (enabled) {
      try {
        await NotificationService.enableNotifications();
      } catch (_) {
        notificationsEnabled = false;
        update();

        enableNotificationsWithSettingsFallback();

        return;
      }

      try {
        await _firestore
            .collection('users')
            .doc(_user!.uid)
            .set(
          {
            'notificationsEnabled': true,
          },
          SetOptions(merge: true),
        );

        notificationsEnabled = true;
        update();

        WidgetHelpers.successSnackbar(
          'notifications'.tr,
          'notifications_enabled'.tr,
        );
      } catch (e) {
        await NotificationService.disableNotifications();

        notificationsEnabled = false;
        update();

        WidgetHelpers.errorSnackbar(
          'error'.tr,
          'notification_preference_failed'.tr,
        );
      }

      return;
    }

    // ───────────────────────────────────────────
    // DISABLE
    // ───────────────────────────────────────────

    try {
      await NotificationService.disableNotifications();

      await _firestore
          .collection('users')
          .doc(_user!.uid)
          .set(
        {
          'notificationsEnabled': false,
        },
        SetOptions(merge: true),
      );

      notificationsEnabled = false;
      update();

      WidgetHelpers.infoSnackbar(
        'notifications'.tr,
        'notifications_disabled'.tr,
      );
    } catch (e) {
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        'notification_preference_failed'.tr,
      );
    }
  }

  Future<void> enableNotificationsWithSettingsFallback() async {
    await NotificationService.enableNotifications();
  }

  // ─────────────────────────────────────────────────────
  // OTHER PREFERENCES
  // ─────────────────────────────────────────────────────

  void toggleDarkMode(bool v) {
    darkModeEnabled = v;
    update();
  }

  void setLanguage(String lang) {
    selectedLanguage = lang;
    update();
  }

  // ─────────────────────────────────────────────────────
  // LOGOUT
  // ─────────────────────────────────────────────────────

  Future<void> logout() async {
    try {
      await NotificationService.unsubscribeRestock();

      await _auth.signOut();

      _clearLocalData();

      Get.offAllNamed('/login');
    } catch (e) {
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        e.toString(),
      );
    }
  }

  // ─────────────────────────────────────────────────────
  // SYNC DEFAULT ADDRESS / PHONE FROM CHECKOUT
  // ─────────────────────────────────────────────────────

  Future<void> syncFromCheckoutIfEmpty({
    required String address,
    required String phone,
  }) async {
    if (_user == null) return;

    final trimmedAddress = address.trim();
    final trimmedPhone = phone.trim();

    final updates = <String, dynamic>{};

    if (this.address.trim().isEmpty &&
        trimmedAddress.isNotEmpty) {
      updates['address'] = trimmedAddress;
    }

    if (this.phone.trim().isEmpty &&
        trimmedPhone.isNotEmpty) {
      updates['phone'] = trimmedPhone;
    }

    if (updates.isEmpty) return;

    try {
      await _firestore
          .collection('users')
          .doc(_user!.uid)
          .set(
        updates,
        SetOptions(merge: true),
      );

      if (updates.containsKey('address')) {
        this.address = updates['address'] as String;
      }

      if (updates.containsKey('phone')) {
        this.phone = updates['phone'] as String;
      }

      update();
    } catch (e) {
      debugPrint(
        '❌ syncFromCheckoutIfEmpty: $e',
      );
    }
  }
}


