
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/auth_controllers.dart';
// import 'package:grocery_app/core/helpers/validators.dart';

// import 'package:grocery_app/shared/widgets/app_textField.dart';

// class SignupView extends StatefulWidget {
//   const SignupView({super.key});

//   @override
//   State<SignupView> createState() => _SignupViewState();
// }

// class _SignupViewState extends State<SignupView> {
//   final _nameCtrl = TextEditingController();
//   final _phoneCtrl = TextEditingController();
//   final _emailCtrl = TextEditingController();
//   final _passCtrl = TextEditingController();
//   final _confirmCtrl = TextEditingController();

//   final _nameFocus = FocusNode();
//   final _phoneFocus = FocusNode();
//   final _emailFocus = FocusNode();
//   final _passFocus = FocusNode();
//   final _confirmFocus = FocusNode();

//   // ── Keys to call .validate() on each field from submit ──
//   final _nameKey = GlobalKey<AppTextFieldState>();
//   final _phoneKey = GlobalKey<AppTextFieldState>();
//   final _emailKey = GlobalKey<AppTextFieldState>();
//   final _passKey = GlobalKey<AppTextFieldState>();
//   final _confirmKey = GlobalKey<AppTextFieldState>();

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     _nameFocus.dispose();
//     _phoneCtrl.dispose();
//     _phoneFocus.dispose();
//     _emailCtrl.dispose();
//     _emailFocus.dispose();
//     _passCtrl.dispose();
//     _passFocus.dispose();
//     _confirmCtrl.dispose();
//     _confirmFocus.dispose();
//     super.dispose();
//   }

//   bool _validateAll() {
//     final nameErr = _nameKey.currentState?.validate();
//     final phoneErr = _phoneKey.currentState?.validate();
//     final emailErr = _emailKey.currentState?.validate();
//     final passErr = _passKey.currentState?.validate();
//     final confirmErr = _confirmKey.currentState?.validate();

//     return nameErr == null &&
//         phoneErr == null &&
//         emailErr == null &&
//         passErr == null &&
//         confirmErr == null;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final ctrl = Get.put(AuthController());

