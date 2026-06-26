// lib/core/helpers/navigation_helper.dart
import 'dart:ui';

import 'package:get/get.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/shared/widgets/no_internat_screen.dart';


class NavigationHelper {
  static final _connectivity = Get.find<ConnectivityService>();

  /// Navigate only if online — else show snackbar
  static Future<void> goOnline(
    dynamic page, {
    String offlineMessage = 'Please reconnect to continue',
  }) async {
    if (await _connectivity.checkAndAlert(message: offlineMessage)) {
      Get.to(() => page);
    }
  }

  /// Navigate but show NoInternetScreen instead if offline
  static void goOrOffline(
    dynamic page, {
    VoidCallback? onRetry,
  }) {
    if (_connectivity.isOnline.value) {
      Get.to(() => page);
    } else {
      Get.to(() => NoInternetScreen(onRetry: onRetry));
    }
  }
}