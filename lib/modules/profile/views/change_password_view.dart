// lib/modules/profile/views/change_password_view.dart
//
// CHANGE PASSWORD — Fix 18 (muse branch).
//
// MASLA: Firebase se "forgot password" email se reset karne par app
// ko naya password nazar nahi aata, is liye Appwrite ka password
// purana reh jata hai — logout / naye phone par Appwrite session
// nahi banta aur order ruk jata hai.
//
// HAL (is screen se): user khud, app ke andar, dono ka password ek
// saath ek hi naye password par badal deta hai
// (AuthController.changePassword: Firebase pehle, Appwrite phir,
// Appwrite na badle to Firebase wapas purane par — rollback).
//
// SCREEN (Aadi ki marzi): sirf 2 fields — New Password + Confirm
// Password. Purana password field NAHI hai; purana sirf tab manga
// jata hai jab Firebase dobara login mange ya Appwrite purana
// password mange (ek dafa ka dialog).
//
// DESIGN: naya design system NAHI — EditProfileView / FaqsView wala
// hi style hai (transparent AppBar + AppBackButton, label + filled
// TextFormField radius 14, primary->success gradient button).

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/appBackButton.dart';

class ChangePasswordView extends StatefulWidget {
  const ChangePasswordView({super.key});

  @override
  State<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<ChangePasswordView> {
  final AuthController _authCtrl = Get.find<AuthController>();

  final _formKey = GlobalKey<FormState>();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _showNew = false;
  bool _showConfirm = false;
  bool _isLoading = false;

  /// Aadha kaam ho jaye to user ko screen par hi saaf dikhao —
  /// khamoshi se snackbar par na chhodo.
  String? _errorText;

  @override
  void dispose() {
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────
  // SUBMIT
  // ─────────────────────────────────────────────────────────────
  Future<void> _submit({String? oldPassword}) async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    final result = await _authCtrl.changePassword(
      newPassword: _newCtrl.text.trim(),
      oldPassword: oldPassword,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    // ── Dono badal gaye ──
    if (result.success) {
      _newCtrl.clear();
      _confirmCtrl.clear();
      WidgetHelpers.successSnackbar(
        'auth_success'.tr,
        'change_password_success'.tr,
      );
      Get.back();
      return;
    }

    // ── Firebase ne dobara login manga ──
    if (result.needsReauth) {
      final oldPw = await _askOldPassword(
        titleKey: 'change_password_reauth_title',
        messageKey: 'change_password_reauth_message',
      );
      if (oldPw != null && oldPw.isNotEmpty) {
        await _submit(oldPassword: oldPw);
      }
      return;
    }

    // ── Appwrite ko purana password chahiye ──
    if (result.needsOldPassword) {
      final oldPw = await _askOldPassword(
        titleKey: 'change_password_old_title',
        messageKey: 'change_password_old_message',
      );
      if (oldPw != null && oldPw.isNotEmpty) {
        await _submit(oldPassword: oldPw);
      }
      return;
    }

    // ── Aik badla, doosra nahi / dono fail ──
    setState(() {
      _errorText = result.partial
          ? 'change_password_partial'.tr
          : 'change_password_failed'.tr;
    });
  }

  /// Purana password ek dafa mangne wala dialog — wahi style jo
  /// AuthController ke delete-account wale re-auth dialog ka hai.
  /// Cancel par null, confirm par likha hua password.
  Future<String?> _askOldPassword({
    required String titleKey,
    required String messageKey,
  }) async {
    final oldCtrl = TextEditingController();
    bool obscure = true;

    final entered = await Get.dialog<String>(
      StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: AppText(
            titleKey.tr,
            isTitle: true,
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(
                messageKey.tr,
                isBody: true,
                color: Colors.grey,
                fontSize: 13,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: oldCtrl,
                obscureText: obscure,
                decoration: InputDecoration(
                  hintText: 'change_password_old_label'.tr,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () =>
                        setDialogState(() => obscure = !obscure),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: AppText(
                'auth_cancel'.tr,
                isButton: true,
                color: Colors.grey,
              ),
            ),
            TextButton(
              onPressed: () => Get.back(result: oldCtrl.text.trim()),
              child: AppText(
                'change_password_button'.tr,
                isButton: true,
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );

    oldCtrl.dispose();
    return entered;
  }

  // ─────────────────────────────────────────────────────────────
  // PASSWORD FIELD (EditProfileView wala style)
  // ─────────────────────────────────────────────────────────────
  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool showPassword,
    required VoidCallback onToggleVisibility,
    String? Function(String?)? validator,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          label,
          isCaption: true,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
          style: const TextStyle(letterSpacing: 0.5),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: !showPassword,
          validator: validator,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
          decoration: InputDecoration(
            hintText: 'change_password_hint_new'.tr,
            hintStyle: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Colors.grey.shade400,
            ),
            prefixIcon: const Padding(
              padding: EdgeInsets.only(left: 12, right: 12),
              child: Icon(
                Icons.lock_outline_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 0,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                showPassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: Colors.grey.shade500,
                size: 20,
              ),
              onPressed: onToggleVisibility,
            ),
            filled: true,
            fillColor: theme.cardColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: Colors.grey.shade200,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle: context.statusBarStyle,
        title: AppText(
          'change_password'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        leading: const AppBackButton(),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─────────────────────
              // GUIDELINE CARD
              // User khud kar le — 2-3 lines, koi khaput nahi.
              // ─────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppText(
                        'change_password_guide'.tr,
                        isBody: true,
                        color: theme.colorScheme.onSurface,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ─────────────────────
              // NEW PASSWORD
              // ─────────────────────
              _buildPasswordField(
                controller: _newCtrl,
                label: 'change_password_new'.tr,
                showPassword: _showNew,
                onToggleVisibility: () =>
                    setState(() => _showNew = !_showNew),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'change_password_required'.tr;
                  }
                  // Appwrite ko kam se kam 8 chahiye (Firebase ko 6)
                  // — dono ke liye 8 rakha hai.
                  if (v.trim().length < 8) {
                    return 'change_password_min_length'.tr;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // ─────────────────────
              // CONFIRM PASSWORD
              // ─────────────────────
              _buildPasswordField(
                controller: _confirmCtrl,
                label: 'change_password_confirm'.tr,
                showPassword: _showConfirm,
                onToggleVisibility: () =>
                    setState(() => _showConfirm = !_showConfirm),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'change_password_required'.tr;
                  }
                  if (v.trim() != _newCtrl.text.trim()) {
                    return 'change_password_mismatch'.tr;
                  }
                  return null;
                },
              ),

              // ─────────────────────
              // PARTIAL-FAILURE NOTE
              // ─────────────────────
              if (_errorText != null) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppText(
                          _errorText!,
                          isBody: true,
                          color: theme.colorScheme.onSurface,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 40),

              // ─────────────────────
              // CHANGE BUTTON
              // (EditProfileView wala gradient button)
              // ─────────────────────
              GestureDetector(
                onTap: _isLoading ? null : () => _submit(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isLoading
                          ? [
                              Colors.grey.shade300,
                              Colors.grey.shade300,
                            ]
                          : [
                              AppColors.primary,
                              AppColors.success,
                            ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: _isLoading
                        ? []
                        : [
                            BoxShadow(
                              color: AppColors.primary.withValues(
                                alpha: 0.35,
                              ),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                  ),
                  child: Center(
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : AppText(
                            'change_password_button'.tr,
                            isButton: true,
                            color: Colors.white,
                            style: const TextStyle(
                              letterSpacing: 0.3,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
