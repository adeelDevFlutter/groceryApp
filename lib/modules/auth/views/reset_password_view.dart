// lib/modules/auth/views/reset_password_view.dart
//
// RESET PASSWORD — Fix 21 (muse branch).
//
// MASLA: Google se login karne wale user ka Appwrite account pehle
// se bana hua ho aur is device par password save na ho (doosra
// phone / dobara install) to Appwrite session nahi banta aur order
// ruk jata hai. signInWithGoogle us waqt khud-ba-khud recovery
// email bhej deta hai.
//
// HAL (is screen se): email wale link par click karne se app deep
// link se khulti hai (appwrite-callback-<project-id>://
// reset-password?userId=...&secret=...) aur ye screen khulti hai.
// User naya password lagata hai — AppwriteAuthService.
// completeRecovery se Appwrite password badalta hai, session ban
// jata hai, aur Firebase ka password bhi usi naye par sync ho jata
// hai (email users; Google users ka Firebase password hota hi nahi).
// Link 1 ghante mein expire hota hai — phir dobara email mangwani
// parti hai ("Send the email again").
//
// DESIGN: naya design system NAHI — ChangePasswordView wala hi
// style hai (transparent AppBar + AppBackButton, label + filled
// TextFormField radius 14, primary->success gradient button).

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/appBackButton.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key});

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final AuthController _authCtrl = Get.find<AuthController>();

  final _formKey = GlobalKey<FormState>();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _showNew = false;
  bool _showConfirm = false;
  bool _isLoading = false;
  bool _isResending = false;

  /// Screen par dikhane wala note (invalid link / Firebase sync
  /// na hona) — khamoshi se snackbar par na chhodo.
  String? _infoText;
  bool _isError = false;

  late final String _userId;
  late final String _secret;

  /// Email link mein nahi aata — Firebase se logged-in user se lo
  /// (recovery aksar usi waqt hoti hai jab user Firebase se login
  /// hai). Resend ke liye chahiye; na mile to resend nahi hoga.
  String? get _email {
    final args = Get.arguments;
    if (args is Map && args['email'] is String) {
      final e = (args['email'] as String).trim();
      if (e.isNotEmpty) return e;
    }
    return FirebaseAuth.instance.currentUser?.email;
  }

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    _userId = args is Map ? (args['userId'] as String? ?? '') : '';
    _secret = args is Map ? (args['secret'] as String? ?? '') : '';
    if (_userId.isEmpty || _secret.isEmpty) {
      // Deep link ke baghair khuli ho (ya link kharab ho) — user
      // ko saaf batao, khaali form mat dikhao.
      _infoText = 'reset_password_invalid'.tr;
      _isError = true;
    }
  }

  @override
  void dispose() {
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────
  // SUBMIT
  // ─────────────────────────────────────────────────────────────
  Future<void> _submit() async {
    if (_userId.isEmpty || _secret.isEmpty) return;
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _infoText = null;
    });

    final result = await _authCtrl.completeAppwriteRecovery(
      userId: _userId,
      secret: _secret,
      newPassword: _newCtrl.text.trim(),
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    // ── Link ghalat / expire ──
    if (!result.ok) {
      setState(() {
        _infoText = result.invalidLink
            ? 'reset_password_invalid'.tr
            : 'reset_password_failed'.tr;
        _isError = true;
      });
      return;
    }

    // ── Kamyab ──
    WidgetHelpers.successSnackbar(
      'auth_success'.tr,
      'reset_password_success'.tr,
    );

    // Firebase sync na hua ho to user ko batao — order phir bhi
    // chalega (Appwrite session ban gaya hai), lekin login wala
    // password alag reh gaya hai.
    if (!result.firebaseSynced) {
      setState(() {
        _infoText = 'reset_password_firebase_note'.tr;
        _isError = false;
      });
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
    }

    // Firebase se login hai to home, warna login screen — user ko
    // dobara login nahi karna pare, session pehle hi ban gaya hai.
    if (FirebaseAuth.instance.currentUser != null) {
      Get.offAllNamed(AppRoutes.navigation);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // RESEND — dobara recovery email bhejo
  // ─────────────────────────────────────────────────────────────
  Future<void> _resend() async {
    final email = _email;
    if (email == null || email.isEmpty) {
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        'change_password_not_logged_in'.tr,
      );
      return;
    }
    setState(() => _isResending = true);
    final sent = await _authCtrl.resendAppwriteRecoveryEmail(email);
    if (!mounted) return;
    setState(() => _isResending = false);
    if (sent) {
      WidgetHelpers.successSnackbar(
        'auth_success'.tr,
        'reset_password_resent'.tr,
      );
    } else {
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        'reset_password_failed'.tr,
      );
    }
  }

  // ─────────────────────────────────────────────────────────────
  // PASSWORD FIELD (ChangePasswordView wala style)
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
    final linkOk = _userId.isNotEmpty && _secret.isNotEmpty;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle: context.statusBarStyle,
        title: AppText(
          'reset_password_title'.tr,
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
                        'reset_password_guide'.tr,
                        isBody: true,
                        color: theme.colorScheme.onSurface,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              if (linkOk) ...[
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
                    // Appwrite ko kam se kam 8 chahiye.
                    if (v.trim().length < 8) {
                      return 'change_password_min_length'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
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
              ],

              // ─────────────────────
              // INFO / ERROR NOTE
              // ─────────────────────
              if (_infoText != null) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: (_isError ? AppColors.error : AppColors.primary)
                        .withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: (_isError
                              ? AppColors.error
                              : AppColors.primary)
                          .withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _isError
                            ? Icons.error_outline_rounded
                            : Icons.info_outline_rounded,
                        color: _isError
                            ? AppColors.error
                            : AppColors.primary,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppText(
                          _infoText!,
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
              // SET BUTTON
              // ─────────────────────
              if (linkOk)
                GestureDetector(
                  onTap: _isLoading ? null : _submit,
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
                              'reset_password_button'.tr,
                              isButton: true,
                              color: Colors.white,
                              style: const TextStyle(
                                letterSpacing: 0.3,
                              ),
                            ),
                    ),
                  ),
                ),

              // ─────────────────────
              // RESEND EMAIL
              // ─────────────────────
              const SizedBox(height: 20),
              Center(
                child: TextButton(
                  onPressed: _isResending ? null : _resend,
                  child: _isResending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : AppText(
                          'reset_password_resend'.tr,
                          isButton: true,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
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