//     return GestureDetector(
//       onTap: () => FocusScope.of(context).unfocus(),
//       behavior: HitTestBehavior.translucent,
//       child: Scaffold(
//         appBar: AppBar(
//           backgroundColor: Colors.transparent,
//           forceMaterialTransparency: true,
//           elevation: 0,
//           systemOverlayStyle: const SystemUiOverlayStyle(
//             statusBarColor: Colors.transparent,
//             statusBarIconBrightness: Brightness.dark,
//           ),
//           leading: GestureDetector(
//             onTap: () => Get.back(),
//             child: Container(
//               margin: const EdgeInsets.all(8),
//               decoration: const BoxDecoration(
//                 color: Color(0xFFF2F5F0),
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(Icons.arrow_back_ios_new,
//                   size: 18, color: Color(0xFF1A1A2E)),
//             ),
//           ),
//         ),
//         backgroundColor: const Color(0xFFF8F8F8),
//         body: SafeArea(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text('Create Account 🚀',
//                     style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
//                 const SizedBox(height: 8),
//                 Text('Sign up to start shopping',
//                     style: TextStyle(color: Colors.grey.shade600, fontSize: 15)),
//                 const SizedBox(height: 32),

//                 AppTextField(
//                   key: _nameKey,
//                   controller: _nameCtrl,
//                   label: 'Full Name',
//                   hint: 'Enter your full name',
//                   prefixIcon: Icons.person_outline_rounded,
//                   textCapitalization: TextCapitalization.words,
//                   validator: AppValidators.name,
//                   focusNode: _nameFocus,
//                   nextFocusNode: _phoneFocus,
//                 ),
//                 const SizedBox(height: 16),

//                 AppTextField(
//                   key: _phoneKey,
//                   controller: _phoneCtrl,
//                   label: 'Phone Number',
//                   hint: '03001234567',
//                   prefixIcon: Icons.phone_outlined,
//                   keyboardType: TextInputType.phone,
//                   inputFormatters: [
//                     FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
//                   ],
//                   validator: AppValidators.phone,
//                   focusNode: _phoneFocus,
//                   nextFocusNode: _emailFocus,
//                 ),
//                 const SizedBox(height: 16),

//                 AppTextField(
//                   key: _emailKey,
//                   controller: _emailCtrl,
//                   label: 'Email Address',
//                   hint: 'Enter your email',
//                   prefixIcon: Icons.email_outlined,
//                   keyboardType: TextInputType.emailAddress,
//                   validator: AppValidators.email,
//                   focusNode: _emailFocus,
//                   nextFocusNode: _passFocus,
//                 ),
//                 const SizedBox(height: 16),

//                 AppTextField(
//                   key: _passKey,
//                   controller: _passCtrl,
//                   label: 'Password',
//                   hint: 'Min 8 characters with letters & numbers',
//                   prefixIcon: Icons.lock_outline,
//                   isPassword: true,
//                   validator: AppValidators.password,
//                   focusNode: _passFocus,
//                   nextFocusNode: _confirmFocus,
//                 ),
//                 const SizedBox(height: 16),

//                 // ── Confirm password — re-validate live if user edits
//                 //    the password AFTER already typing a confirm value ──
//                 AppTextField(
//   key: _confirmKey,
//   controller: _confirmCtrl,
//   label: 'Confirm Password',
//   hint: 'Re-enter your password',
//   prefixIcon: Icons.lock_outline,
//   isPassword: true,
//   validator: (value) {
//     if (value == null || value.isEmpty) {
//       return 'Please confirm your password';
//     }

//     if (value != _passCtrl.text) {
//       return 'Passwords do not match';
//     }

//     return null;
//   },
//   focusNode: _confirmFocus,
//   textInputAction: TextInputAction.done,
// ),
//                 const SizedBox(height: 28),

//                 // ── Signup button ────────────────────────
//                 GetBuilder<AuthController>(
//                   builder: (c) => SizedBox(
//                     width: double.infinity,
//                     height: 56,
//                     child: ElevatedButton(
//                       onPressed: c.isLoading
//                           ? null
//                           : () {
//                               if (_validateAll()) {
//                                 c.signup(
//                                   name: _nameCtrl.text.trim(),
//                                   phone: _phoneCtrl.text.trim(),
//                                   email: _emailCtrl.text.trim(),
//                                   password: _passCtrl.text,
//                                 );
//                               }
//                             },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF4CAF50),
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(16)),
//                         elevation: 0,
//                       ),
//                       child: c.isLoading
//                           ? const SizedBox(
//                               width: 22,
//                               height: 22,
//                               child: CircularProgressIndicator(
//                                   color: Colors.white, strokeWidth: 2.5))
//                           : const Text('Create Account',
//                               style: TextStyle(
//                                   fontSize: 16, fontWeight: FontWeight.w700)),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 24),

//                 Row(
//                   children: [
//                     Expanded(child: Divider(color: Colors.grey.shade300)),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 14),
//                       child: Text('OR',
//                           style:
//                               TextStyle(color: Colors.grey.shade500, fontSize: 13)),
//                     ),
//                     Expanded(child: Divider(color: Colors.grey.shade300)),
//                   ],
//                 ),
//                 const SizedBox(height: 20),

//                 GetBuilder<AuthController>(
//                   builder: (c) => GestureDetector(
//                     onTap: c.isGoogleLoading ? null : () => c.signInWithGoogle(),
//                     child: Container(
//                       height: 56,
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(14),
//                         border: Border.all(color: Colors.grey.shade300),
//                       ),
//                       child: c.isGoogleLoading
//                           ? const Center(
//                               child: SizedBox(
//                                 width: 22,
//                                 height: 22,
//                                 child: CircularProgressIndicator(
//                                     color: Color(0xFF4CAF50), strokeWidth: 2.5),
//                               ),
//                             )
//                           : Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Image.network(
//                                   'https://cdn-icons-png.flaticon.com/512/281/281764.png',
//                                   width: 24,
//                                   height: 24,
//                                 ),
//                                 const SizedBox(width: 12),
//                                 const Text('Continue with Google',
//                                     style: TextStyle(
//                                         fontSize: 15,
//                                         fontWeight: FontWeight.w600,
//                                         color: Color(0xFF1A1A2E))),
//                               ],
//                             ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 24),

//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text('Already have an account?',
//                         style: TextStyle(color: Colors.grey.shade600)),
//                     TextButton(
//                       onPressed: () => Get.back(),
//                       child: const Text('Login',
//                           style: TextStyle(
//                               color: Color(0xFF4CAF50), fontWeight: FontWeight.w700)),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }




// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/auth_controllers.dart';
// import 'package:grocery_app/core/constants/app_colors.dart';
// import 'package:grocery_app/core/helpers/validators.dart';
// import 'package:grocery_app/core/theme/app_bar_extension.dart';
// import 'package:grocery_app/core/theme/app_colors.dart';
// import 'package:grocery_app/shared/widgets/app_text.dart';
// import 'package:grocery_app/shared/widgets/app_textField.dart';

// class SignupView extends StatefulWidget {
//   const SignupView({super.key});

//   @override
//   State<SignupView> createState() => _SignupViewState();
// }

// class _SignupViewState extends State<SignupView> {
//   final _nameCtrl = TextEditingController();
//   final _phoneCtrl = TextEditingController();
//   final _emailCtrl = TextEditingController();
//   final _passCtrl = TextEditingController();
//   final _confirmCtrl = TextEditingController();

//   final _nameFocus = FocusNode();
//   final _phoneFocus = FocusNode();
//   final _emailFocus = FocusNode();
//   final _passFocus = FocusNode();
//   final _confirmFocus = FocusNode();

//   final _nameKey = GlobalKey<AppTextFieldState>();
//   final _phoneKey = GlobalKey<AppTextFieldState>();
//   final _emailKey = GlobalKey<AppTextFieldState>();
//   final _passKey = GlobalKey<AppTextFieldState>();
//   final _confirmKey = GlobalKey<AppTextFieldState>();

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     _nameFocus.dispose();
//     _phoneCtrl.dispose();
//     _phoneFocus.dispose();
//     _emailCtrl.dispose();
//     _emailFocus.dispose();
//     _passCtrl.dispose();
//     _passFocus.dispose();
//     _confirmCtrl.dispose();
//     _confirmFocus.dispose();
//     super.dispose();
//   }

//   bool _validateAll() {
//     final nameErr = _nameKey.currentState?.validate();
//     final phoneErr = _phoneKey.currentState?.validate();
//     final emailErr = _emailKey.currentState?.validate();
//     final passErr = _passKey.currentState?.validate();
//     final confirmErr = _confirmKey.currentState?.validate();

//     return nameErr == null &&
//         phoneErr == null &&
//         emailErr == null &&
//         passErr == null &&
//         confirmErr == null;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final ctrl = Get.put(AuthController());

//     return GestureDetector(
//       onTap: () => FocusScope.of(context).unfocus(),
//       behavior: HitTestBehavior.translucent,
//       child: Scaffold(
//         appBar: AppBar(
//           backgroundColor: Colors.transparent,
//           forceMaterialTransparency: true,
//           elevation: 0,
//           systemOverlayStyle: context.statusBarStyle,
//           leading: GestureDetector(
//             onTap: () => Get.back(),
//             child: Container(
//               margin: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: theme.scaffoldBackgroundColor,
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.arrow_back_ios_new,
//                 size: 18,
//                 color: theme.colorScheme.onSurface,
//               ),
//             ),
//           ),
//         ),
//         backgroundColor: theme.scaffoldBackgroundColor,
//         body: SafeArea(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 AppText(
//                   'Create Account 🚀',
//                   isHeading: true,
//                   color: theme.colorScheme.onSurface,
//                 ),
//                 const SizedBox(height: 8),
//                 AppText(
//                   'Sign up to start shopping',
//                   isBody: true,
//                   color: Colors.grey.shade600,
//                 ),
//                 const SizedBox(height: 32),

//                 AppTextField(
//                   key: _nameKey,
//                   controller: _nameCtrl,
//                   label: 'Full Name',
//                   hint: 'Enter your full name',
//                   prefixIcon: Icons.person_outline_rounded,
//                   textCapitalization: TextCapitalization.words,
//                   validator: AppValidators.name,
//                   focusNode: _nameFocus,
//                   nextFocusNode: _phoneFocus,
//                 ),
//                 const SizedBox(height: 16),

//                 AppTextField(
//                   key: _phoneKey,
//                   controller: _phoneCtrl,
//                   label: 'Phone Number',
//                   hint: '03001234567',
//                   prefixIcon: Icons.phone_outlined,
//                   keyboardType: TextInputType.phone,
//                   inputFormatters: [
//                     FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
//                   ],
//                   validator: AppValidators.phone,
//                   focusNode: _phoneFocus,
//                   nextFocusNode: _emailFocus,
//                 ),
//                 const SizedBox(height: 16),

//                 AppTextField(
//                   key: _emailKey,
//                   controller: _emailCtrl,
//                   label: 'Email Address',
//                   hint: 'Enter your email',
//                   prefixIcon: Icons.email_outlined,
//                   keyboardType: TextInputType.emailAddress,
//                   validator: AppValidators.email,
//                   focusNode: _emailFocus,
//                   nextFocusNode: _passFocus,
//                 ),
//                 const SizedBox(height: 16),

