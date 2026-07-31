// lib/core/helpers/navigation_helper.dart
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/product/views/product_view.dart';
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


    static Future<void> openProduct(ProductModel product) async {
    final ok = await Get.find<ConnectivityService>().checkAndAlert(
      message: 'Connect to internet to view product details',
    );

    if (!ok) return;

    final added = await Get.to<bool>(
      () => ProductView(product: product),
    );

    if (added == true) {
      Get.snackbar(
        '✅ Added!',
        '${product.name} added to cart',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
        borderRadius: 16,
      );
    }
  }



}