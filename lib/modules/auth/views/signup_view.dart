



// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/auth_controllers.dart';

// class SignupView extends StatefulWidget {
//   SignupView({super.key});

//   @override
//   State<SignupView> createState() => _SignupViewState();
// }

// class _SignupViewState extends State<SignupView> {
//   final _nameCtrl            = TextEditingController();
//   final _phoneCtrl           = TextEditingController();
//   final _emailCtrl           = TextEditingController();
//   final _passwordCtrl        = TextEditingController();
//   final _confirmPasswordCtrl = TextEditingController();
//   bool _obscurePass          = true;
//   bool _obscureConfirm       = true;

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     _phoneCtrl.dispose();
//     _emailCtrl.dispose();
//     _passwordCtrl.dispose();
//     _confirmPasswordCtrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.put(AuthController());

//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         forceMaterialTransparency: true,
//         elevation: 0,
//         systemOverlayStyle: const SystemUiOverlayStyle(
//           statusBarColor: Colors.transparent,
//           statusBarIconBrightness: Brightness.dark,
//         ),
//         leading: GestureDetector(
//           onTap: () => Get.back(),
//           child: Container(
//             margin: const EdgeInsets.all(8),
//             decoration: const BoxDecoration(
//               color: Color(0xFFF2F5F0),
//               shape: BoxShape.circle,
//             ),
//             child: const Icon(Icons.arrow_back_ios_new,
//                 size: 18, color: Color(0xFF1A1A2E)),
//           ),
//         ),
//       ),
//       backgroundColor: const Color(0xFFF8F8F8),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // ── Header ─────────────────────────────────
//               const Text('Create Account 🚀',
//                   style: TextStyle(
//                       fontSize: 32, fontWeight: FontWeight.w800)),
//               const SizedBox(height: 8),
//               Text('Sign up to start shopping',
//                   style: TextStyle(
//                       color: Colors.grey.shade600, fontSize: 15)),
//               const SizedBox(height: 32),

//               // ── Fields ──────────────────────────────────
//               _buildLabel('Full Name'),
//               const SizedBox(height: 8),
//               _buildTextField(
//                 controller: _nameCtrl,
//                 hint:       'Enter your full name',
//                 icon:       Icons.person_outline_rounded,
//                 textCapitalization: TextCapitalization.words,
//               ),
//               const SizedBox(height: 16),

//               _buildLabel('Phone Number'),
//               const SizedBox(height: 8),
//               _buildTextField(
//                 controller:   _phoneCtrl,
//                 hint:         '03001234567',
//                 icon:         Icons.phone_outlined,
//                 keyboardType: TextInputType.phone,
//                 inputFormatters: [
//                   FilteringTextInputFormatter.allow(
//                       RegExp(r'[0-9+]')),
//                 ],
//               ),
//               const SizedBox(height: 16),

//               _buildLabel('Email Address'),
//               const SizedBox(height: 8),
//               _buildTextField(
//                 controller:   _emailCtrl,
//                 hint:         'Enter your email',
//                 icon:         Icons.email_outlined,
//                 keyboardType: TextInputType.emailAddress,
//               ),
//               const SizedBox(height: 16),

//               _buildLabel('Password'),
//               const SizedBox(height: 8),
//               _buildTextField(
//                 controller: _passwordCtrl,
//                 hint:       'Min 8 characters',
//                 icon:       Icons.lock_outline,
//                 obscure:    _obscurePass,
//                 suffix: IconButton(
//                   icon: Icon(
//                     _obscurePass
//                         ? Icons.visibility_outlined
//                         : Icons.visibility_off_outlined,
//                     color: Colors.grey, size: 20,
//                   ),
//                   onPressed: () =>
//                       setState(() => _obscurePass = !_obscurePass),
//                 ),
//               ),
//               const SizedBox(height: 16),

