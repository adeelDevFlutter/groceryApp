// // lib/core/services/connectivity_service.dart
// import 'dart:async';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class ConnectivityService extends GetxService {
//   final RxBool isOnline = true.obs;
//   late StreamSubscription _sub;

//   @override
//   void onInit() {
//     super.onInit();
//     _checkCurrent(); // set initial value
//     _sub = Connectivity().onConnectivityChanged.listen((result) {
//       isOnline.value = result != ConnectivityResult.none;
//     });
//   }

//   // ── REAL-TIME CHECK — always hits the OS ─────────────
//   Future<bool> isConnected() async {
//     final result = await Connectivity().checkConnectivity();
//     final online = result != ConnectivityResult.none;
//     isOnline.value = online; // keep reactive value in sync
//     return online;
//   }

//   Future<void> _checkCurrent() async {
//     isOnline.value = await isConnected();
//   }

//   // ── NOW ASYNC — checks fresh every time ───────────────
//   Future<bool> checkAndAlert({
//     String message = 'Please reconnect to continue',
//   }) async {
//     final online = await isConnected(); // real-time, not cached
//     if (online) return true;

//     if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();

//     Get.snackbar(
//       '',
//       '',
//       titleText: const Row(
//         children: [
//           Icon(Icons.wifi_off_rounded, color: Colors.white, size: 16),
//           SizedBox(width: 8),
//           Text(
//             'No internet connection',
//             style: TextStyle(
//               color: Colors.white,
//               fontWeight: FontWeight.w700,
//               fontSize: 13,
//             ),
//           ),
//         ],
//       ),
//       messageText: Text(
//         message,
//         style: const TextStyle(color: Colors.white70, fontSize: 12),
//       ),
//       backgroundColor: const Color(0xFFE53935),
//       snackPosition: SnackPosition.BOTTOM,
//       margin: const EdgeInsets.all(12),
//       borderRadius: 12,
//       duration: const Duration(seconds: 3),
//     );
//     return false;
//   }

//   @override
//   void onClose() {
//     _sub.cancel();
//     super.onClose();
//   }
// }


// lib/core/services/connectivity_service.dart
import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConnectivityService extends GetxService {
  final RxBool isOnline = true.obs;
  late StreamSubscription _sub;

  @override
  void onInit() {
    super.onInit();
    _checkCurrent();

    // connectivity_plus fires instantly on network change
    // then we verify with real DNS lookup
    _sub = Connectivity().onConnectivityChanged.listen((result) async {
      if (result == ConnectivityResult.none) {
        // No network at all — trust it immediately
        _handleChange(false);
      } else {
        // Network present — verify actual internet
        final reallyOnline = await _hasInternet();
        _handleChange(reallyOnline);
      }
    });
  }

  // ── REAL INTERNET CHECK ───────────────────────────────
  Future<bool> _hasInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> _checkCurrent() async {
    final result = await Connectivity().checkConnectivity();
    if (result == ConnectivityResult.none) {
      _handleChange(false);
    } else {
      final reallyOnline = await _hasInternet();
      _handleChange(reallyOnline);
    }
  }

  void _handleChange(bool online) {
    if (online == isOnline.value) return; // no change — skip
    isOnline.value = online;
    if (online) {
      _showSnackbar(
        title: 'Back online',
        message: 'Your connection has been restored',
        color: const Color(0xFF4CAF50),
        icon: Icons.wifi_rounded,
      );
    } else {
      _showSnackbar(
        title: 'No internet connection',
        message: 'Showing cached data only',
        color: const Color(0xFF323232),
        icon: Icons.wifi_off_rounded,
      );
    }
  }

  // ── CHECK + ALERT ─────────────────────────────────────
  Future<bool> checkAndAlert({
    String message = 'Please reconnect to continue',
  }) async {
    // Two-layer check — fast connectivity_plus then real DNS
    final result = await Connectivity().checkConnectivity();
    if (result == ConnectivityResult.none) {
      isOnline.value = false;
      _showSnackbar(
        title: 'No internet connection',
        message: message,
        color: const Color(0xFFE53935),
        icon: Icons.wifi_off_rounded,
      );
      return false;
    }

    // Has network signal — confirm real internet
    final reallyOnline = await _hasInternet();
    isOnline.value = reallyOnline;
    if (reallyOnline) return true;

    _showSnackbar(
      title: 'No internet connection',
      message: message,
      color: const Color(0xFFE53935),
      icon: Icons.wifi_off_rounded,
    );
    return false;
  }

  // ── SNACKBAR ──────────────────────────────────────────
  void _showSnackbar({
    required String title,
    required String message,
    required Color color,
    required IconData icon,
  }) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.snackbar(
      '',
      '',
      titleText: Row(
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
      messageText: Text(
        message,
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      ),
      backgroundColor: color,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void onClose() {
    _sub.cancel();
    super.onClose();
  }
}