//                 AppTextField(
//                   key: _passKey,
//                   controller: _passCtrl,
//                   label: 'Password',
//                   hint: 'Min 8 characters with letters & numbers',
//                   prefixIcon: Icons.lock_outline,
//                   isPassword: true,
//                   validator: AppValidators.password,
//                   focusNode: _passFocus,
//                   nextFocusNode: _confirmFocus,
//                 ),
//                 const SizedBox(height: 16),

//                 AppTextField(
//                   key: _confirmKey,
//                   controller: _confirmCtrl,
//                   label: 'Confirm Password',
//                   hint: 'Re-enter your password',
//                   prefixIcon: Icons.lock_outline,
//                   isPassword: true,
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return 'Please confirm your password';
//                     }
//                     if (value != _passCtrl.text) {
//                       return 'Passwords do not match';
//                     }
//                     return null;
//                   },
//                   focusNode: _confirmFocus,
//                   textInputAction: TextInputAction.done,
//                 ),
//                 const SizedBox(height: 28),

//                 // ── Signup button ────────────────────────
//                 GetBuilder<AuthController>(
//                   builder: (c) => SizedBox(
//                     width: double.infinity,
//                     height: 56,
//                     child: ElevatedButton(
//                       onPressed: c.isLoading
//                           ? null
//                           : () {
//                               if (_validateAll()) {
//                                 c.signup(
//                                   name: _nameCtrl.text.trim(),
//                                   phone: _phoneCtrl.text.trim(),
//                                   email: _emailCtrl.text.trim(),
//                                   password: _passCtrl.text,
//                                 );
//                               }
//                             },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColors.primary,
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(16)),
//                         elevation: 0,
//                       ),
//                       child: c.isLoading
//                           ? const SizedBox(
//                               width: 22,
//                               height: 22,
//                               child: CircularProgressIndicator(
//                                   color: Colors.white, strokeWidth: 2.5))
//                           : AppText(
//                               'Create Account',
//                               isButton: true,
//                               color: Colors.white,
//                             ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 24),

//                 _buildDivider(context),
//                 const SizedBox(height: 20),

//                 GetBuilder<AuthController>(
//                   builder: (c) => GestureDetector(
//                     onTap: c.isGoogleLoading ? null : () => c.signInWithGoogle(),
//                     child: Container(
//                       height: 56,
//                       decoration: BoxDecoration(
//                         color: theme.cardColor,
//                         borderRadius: BorderRadius.circular(14),
//                         border: Border.all(color: Colors.grey.shade300),
//                       ),
//                       child: c.isGoogleLoading
//                           ? const Center(
//                               child: SizedBox(
//                                 width: 22,
//                                 height: 22,
//                                 child: CircularProgressIndicator(
//                                     color: AppColors.primary, strokeWidth: 2.5),
//                               ),
//                             )
//                           : Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Image.network(
//                                   'https://cdn-icons-png.flaticon.com/512/281/281764.png',
//                                   width: 24,
//                                   height: 24,
//                                 ),
//                                 const SizedBox(width: 12),
//                                 AppText(
//                                   'Continue with Google',
//                                   isButton: true,
//                                   color: theme.colorScheme.onSurface,
//                                 ),
//                               ],
//                             ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 24),

//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     AppText(
//                       'Already have an account?',
//                       isBody: true,
//                       color: Colors.grey.shade600,
//                     ),
//                     TextButton(
//                       onPressed: () => Get.back(),
//                       child: AppText(
//                         'Login',
//                         isButton: true,
//                         color: AppColors.primary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildDivider(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(child: Divider(color: Colors.grey.shade300)),
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 14),
//           child: AppText(
//             'OR',
//             isCaption: true,
//             color: Colors.grey.shade500,
//           ),
//         ),
//         Expanded(child: Divider(color: Colors.grey.shade300)),
//       ],
//     );
//   }
// }





import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/validators.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/shared/widgets/app_textField.dart';

class SignupView extends StatefulWidget {
  const SignupView({super.key});

  @override
  State<SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<SignupView> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passFocus = FocusNode();
  final _confirmFocus = FocusNode();