//               _buildLabel('Confirm Password'),
//               const SizedBox(height: 8),
//               _buildTextField(
//                 controller: _confirmPasswordCtrl,
//                 hint:       'Re-enter your password',
//                 icon:       Icons.lock_outline,
//                 obscure:    _obscureConfirm,
//                 suffix: IconButton(
//                   icon: Icon(
//                     _obscureConfirm
//                         ? Icons.visibility_outlined
//                         : Icons.visibility_off_outlined,
//                     color: Colors.grey, size: 20,
//                   ),
//                   onPressed: () => setState(
//                       () => _obscureConfirm = !_obscureConfirm),
//                 ),
//               ),
//               const SizedBox(height: 28),

//               // ── Signup button ──────────────────────────
//               GetBuilder<AuthController>(
//                 builder: (ctrl) => SizedBox(
//                   width: double.infinity,
//                   height: 56,
//                   child: ElevatedButton(
//                     onPressed: ctrl.isLoading
//                         ? null
//                         : () {
//                             if (_passwordCtrl.text !=
//                                 _confirmPasswordCtrl.text) {
//                               Get.snackbar(
//                                 'Passwords don\'t match',
//                                 'Please make sure both passwords are the same',
//                                 backgroundColor:
//                                     const Color(0xFFE53935),
//                                 colorText: Colors.white,
//                                 snackPosition: SnackPosition.BOTTOM,
//                                 margin: const EdgeInsets.all(16),
//                                 borderRadius: 12,
//                               );
//                               return;
//                             }
//                             if (_passwordCtrl.text.length < 8) {
//                               Get.snackbar(
//                                 'Weak Password',
//                                 'Password must be at least 8 characters',
//                                 backgroundColor:
//                                     const Color(0xFFFF9800),
//                                 colorText: Colors.white,
//                                 snackPosition: SnackPosition.BOTTOM,
//                                 margin: const EdgeInsets.all(16),
//                                 borderRadius: 12,
//                               );
//                               return;
//                             }
//                             ctrl.signup(
//                               name:     _nameCtrl.text.trim(),
//                               phone:    _phoneCtrl.text.trim(),
//                               email:    _emailCtrl.text.trim(),
//                               password: _passwordCtrl.text,
//                             );
//                           },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF4CAF50),
//                       foregroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(16)),
//                       elevation: 0,
//                     ),
//                     child: ctrl.isLoading
//                         ? const SizedBox(
//                             width: 22, height: 22,
//                             child: CircularProgressIndicator(
//                                 color: Colors.white,
//                                 strokeWidth: 2.5))
//                         : const Text('Create Account',
//                             style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w700)),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),

//               // ── Divider ────────────────────────────────
//               Row(
//                 children: [
//                   Expanded(
//                       child: Divider(color: Colors.grey.shade300)),
//                   Padding(
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 14),
//                     child: Text('OR',
//                         style: TextStyle(
//                             color: Colors.grey.shade500,
//                             fontSize: 13)),
//                   ),
//                   Expanded(
//                       child: Divider(color: Colors.grey.shade300)),
//                 ],
//               ),
//               const SizedBox(height: 20),

//               // ── Google button ──────────────────────────
//               GetBuilder<AuthController>(
//                 builder: (ctrl) => GestureDetector(
//                   onTap: ctrl.isGoogleLoading
//                       ? null
//                       : () => ctrl.signInWithGoogle(),
//                   child: Container(
//                     height: 56,
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(14),
//                       border: Border.all(
//                           color: Colors.grey.shade300),
//                     ),
//                     child: ctrl.isGoogleLoading
//                         ? const Center(
//                             child: SizedBox(
//                               width: 22, height: 22,
//                               child: CircularProgressIndicator(
//                                   color: Color(0xFF4CAF50),
//                                   strokeWidth: 2.5),
//                             ),
//                           )
//                         : Row(
//                             mainAxisAlignment:
//                                 MainAxisAlignment.center,
//                             children: [
//                               Image.network(
//                                 'https://cdn-icons-png.flaticon.com/512/281/281764.png',
//                                 width: 24, height: 24,
//                               ),
//                               const SizedBox(width: 12),
//                               const Text(
//                                 'Continue with Google',
//                                 style: TextStyle(
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.w600,
//                                     color: Color(0xFF1A1A2E)),
//                               ),
//                             ],
//                           ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),

