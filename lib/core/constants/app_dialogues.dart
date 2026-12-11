import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class AppDialogs {
  // ── SHARED CONSTANTS ─────────────────────────────────
  static const _dark = Color(0xFF1A1A2E);

  // ── BASE DIALOG ───────────────────────────────────────
  static Future<T?> _show<T>(Widget dialog) => Get.dialog<T>(
        dialog,
        barrierDismissible: false,
        barrierColor: Colors.black.withValues(alpha: 0.5),
      );

  static Widget _base({
    required String emoji,
    required Color iconBg,
    required Color iconColor,
    required IconData icon,
    required String title,
    required String message,
    required List<Widget> actions,
  }) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      backgroundColor: Get.context != null 
          ? Theme.of(Get.context!).cardColor 
          : Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Icon container ──
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: iconColor, size: 32),
            ),
            const SizedBox(height: 16),

            // ── Title ──
            AppText(
              title,
              isTitle: true,
              color: Get.context != null 
                  ? Theme.of(Get.context!).colorScheme.onSurface 
                  : _dark,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // ── Message ──
            AppText(
              message,
              isBody: true,
              color: Colors.grey.shade600,
              textAlign: TextAlign.center,
              height: 1.6,
            ),
            const SizedBox(height: 24),

            // ── Actions ──
            ...actions,
          ],
        ),
      ),
    );
  }

  // ── BUTTON HELPERS ────────────────────────────────────
  static Widget _primaryBtn({
    required String label,
    required VoidCallback onTap,
    Color color = AppColors.primary,
  }) =>
      SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: AppText(
            label,
            isButton: true,
            color: Colors.white,
          ),
        ),
      );

  static Widget _outlineBtn({
    required String label,
    required VoidCallback onTap,
    Color color = AppColors.primary,
  }) =>
      SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            side: BorderSide(color: color, width: 1.5),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: AppText(
            label,
            isButton: true,
            color: color,
          ),
        ),
      );

  static Widget _ghostBtn({
    required String label,
    required VoidCallback onTap,
  }) =>
      TextButton(
        onPressed: onTap,
        child: AppText(
          label,
          isButton: true,
          color: Colors.grey.shade500,
        ),
      );

  // ════════════════════════════════════════════════════
  // ── 1. EXIT APP DIALOG ───────────────────────────────
  // ════════════════════════════════════════════════════
  static Future<void> showExitDialog(BuildContext context) async {
    final shouldExit = await Get.dialog<bool>(
      _base(
        icon: Icons.exit_to_app_rounded,
        iconBg: const Color(0xFFFFF3E0),
        iconColor: AppColors.warning,
        title: 'exit_app_title'.tr,
        message: 'exit_app_message'.tr,
        emoji: '👋',
        actions: [
          _primaryBtn(
            label: 'exit_app'.tr,
            color: AppColors.warning,
            onTap: () => Get.back(result: true),
          ),
          const SizedBox(height: 8),
          _ghostBtn(
            label: 'stay'.tr,
            onTap: () => Get.back(result: false),
          ),
        ],
      ),
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.5),
    );
    if (shouldExit == true) SystemNavigator.pop();
  }

  // ════════════════════════════════════════════════════
  // ── 2. LOGOUT DIALOG ─────────────────────────────────
  // ════════════════════════════════════════════════════
  static Future<void> showLogoutDialog() async {
    await _show(
      _base(
        icon: Icons.logout_rounded,
        iconBg: AppColors.error.withValues(alpha: 0.1),
        iconColor: AppColors.error,
        title: 'logout_title'.tr,
        message: 'logout_message'.tr,
        emoji: '👋',
        actions: [
          _primaryBtn(
            label: 'logout'.tr,
            color: AppColors.error,
            onTap: () {
              Get.back();
              try {
                Get.find<AuthController>().logout();
              } catch (_) {
                Get.find<GuestService>().enterGuestMode();
              }
            },
          ),
          const SizedBox(height: 8),
          _ghostBtn(
            label: 'cancel'.tr,
            onTap: () => Get.back(),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════
  // ── 3. DELETE ACCOUNT DIALOG ─────────────────────────
  // ════════════════════════════════════════════════════
  static Future<void> showDeleteAccountDialog() async {
    final auth = Get.find<AuthController>();

    // ───────── Step 1 ─────────
    final confirmed = await Get.dialog<bool>(
      _base(
        icon: Icons.delete_forever_rounded,
        iconBg: AppColors.error.withValues(alpha: 0.1),
        iconColor: AppColors.error,
        title: 'delete_account_title'.tr,
        message: 'delete_account_message'.tr,
        emoji: '⚠️',
        actions: [
          _primaryBtn(
            label: 'yes_delete_account'.tr,
            color: AppColors.error,
            onTap: () => Get.back(result: true),
          ),
          const SizedBox(height: 8),
          _ghostBtn(
            label: 'cancel'.tr,
            onTap: () => Get.back(result: false),
          ),
        ],
      ),
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.5),
    );

    if (confirmed != true) return;

    // ───────── Step 2 ─────────
    // Show the final confirmation dialog with loading state
    await Get.dialog(
      GetBuilder<AuthController>(
        builder: (controller) {
          return PopScope(
            canPop: !controller.isDeleting,
            child: _base(
              icon: Icons.warning_amber_rounded,
              iconBg: const Color(0xFFFFF3E0),
              iconColor: AppColors.warning,
              title: 'are_you_sure_title'.tr,
              message: 'are_you_sure_message'.tr,
              emoji: '❗',
              actions: [
                // Delete Button with Loading State
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: controller.isDeleting
                        ? null
                        : () async {
                            // Call deleteAccount and handle the result
                            await controller.deleteAccount();
                            // The dialog will be closed automatically by the controller
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: controller.isDeleting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : AppText(
                            'delete_forever'.tr,
                            isButton: true,
                            color: Colors.white,
                          ),
                  ),
                ),
                const SizedBox(height: 8),

                // Keep Account Button
                _outlineBtn(
                  label: 'keep_account'.tr,
                  color: AppColors.primary,
                  onTap: controller.isDeleting
                      ? () {}
                      : () => Get.back(),
                ),
              ],
            ),
          );
        },
      ),
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.5),
    );
  }

  // ════════════════════════════════════════════════════
  // ── 4. LOGIN REQUIRED DIALOG ─────────────────────────
  // ════════════════════════════════════════════════════
  static void showLoginRequired({required String action}) {
    if (Get.isDialogOpen == true) return;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        elevation: 0,
        backgroundColor: Get.context != null 
            ? Theme.of(Get.context!).cardColor 
            : Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Close button ──
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),

              // ── Icon ──
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.success],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(height: 16),

              // ── Title ──
              AppText(
                'login_required_title'.tr,
                isTitle: true,
                color: Get.context != null 
                    ? Theme.of(Get.context!).colorScheme.onSurface 
                    : _dark,
              ),
              const SizedBox(height: 8),

              // ── Message ──
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    height: 1.6,
                  ),
                  children: [
                    TextSpan(
                      text: '${'login_required_message_start'.tr} ',
                    ),
                    TextSpan(
                      text: action,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: '\n${'login_required_message_end'.tr}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Login button ──
              _primaryBtn(
                label: 'login_to_continue'.tr,
                onTap: () {
                  Get.back();
                  Get.find<GuestService>().exitGuestMode();
                  Get.offAllNamed(AppRoutes.login);
                },
              ),
              const SizedBox(height: 10),

              // ── Signup button ──
              _outlineBtn(
                label: 'create_free_account'.tr,
                onTap: () {
                  Get.back();
                  Get.find<GuestService>().exitGuestMode();
                  Get.offAllNamed(AppRoutes.signup);
                },
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.5),
    );
  }

  // ════════════════════════════════════════════════════
  // ── 5. GENERIC CONFIRM DIALOG (reusable) ─────────────
  // ════════════════════════════════════════════════════
  static Future<bool> showConfirm({
    required String title,
    required String message,
    required IconData icon,
    Color iconColor = AppColors.primary,
    Color iconBg = AppColors.primary,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    Color confirmColor = AppColors.primary,
  }) async {
    // Apply opacity and translation inside the method
    final actualIconBg = iconBg.withValues(alpha: 0.1);
    final actualConfirmLabel = confirmLabel.tr;
    final actualCancelLabel = cancelLabel.tr;
    
    final result = await Get.dialog<bool>(
      _base(
        icon: icon,
        iconBg: actualIconBg,
        iconColor: iconColor,
        title: title,
        message: message,
        emoji: '',
        actions: [
          _primaryBtn(
            label: actualConfirmLabel,
            color: confirmColor,
            onTap: () => Get.back(result: true),
          ),
          const SizedBox(height: 8),
          _ghostBtn(
            label: actualCancelLabel,
            onTap: () => Get.back(result: false),
          ),
        ],
      ),
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.5),
    );
    return result ?? false;
  }
}