  final _nameKey = GlobalKey<AppTextFieldState>();
  final _phoneKey = GlobalKey<AppTextFieldState>();
  final _emailKey = GlobalKey<AppTextFieldState>();
  final _passKey = GlobalKey<AppTextFieldState>();
  final _confirmKey = GlobalKey<AppTextFieldState>();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nameFocus.dispose();
    _phoneCtrl.dispose();
    _phoneFocus.dispose();
    _emailCtrl.dispose();
    _emailFocus.dispose();
    _passCtrl.dispose();
    _passFocus.dispose();
    _confirmCtrl.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  bool _validateAll() {
    final nameErr = _nameKey.currentState?.validate();
    final phoneErr = _phoneKey.currentState?.validate();
    final emailErr = _emailKey.currentState?.validate();
    final passErr = _passKey.currentState?.validate();
    final confirmErr = _confirmKey.currentState?.validate();

    return nameErr == null &&
        phoneErr == null &&
        emailErr == null &&
        passErr == null &&
        confirmErr == null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ctrl = Get.put(AuthController());

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          forceMaterialTransparency: true,
          elevation: 0,
          systemOverlayStyle: context.statusBarStyle,
          leading: GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 18,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  'create_account'.tr,
                  isHeading: true,
                  color: theme.colorScheme.onSurface,
                ),
                const SizedBox(height: 8),
                AppText(
                  'signup_sub'.tr,
                  isBody: true,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(height: 32),

                AppTextField(
                  key: _nameKey,
                  controller: _nameCtrl,
                  label: 'full_name'.tr,
                  hint: 'name_hint'.tr,
                  prefixIcon: Icons.person_outline_rounded,
                  textCapitalization: TextCapitalization.words,
                  validator: AppValidators.name,
                  focusNode: _nameFocus,
                  nextFocusNode: _phoneFocus,
                ),
                const SizedBox(height: 16),

                AppTextField(
                  key: _phoneKey,
                  controller: _phoneCtrl,
                  label: 'phone'.tr,
                  hint: 'phone_hint'.tr,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                  ],
                  validator: AppValidators.phone,
                  focusNode: _phoneFocus,
                  nextFocusNode: _emailFocus,
                ),
                const SizedBox(height: 16),

                AppTextField(
                  key: _emailKey,
                  controller: _emailCtrl,
                  label: 'email'.tr,
                  hint: 'email_hint'.tr,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: AppValidators.email,
                  focusNode: _emailFocus,
                  nextFocusNode: _passFocus,
                ),
                const SizedBox(height: 16),

                AppTextField(
                  key: _passKey,
                  controller: _passCtrl,
                  label: 'password'.tr,
                  hint: 'password_hint_signup'.tr,
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  validator: AppValidators.password,
                  focusNode: _passFocus,
                  nextFocusNode: _confirmFocus,
                ),
                const SizedBox(height: 16),

                AppTextField(
                  key: _confirmKey,
                  controller: _confirmCtrl,
                  label: 'confirm_password'.tr,
                  hint: 'confirm_pass_hint'.tr,
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'confirm_password_required'.tr;
                    }
                    if (value != _passCtrl.text) {
                      return 'passwords_do_not_match'.tr;
                    }
                    return null;
                  },
                  focusNode: _confirmFocus,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 28),

                // ── Signup button ────────────────────────
                GetBuilder<AuthController>(
                  builder: (c) => SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: c.isLoading
                          ? null
                          : () {
                              if (_validateAll()) {
                                c.signup(
                                  name: _nameCtrl.text.trim(),
                                  phone: _phoneCtrl.text.trim(),
                                  email: _emailCtrl.text.trim(),
                                  password: _passCtrl.text,
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: c.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.5))
                          : AppText(
                              'create_account'.tr,
                              isButton: true,
                              color: Colors.white,
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                _buildDivider(context),
                const SizedBox(height: 20),

                GetBuilder<AuthController>(
                  builder: (c) => GestureDetector(
                    onTap: c.isGoogleLoading ? null : () => c.signInWithGoogle(),
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: c.isGoogleLoading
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
                                Image.network(
                                  'https://cdn-icons-png.flaticon.com/512/281/281764.png',
                                  width: 24,
                                  height: 24,
                                ),
                                const SizedBox(width: 12),
                                AppText(
                                  'google_signin'.tr,
                                  isButton: true,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppText(
                      'have_account'.tr,
                      isBody: true,
                      color: Colors.grey.shade600,
                    ),
                    TextButton(
                      onPressed: () => Get.back(),
                      child: AppText(
                        'login'.tr,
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

  Widget _buildDivider(BuildContext context) {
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
}