//               // ── Login link ─────────────────────────────
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text('Already have an account?',
//                       style: TextStyle(
//                           color: Colors.grey.shade600)),
//                   TextButton(
//                     onPressed: () => Get.back(),
//                     child: const Text('Login',
//                         style: TextStyle(
//                             color: Color(0xFF4CAF50),
//                             fontWeight: FontWeight.w700)),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildLabel(String text) => Text(
//         text,
//         style: const TextStyle(
//             fontSize: 13,
//             fontWeight: FontWeight.w700,
//             color: Color(0xFF1A1A2E)),
//       );

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String hint,
//     required IconData icon,
//     bool obscure = false,
//     TextInputType keyboardType = TextInputType.text,
//     List<TextInputFormatter>? inputFormatters,
//     TextCapitalization textCapitalization =
//         TextCapitalization.none,
//     Widget? suffix,
//   }) =>
//       TextField(
//         controller:          controller,
//         obscureText:         obscure,
//         keyboardType:        keyboardType,
//         inputFormatters:     inputFormatters,
//         textCapitalization:  textCapitalization,
//         style: const TextStyle(
//             fontSize: 14, color: Color(0xFF1A1A2E)),
//         decoration: InputDecoration(
//           hintText: hint,
//           hintStyle: const TextStyle(
//               color: Colors.grey, fontSize: 14),
//           prefixIcon: Icon(icon, color: Colors.grey, size: 20),
//           suffixIcon: suffix,
//           filled: true,
//           fillColor: Colors.white,
//           border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide:
//                   const BorderSide(color: Color(0xFFE0E0E0))),
//           enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide:
//                   const BorderSide(color: Color(0xFFE0E0E0))),
//           focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: const BorderSide(
//                   color: Color(0xFF4CAF50), width: 1.5)),
//           contentPadding: const EdgeInsets.symmetric(
//               horizontal: 14, vertical: 16),
//         ),
//       );
// }




import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';
import 'package:grocery_app/core/helpers/validators.dart';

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

  // ── Keys to call .validate() on each field from submit ──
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
    final ctrl = Get.put(AuthController());

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          forceMaterialTransparency: true,
          elevation: 0,
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
          ),
          leading: GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFF2F5F0),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_ios_new,
                  size: 18, color: Color(0xFF1A1A2E)),
            ),
          ),
        ),
        backgroundColor: const Color(0xFFF8F8F8),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Create Account 🚀',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('Sign up to start shopping',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 15)),
                const SizedBox(height: 32),

                AppTextField(
                  key: _nameKey,
                  controller: _nameCtrl,
                  label: 'Full Name',
                  hint: 'Enter your full name',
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
                  label: 'Phone Number',
                  hint: '03001234567',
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
                  label: 'Email Address',
                  hint: 'Enter your email',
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
                  label: 'Password',
                  hint: 'Min 8 characters with letters & numbers',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  validator: AppValidators.password,
                  focusNode: _passFocus,
                  nextFocusNode: _confirmFocus,
                ),
                const SizedBox(height: 16),

                // ── Confirm password — re-validate live if user edits
                //    the password AFTER already typing a confirm value ──
                AppTextField(
                  key: _confirmKey,
                  controller: _confirmCtrl,
                  label: 'Confirm Password',
                  hint: 'Re-enter your password',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  validator: AppValidators.confirmPassword(_passCtrl.text),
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
                        backgroundColor: const Color(0xFF4CAF50),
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
                          : const Text('Create Account',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey.shade300)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text('OR',
                          style:
                              TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                    ),
                    Expanded(child: Divider(color: Colors.grey.shade300)),
                  ],
                ),
                const SizedBox(height: 20),

                GetBuilder<AuthController>(
                  builder: (c) => GestureDetector(
                    onTap: c.isGoogleLoading ? null : () => c.signInWithGoogle(),
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: c.isGoogleLoading
                          ? const Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    color: Color(0xFF4CAF50), strokeWidth: 2.5),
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
                                const Text('Continue with Google',
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1A1A2E))),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Already have an account?',
                        style: TextStyle(color: Colors.grey.shade600)),
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('Login',
                          style: TextStyle(
                              color: Color(0xFF4CAF50), fontWeight: FontWeight.w700)),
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
}