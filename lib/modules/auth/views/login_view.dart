import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/validators.dart';
import 'package:grocery_app/core/services/credentials_storage.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/shared/widgets/app_textField.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _rememberMe = false;
  final _emailKey = GlobalKey<AppTextFieldState>();
  final _passwordKey = GlobalKey<AppTextFieldState>();

  @override
  void initState() {
    super.initState();
    _prefillIfSaved();
  }

  void _prefillIfSaved() {
    final saved = CredentialsStorage.getSaved();
    if (saved != null) {
      _emailCtrl.text = saved['email']!;
      _passwordCtrl.text = saved['password']!;
      _rememberMe = true;
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = Get.put(AuthController());

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          forceMaterialTransparency: true,
          elevation: 0,
          systemOverlayStyle: context.statusBarStyle,
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // ── Header ─────────────────────────────────
                AppText(
                  'welcome_back'.tr,
                  isHeading: true,
                  color: theme.colorScheme.onSurface,
                ),
                const SizedBox(height: 8),
                AppText(
                  'login_sub'.tr,
                  isBody: true,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(height: 36),

                // ── Email ──────────────────────────────────
                AppTextField(
                  key: _emailKey,
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailCtrl,
                  label: 'email'.tr,
                  hint: 'email_hint'.tr,
                  prefixIcon: Icons.email_outlined,
                  validator: AppValidators.email,
                ),
                const SizedBox(height: 16),

                AppTextField(
                  key: _passwordKey,
                  controller: _passwordCtrl,
                  label: 'password'.tr,
                  hint: 'password_hint'.tr,
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  suffix: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.grey,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscure = !_obscure;
                      });
                    },
                  ),
                  validator: AppValidators.password,
                ),
                const SizedBox(height: 16),

                // ── Remember Me + Forgot Password ──────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Checkbox side
                    GestureDetector(
                      onTap: () async {
                        final newValue = !_rememberMe;
                        setState(() => _rememberMe = newValue);
                        if (!newValue) {
                          await CredentialsStorage.clear();
                        }
                      },
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: _rememberMe
                                  ? AppColors.primary
                                  : theme.cardColor,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _rememberMe
                                    ? AppColors.primary
                                    : Colors.grey.shade400,
                                width: 1.5,
                              ),
                            ),
                            child: _rememberMe
                                ? const Icon(Icons.check_rounded,
                                    size: 14, color: Colors.white)
                                : null,
                          ),
                          const SizedBox(width: 8),
                          AppText(
                            'remember_me'.tr,
                            isCaption: true,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade700,
                          ),
                        ],
                      ),
                    ),

                    // Forgot password side
                    GestureDetector(
                      onTap: () => _showForgotPassword(context, controller),
                      child: AppText(
                        'forgot_password'.tr,
                        isCaption: true,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // ── Login button ───────────────────────────
                GetBuilder<AuthController>(
                  builder: (ctrl) => SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: ctrl.isLoading
                          ? null
                          : () {
                              final emailError =
                                  _emailKey.currentState?.validate();
                              final passwordError =
                                  _passwordKey.currentState?.validate();

                              if (emailError != null || passwordError != null) {
                                return;
                              }

                              ctrl.login(
                                email: _emailCtrl.text.trim(),
                                password: _passwordCtrl.text,
                                rememberMe: _rememberMe,
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: ctrl.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.5),
                            )
                          : AppText(
                              'login'.tr,
                              isButton: true,
                              color: Colors.white,
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Guest mode button ──────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: () => Get.find<GuestService>().enterGuestMode(),
                    icon: const Icon(Icons.person_outline_rounded,
                        color: AppColors.primary, size: 20),
                    label: AppText(
                      'guest_mode'.tr,
                      isButton: true,
                      color: AppColors.primary,
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary, width: 1.5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Divider ────────────────────────────────
                _buildDivider(context),
                const SizedBox(height: 20),

                // ── Google button ──────────────────────────
                GetBuilder<AuthController>(
                  builder: (ctrl) => _socialButton(
                    context,
                    text: 'google_signin'.tr,
                    // FIX 36: Google "G" logo ab local asset hai
                    // (assets/images/google_logo.svg) — pehle flaticon
                    // CDN se aata tha aur device par TLS fail ho jata
                    // tha, logo dikhta hi nahi tha.
                    image: 'assets/images/google_logo.svg',
                    loading: ctrl.isGoogleLoading,
                    onTap: ctrl.isGoogleLoading
                        ? null
                        : () => ctrl.signInWithGoogle(),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Signup link ────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppText(
                      'no_account'.tr,
                      isBody: true,
                      color: Colors.grey.shade600,
                    ),
                    TextButton(
                      onPressed: () => Get.toNamed('/signup'),
                      child: AppText(
                        'signup'.tr,
                        isButton: true,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── HELPERS ──────────────────────────────────────────────────
  Widget _buildDivider(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.grey.shade300)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: AppText(
            'or'.tr,
            isCaption: true,
            color: Colors.grey.shade500,
          ),
        ),
        Expanded(child: Divider(color: Colors.grey.shade300)),
      ],
    );
  }

  Widget _socialButton(
    BuildContext context, {
    required String text,
    required String image,
    required bool loading,
    required VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: loading
            ? const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      color: AppColors.primary, strokeWidth: 2.5),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // FIX 36: logo local SVG asset hai (CDN nahi) —
                  // flutter_svg pehle se pubspec mein hai.
                  SvgPicture.asset(image, width: 24, height: 24),
                  const SizedBox(width: 12),
                  // FIX 36: Urdu (Noto Nastaliq) ya bari device font
                  // par button text Row se 268px overflow kar jata
                  // tha — Flexible + ellipsis se text jagah ke
                  // andar rehta hai, button hamesha poora dikhta hai.
                  Flexible(
                    child: AppText(
                      text,
                      isButton: true,
                      color: theme.colorScheme.onSurface,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ── FORGOT PASSWORD ──────────────────────────────────────────
  void _showForgotPassword(BuildContext context, AuthController ctrl) {
    final emailCtrl = TextEditingController();
    bool sending = false;
    bool sent = false;
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) => GestureDetector(
          onTap: () => FocusScope.of(ctx).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: Container(
            padding: EdgeInsets.fromLTRB(
                24, 8, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.lock_reset_rounded,
                      color: AppColors.primary, size: 30),
                ),
                const SizedBox(height: 16),
                AppText(
                  'reset_password'.tr,
                  isHeading: true,
                  color: theme.colorScheme.onSurface,
                ),
                const SizedBox(height: 8),
                AppText(
                  sent
                      ? 'reset_link_sent_sub'.tr
                      : 'reset_password_sub'.tr,
                  isBody: true,
                  color: Colors.grey.shade600,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                if (!sent) ...[
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                    ),
                    decoration: InputDecoration(
                      hintText: 'email_hint'.tr,
                      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                      prefixIcon: const Icon(Icons.email_outlined,
                          color: Colors.grey, size: 20),
                      filled: true,
                      fillColor: theme.scaffoldBackgroundColor,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 1.5)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: sending
                          ? null
                          : () async {
                              if (emailCtrl.text.trim().isEmpty) {
                                Get.snackbar(
                                  'error'.tr, 
                                  'email_required'.tr,
                                  backgroundColor: AppColors.error,
                                  colorText: Colors.white,
                                  snackPosition: SnackPosition.BOTTOM,
                                  margin: const EdgeInsets.all(16),
                                  borderRadius: 12,
                                );
                                return;
                              }
                              setSheetState(() => sending = true);
                              await ctrl.resetPassword(emailCtrl.text.trim());
                              setSheetState(() {
                                sending = false;
                                sent = true;
                              });
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: sending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.5))
                          : AppText(
                              'send_reset'.tr,
                              isButton: true,
                              color: Colors.white,
                            ),
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            color: AppColors.primary, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppText(
                            'reset_link_sent'.tr,
                            isCaption: true,
                            fontWeight: FontWeight.w600,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: AppText(
                        'back_to_login'.tr,
                        isButton: true,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: AppText(
                    'cancel'.tr,
                    isButton: true,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}