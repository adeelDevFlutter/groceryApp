// lib/shared/widgets/no_internet_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';

class NoInternetScreen extends StatelessWidget {
  /// Called when user taps Retry and connection is restored
  final VoidCallback? onRetry;

  const NoInternetScreen({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F0),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.07),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    size: 52,
                    color: Color(0xFFBDBDBD),
                  ),
                ),
                const SizedBox(height: 32),

                const Text(
                  'No Internet Connection',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Please check your connection\nand try again',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 36),

                // Retry button
                Obx(() {
                  final online =
                      Get.find<ConnectivityService>().isOnline.value;
                  return GestureDetector(
                    onTap: () async {
                      await Future.delayed(
                          const Duration(milliseconds: 300));
                      if (Get.find<ConnectivityService>().isOnline.value) {
                        onRetry?.call();
                        Get.back();
                      } else {
                        Get.find<ConnectivityService>().checkAndAlert(
                          message: 'Still no connection — try again',
                        );
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 36, vertical: 15),
                      decoration: BoxDecoration(
                        color: online
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFFBDBDBD),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: online
                            ? [
                                BoxShadow(
                                  color: const Color(0xFF4CAF50)
                                      .withOpacity(0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : [],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            online
                                ? Icons.wifi_rounded
                                : Icons.refresh_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            online ? 'Connected — Go Back' : 'Try Again',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}