// import 'package:flutter/material.dart';
// import 'package:get/get_core/src/get_main.dart';
// import 'package:get/get_navigation/src/extension_navigation.dart';
// import 'package:get/get_navigation/src/snackbar/snackbar.dart';

// class Widgethelpers{
  
//   static void successSnackbar(String title, String message) {
//     Get.snackbar(
//       title,
//       message,
//       snackPosition: SnackPosition.TOP,
//       backgroundColor: const Color(0xFF4CAF50),
//       colorText: Colors.white,
//       borderRadius: 12,
//       margin: const EdgeInsets.all(12),
//     );
//   }

//   static void errorSnackbar(String title, String message) {
//     Get.snackbar(
//       title,
//       message,
//       snackPosition: SnackPosition.TOP,
//       backgroundColor: Colors.red,
//       colorText: Colors.white,
//     );
//   }

//   static void infoSnackbar(
//     String title,
//     String message,
//   ) {
//     Get.snackbar(
//       title,
//       message,
//       snackPosition: SnackPosition.TOP,
//       backgroundColor: const Color(0xFF424242),
//       colorText: Colors.white,
//       borderRadius: 12,
//       margin: const EdgeInsets.all(12),
//       duration: const Duration(seconds: 2),
//       icon: const Icon(
//         Icons.info_outline_rounded,
//         color: Colors.white,
//       ),
//       shouldIconPulse: false,
//     );
//   }

// }



import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class WidgetHelpers {
  static void successSnackbar(
    String title,
    String message,
  ) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      borderRadius: 12,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
      icon: const Icon(
        Icons.check_circle_outline_rounded,
        color: Colors.white,
      ),
      shouldIconPulse: false,
      // Use custom text styling
      titleText: AppText(
        title,
        isTitle: true,
        color: Colors.white,
      ),
      messageText: AppText(
        message,
        isBody: true,
        color: Colors.white.withOpacity(0.9),
      ),
    );
  }

  static void errorSnackbar(
    String title,
    String message,
  ) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.error,
      colorText: Colors.white,
      borderRadius: 12,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 3),
      icon: const Icon(
        Icons.error_outline_rounded,
        color: Colors.white,
      ),
      shouldIconPulse: false,
      titleText: AppText(
        title,
        isTitle: true,
        color: Colors.white,
      ),
      messageText: AppText(
        message,
        isBody: true,
        color: Colors.white.withOpacity(0.9),
      ),
    );
  }

  static void warningSnackbar(
    String title,
    String message,
  ) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.warning,
      colorText: Colors.white,
      borderRadius: 12,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 3),
      icon: const Icon(
        Icons.warning_amber_rounded,
        color: Colors.white,
      ),
      shouldIconPulse: false,
      titleText: AppText(
        title,
        isTitle: true,
        color: Colors.white,
      ),
      messageText: AppText(
        message,
        isBody: true,
        color: Colors.white.withOpacity(0.9),
      ),
    );
  }

  static void infoSnackbar(
    String title,
    String message,
  ) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.grey.shade800,
      colorText: Colors.white,
      borderRadius: 12,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
      icon: const Icon(
        Icons.info_outline_rounded,
        color: Colors.white,
      ),
      shouldIconPulse: false,
      titleText: AppText(
        title,
        isTitle: true,
        color: Colors.white,
      ),
      messageText: AppText(
        message,
        isBody: true,
        color: Colors.white.withOpacity(0.9),
      ),
    );
  }

  // ── Convenience method for custom snackbars ──────────────
  static void customSnackbar({
    required String title,
    required String message,
    required Color backgroundColor,
    IconData? icon,
    Duration duration = const Duration(seconds: 2),
    SnackPosition position = SnackPosition.TOP,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: position,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
      borderRadius: 12,
      margin: const EdgeInsets.all(12),
      duration: duration,
      icon: icon != null
          ? Icon(icon, color: Colors.white)
          : null,
      shouldIconPulse: false,
      titleText: AppText(
        title,
        isTitle: true,
        color: Colors.white,
      ),
      messageText: AppText(
        message,
        isBody: true,
        color: Colors.white.withOpacity(0.9),
      ),
    );
  }
}