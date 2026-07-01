


// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/auth_controllers.dart';

// class LoginView extends StatefulWidget {
//   LoginView({super.key});

//   @override
//   State<LoginView> createState() => _LoginViewState();
// }

// class _LoginViewState extends State<LoginView> {
//   final _emailCtrl    = TextEditingController();
//   final _passwordCtrl = TextEditingController();
//   bool _obscure       = true;

//   @override
//   void dispose() {
//     _emailCtrl.dispose();
//     _passwordCtrl.dispose();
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
//       ),
//       backgroundColor: const Color(0xFFF8F8F8),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const SizedBox(height: 20),

//               // ── Header ─────────────────────────────────
//               const Text('Welcome Back 👋',
//                   style: TextStyle(
//                       fontSize: 32, fontWeight: FontWeight.w800)),
//               const SizedBox(height: 8),
//               Text('Login to continue shopping',
//                   style: TextStyle(
//                       color: Colors.grey.shade600, fontSize: 15)),
//               const SizedBox(height: 36),

//               // ── Email ──────────────────────────────────
//               _buildLabel('Email Address'),
//               const SizedBox(height: 8),
//               _buildTextField(
//                 controller:   _emailCtrl,
//                 hint:         'Enter your email',
//                 icon:         Icons.email_outlined,
//                 keyboardType: TextInputType.emailAddress,
//               ),
//               const SizedBox(height: 16),

//               // ── Password ───────────────────────────────
//               _buildLabel('Password'),
//               const SizedBox(height: 8),
//               _buildTextField(
//                 controller: _passwordCtrl,
//                 hint:       'Enter your password',
//                 icon:       Icons.lock_outline,
//                 obscure:    _obscure,
//                 suffix: IconButton(
//                   icon: Icon(
//                     _obscure
//                         ? Icons.visibility_outlined
//                         : Icons.visibility_off_outlined,
//                     color: Colors.grey,
//                     size: 20,
//                   ),
//                   onPressed: () =>
//                       setState(() => _obscure = !_obscure),
//                 ),
//               ),
//               const SizedBox(height: 8),

//               // ── Forgot password ────────────────────────
//               Align(
//                 alignment: Alignment.centerRight,
//                 child: GestureDetector(
//                   onTap: () => _showForgotPassword(context, controller),
//                   child: const Text(
//                     'Forgot Password?',
//                     style: TextStyle(
//                       color: Color(0xFF4CAF50),
//                       fontWeight: FontWeight.w600,
//                       fontSize: 13,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 28),

//               // ── Login button ───────────────────────────
//               GetBuilder<AuthController>(
//                 builder: (ctrl) => SizedBox(
//                   width: double.infinity,
//                   height: 56,
//                   child: ElevatedButton(
//                     onPressed: ctrl.isLoading
//                         ? null
//                         : () => ctrl.login(
//                               email:    _emailCtrl.text.trim(),
//                               password: _passwordCtrl.text,
//                             ),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF4CAF50),
//                       foregroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(16)),
//                       elevation: 0,
//                     ),
//                     child: ctrl.isLoading
//                         ? const SizedBox(
//                             width: 22,
//                             height: 22,
//                             child: CircularProgressIndicator(
//                                 color: Colors.white, strokeWidth: 2.5))
//                         : const Text('Login',
//                             style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w700)),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),

//               // ── Divider ────────────────────────────────
//               _buildDivider(),
//               const SizedBox(height: 20),

//               // ── Google button ──────────────────────────
//               GetBuilder<AuthController>(
//                 builder: (ctrl) => _socialButton(
//                   text:  'Continue with Google',
//                   image: 'https://cdn-icons-png.flaticon.com/512/281/281764.png',
//                   loading: ctrl.isGoogleLoading,
//                   onTap: ctrl.isGoogleLoading
//                       ? null
//                       : () => ctrl.signInWithGoogle(),
//                 ),
//               ),
//               const SizedBox(height: 24),

//               // ── Signup link ────────────────────────────
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text("Don't have an account?",
//                       style: TextStyle(color: Colors.grey.shade600)),
//                   TextButton(
//                     onPressed: () => Get.toNamed('/signup'),
//                     child: const Text('Sign Up',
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

//   // ── FORGOT PASSWORD BOTTOM SHEET ──────────────────────
//   void _showForgotPassword(
//       BuildContext context, AuthController ctrl) {
//     final emailCtrl = TextEditingController();
//     bool sending    = false;
//     bool sent       = false;

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) => StatefulBuilder(
//         builder: (ctx, setState) => Container(
//           padding: EdgeInsets.fromLTRB(
//               24, 8, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             borderRadius:
//                 BorderRadius.vertical(top: Radius.circular(28)),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Handle
//               Center(
//                 child: Container(
//                   width: 40, height: 4,
//                   margin: const EdgeInsets.only(bottom: 20),
//                   decoration: BoxDecoration(
//                     color: Colors.grey[300],
//                     borderRadius: BorderRadius.circular(2),
//                   ),
//                 ),
//               ),

//               // Icon
//               Container(
//                 width: 60, height: 60,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFE8F5E9),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: const Icon(Icons.lock_reset_rounded,
//                     color: Color(0xFF4CAF50), size: 30),
//               ),
//               const SizedBox(height: 16),

//               const Text('Reset Password',
//                   style: TextStyle(
//                       fontSize: 20, fontWeight: FontWeight.w800)),
//               const SizedBox(height: 8),
//               Text(
//                 sent
//                     ? 'Check your email for the reset link'
//                     : 'Enter your email and we\'ll send a reset link',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                     color: Colors.grey.shade600, fontSize: 13),
//               ),
//               const SizedBox(height: 24),

//               if (!sent) ...[
//                 // Email field
//                 TextField(
//                   controller: emailCtrl,
//                   keyboardType: TextInputType.emailAddress,
//                   decoration: InputDecoration(
//                     hintText: 'Enter your email',
//                     hintStyle: const TextStyle(
//                         color: Colors.grey, fontSize: 14),
//                     prefixIcon: const Icon(Icons.email_outlined,
//                         color: Colors.grey, size: 20),
//                     filled: true,
//                     fillColor: const Color(0xFFF8F8F8),
//                     border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(14),
//                         borderSide: const BorderSide(
//                             color: Color(0xFFE0E0E0))),
//                     enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(14),
//                         borderSide: const BorderSide(
//                             color: Color(0xFFE0E0E0))),
//                     focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(14),
//                         borderSide: const BorderSide(
//                             color: Color(0xFF4CAF50), width: 1.5)),
//                     contentPadding: const EdgeInsets.symmetric(
//                         horizontal: 14, vertical: 14),
//                   ),
//                 ),
//                 const SizedBox(height: 20),

//                 SizedBox(
//                   width: double.infinity,
//                   height: 52,
//                   child: ElevatedButton(
//                     onPressed: sending
//                         ? null
//                         : () async {
//                             if (emailCtrl.text.trim().isEmpty) {
//                               Get.snackbar('Error',
//                                   'Please enter your email',
//                                   backgroundColor:
//                                       const Color(0xFFE53935),
//                                   colorText: Colors.white,
//                                   snackPosition:
//                                       SnackPosition.BOTTOM);
//                               return;
//                             }
//                             setState(() => sending = true);
//                             await ctrl.resetPassword(
//                                 emailCtrl.text.trim());
//                             setState(() {
//                               sending = false;
//                               sent    = true;
//                             });
//                           },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF4CAF50),
//                       foregroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14)),
//                       elevation: 0,
//                     ),
//                     child: sending
//                         ? const SizedBox(
//                             width: 20, height: 20,
//                             child: CircularProgressIndicator(
//                                 color: Colors.white,
//                                 strokeWidth: 2.5))
//                         : const Text('Send Reset Link',
//                             style: TextStyle(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.w700)),
//                   ),
//                 ),
//               ] else ...[
//                 // Success state
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFE8F5E9),
//                     borderRadius: BorderRadius.circular(14),
//                   ),
//                   child: const Row(
//                     children: [
//                       Icon(Icons.check_circle_rounded,
//                           color: Color(0xFF4CAF50), size: 24),
//                       SizedBox(width: 12),
//                       Expanded(
//                         child: Text(
//                           'Reset link sent! Check your inbox and spam folder.',
//                           style: TextStyle(
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                               color: Color(0xFF2E7D32)),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 SizedBox(
//                   width: double.infinity,
//                   height: 52,
//                   child: ElevatedButton(
//                     onPressed: () => Navigator.pop(ctx),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF4CAF50),
//                       foregroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14)),
//                       elevation: 0,
//                     ),
//                     child: const Text('Back to Login',
//                         style: TextStyle(
//                             fontSize: 15,
//                             fontWeight: FontWeight.w700)),
//                   ),
//                 ),
//               ],

//               TextButton(
//                 onPressed: () => Navigator.pop(ctx),
//                 child: const Text('Cancel',
//                     style: TextStyle(color: Colors.grey)),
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
//     Widget? suffix,
//   }) =>
//       TextField(
//         controller:   controller,
//         obscureText:  obscure,
//         keyboardType: keyboardType,
//         style: const TextStyle(
//             fontSize: 14, color: Color(0xFF1A1A2E)),
//         decoration: InputDecoration(
//           hintText: hint,
//           hintStyle:
//               const TextStyle(color: Colors.grey, fontSize: 14),
//           prefixIcon:
//               Icon(icon, color: Colors.grey, size: 20),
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

//   Widget _buildDivider() => Row(
//         children: [
//           Expanded(child: Divider(color: Colors.grey.shade300)),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 14),
//             child: Text('OR',
//                 style: TextStyle(
//                     color: Colors.grey.shade500, fontSize: 13)),
//           ),
//           Expanded(child: Divider(color: Colors.grey.shade300)),
//         ],
//       );

//   Widget _socialButton({
//     required String text,
//     required String image,
//     required bool loading,
//     required VoidCallback? onTap,
//   }) =>
//       GestureDetector(
//         onTap: onTap,
//         child: Container(
//           height: 56,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(14),
//             border: Border.all(color: Colors.grey.shade300),
//           ),
//           child: loading
//               ? const Center(
//                   child: SizedBox(
//                     width: 22, height: 22,
//                     child: CircularProgressIndicator(
//                         color: Color(0xFF4CAF50), strokeWidth: 2.5),
//                   ),
//                 )
//               : Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Image.network(image, width: 24, height: 24),
//                     const SizedBox(width: 12),
//                     Text(text,
//                         style: const TextStyle(
//                             fontSize: 15,
//                             fontWeight: FontWeight.w600,
//                             color: Color(0xFF1A1A2E))),
//                   ],
//                 ),
//         ),
//       );
// }



// // lib/modules/auth/views/login_view.dart
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/auth_controllers.dart';
// import 'package:grocery_app/core/services/guest_mode_service.dart';


// class LoginView extends StatefulWidget {
//   LoginView({super.key});

//   @override
//   State<LoginView> createState() => _LoginViewState();
// }

// class _LoginViewState extends State<LoginView> {
//   final _emailCtrl    = TextEditingController();
//   final _passwordCtrl = TextEditingController();
//   bool _obscure       = true;

//   @override
//   void dispose() {
//     _emailCtrl.dispose();
//     _passwordCtrl.dispose();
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
//       ),
//       backgroundColor: const Color(0xFFF8F8F8),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const SizedBox(height: 16),

//               // ── Header ─────────────────────────────────
//               const Text('Welcome Back 👋',
//                   style: TextStyle(
//                       fontSize: 32, fontWeight: FontWeight.w800)),
//               const SizedBox(height: 8),
//               Text('Login to continue shopping',
//                   style: TextStyle(
//                       color: Colors.grey.shade600, fontSize: 15)),
//               const SizedBox(height: 36),

//               // ── Email ──────────────────────────────────
//               _buildLabel('Email Address'),
//               const SizedBox(height: 8),
//               _buildTextField(
//                 controller:   _emailCtrl,
//                 hint:         'Enter your email',
//                 icon:         Icons.email_outlined,
//                 keyboardType: TextInputType.emailAddress,
//               ),
//               const SizedBox(height: 16),

//               // ── Password ───────────────────────────────
//               _buildLabel('Password'),
//               const SizedBox(height: 8),
//               _buildTextField(
//                 controller: _passwordCtrl,
//                 hint:       'Enter your password',
//                 icon:       Icons.lock_outline,
//                 obscure:    _obscure,
//                 suffix: IconButton(
//                   icon: Icon(
//                     _obscure
//                         ? Icons.visibility_outlined
//                         : Icons.visibility_off_outlined,
//                     color: Colors.grey, size: 20,
//                   ),
//                   onPressed: () =>
//                       setState(() => _obscure = !_obscure),
//                 ),
//               ),
//               const SizedBox(height: 8),

//               // ── Forgot password ────────────────────────
//               Align(
//                 alignment: Alignment.centerRight,
//                 child: GestureDetector(
//                   onTap: () =>
//                       _showForgotPassword(context, controller),
//                   child: const Text(
//                     'Forgot Password?',
//                     style: TextStyle(
//                       color: Color(0xFF4CAF50),
//                       fontWeight: FontWeight.w600,
//                       fontSize: 13,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 28),

//               // ── Login button ───────────────────────────
//               GetBuilder<AuthController>(
//                 builder: (ctrl) => SizedBox(
//                   width: double.infinity,
//                   height: 56,
//                   child: ElevatedButton(
//                     onPressed: ctrl.isLoading
//                         ? null
//                         : () => ctrl.login(
//                               email:    _emailCtrl.text.trim(),
//                               password: _passwordCtrl.text,
//                             ),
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
//                         : const Text('Login',
//                             style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w700)),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),

//               // ── Guest mode button ──────────────────────
//               SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: OutlinedButton.icon(
//                   onPressed: () =>
//                       Get.find<GuestService>().enterGuestMode(),
//                   icon: const Icon(
//                     Icons.person_outline_rounded,
//                     color: Color(0xFF4CAF50),
//                     size: 20,
//                   ),
//                   label: const Text(
//                     'Continue as Guest',
//                     style: TextStyle(
//                       color: Color(0xFF4CAF50),
//                       fontSize: 15,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   style: OutlinedButton.styleFrom(
//                     side: const BorderSide(
//                         color: Color(0xFF4CAF50), width: 1.5),
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(16)),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),

//               // ── Divider ────────────────────────────────
//               _buildDivider(),
//               const SizedBox(height: 20),

//               // ── Google button ──────────────────────────
//               GetBuilder<AuthController>(
//                 builder: (ctrl) => _socialButton(
//                   text:    'Continue with Google',
//                   image:   'https://cdn-icons-png.flaticon.com/512/281/281764.png',
//                   loading: ctrl.isGoogleLoading,
//                   onTap:   ctrl.isGoogleLoading
//                       ? null
//                       : () => ctrl.signInWithGoogle(),
//                 ),
//               ),
//               const SizedBox(height: 24),

//               // ── Signup link ────────────────────────────
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text("Don't have an account?",
//                       style:
//                           TextStyle(color: Colors.grey.shade600)),
//                   TextButton(
//                     onPressed: () => Get.toNamed('/signup'),
//                     child: const Text('Sign Up',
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

//   // ── FORGOT PASSWORD ───────────────────────────────────
//   void _showForgotPassword(
//       BuildContext context, AuthController ctrl) {
//     final emailCtrl = TextEditingController();
//     bool sending    = false;
//     bool sent       = false;

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) => StatefulBuilder(
//         builder: (ctx, setState) => Container(
//           padding: EdgeInsets.fromLTRB(
//               24, 8, 24,
//               24 + MediaQuery.of(ctx).viewInsets.bottom),
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             borderRadius:
//                 BorderRadius.vertical(top: Radius.circular(28)),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Center(
//                 child: Container(
//                   width: 40, height: 4,
//                   margin: const EdgeInsets.only(bottom: 20),
//                   decoration: BoxDecoration(
//                       color: Colors.grey[300],
//                       borderRadius: BorderRadius.circular(2)),
//                 ),
//               ),
//               Container(
//                 width: 60, height: 60,
//                 decoration: BoxDecoration(
//                     color: const Color(0xFFE8F5E9),
//                     borderRadius: BorderRadius.circular(16)),
//                 child: const Icon(Icons.lock_reset_rounded,
//                     color: Color(0xFF4CAF50), size: 30),
//               ),
//               const SizedBox(height: 16),
//               const Text('Reset Password',
//                   style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.w800)),
//               const SizedBox(height: 8),
//               Text(
//                 sent
//                     ? 'Check your email for the reset link'
//                     : 'Enter your email and we\'ll send a reset link',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                     color: Colors.grey.shade600, fontSize: 13),
//               ),
//               const SizedBox(height: 24),
//               if (!sent) ...[
//                 TextField(
//                   controller: emailCtrl,
//                   keyboardType: TextInputType.emailAddress,
//                   decoration: InputDecoration(
//                     hintText: 'Enter your email',
//                     hintStyle: const TextStyle(
//                         color: Colors.grey, fontSize: 14),
//                     prefixIcon: const Icon(Icons.email_outlined,
//                         color: Colors.grey, size: 20),
//                     filled: true,
//                     fillColor: const Color(0xFFF8F8F8),
//                     border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(14),
//                         borderSide: const BorderSide(
//                             color: Color(0xFFE0E0E0))),
//                     enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(14),
//                         borderSide: const BorderSide(
//                             color: Color(0xFFE0E0E0))),
//                     focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(14),
//                         borderSide: const BorderSide(
//                             color: Color(0xFF4CAF50),
//                             width: 1.5)),
//                     contentPadding: const EdgeInsets.symmetric(
//                         horizontal: 14, vertical: 14),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 SizedBox(
//                   width: double.infinity, height: 52,
//                   child: ElevatedButton(
//                     onPressed: sending
//                         ? null
//                         : () async {
//                             if (emailCtrl.text.trim().isEmpty) {
//                               Get.snackbar('Error',
//                                   'Please enter your email',
//                                   backgroundColor:
//                                       const Color(0xFFE53935),
//                                   colorText: Colors.white,
//                                   snackPosition:
//                                       SnackPosition.BOTTOM);
//                               return;
//                             }
//                             setState(() => sending = true);
//                             await ctrl.resetPassword(
//                                 emailCtrl.text.trim());
//                             setState(() {
//                               sending = false;
//                               sent    = true;
//                             });
//                           },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF4CAF50),
//                       foregroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                           borderRadius:
//                               BorderRadius.circular(14)),
//                       elevation: 0,
//                     ),
//                     child: sending
//                         ? const SizedBox(
//                             width: 20, height: 20,
//                             child: CircularProgressIndicator(
//                                 color: Colors.white,
//                                 strokeWidth: 2.5))
//                         : const Text('Send Reset Link',
//                             style: TextStyle(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.w700)),
//                   ),
//                 ),
//               ] else ...[
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                       color: const Color(0xFFE8F5E9),
//                       borderRadius: BorderRadius.circular(14)),
//                   child: const Row(
//                     children: [
//                       Icon(Icons.check_circle_rounded,
//                           color: Color(0xFF4CAF50), size: 24),
//                       SizedBox(width: 12),
//                       Expanded(
//                         child: Text(
//                           'Reset link sent! Check your inbox and spam folder.',
//                           style: TextStyle(
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                               color: Color(0xFF2E7D32)),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 SizedBox(
//                   width: double.infinity, height: 52,
//                   child: ElevatedButton(
//                     onPressed: () => Navigator.pop(ctx),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF4CAF50),
//                       foregroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                           borderRadius:
//                               BorderRadius.circular(14)),
//                       elevation: 0,
//                     ),
//                     child: const Text('Back to Login',
//                         style: TextStyle(
//                             fontSize: 15,
//                             fontWeight: FontWeight.w700)),
//                   ),
//                 ),
//               ],
//               TextButton(
//                 onPressed: () => Navigator.pop(ctx),
//                 child: const Text('Cancel',
//                     style: TextStyle(color: Colors.grey)),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildLabel(String text) => Text(text,
//       style: const TextStyle(
//           fontSize: 13,
//           fontWeight: FontWeight.w700,
//           color: Color(0xFF1A1A2E)));

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String hint,
//     required IconData icon,
//     bool obscure = false,
//     TextInputType keyboardType = TextInputType.text,
//     Widget? suffix,
//   }) =>
//       TextField(
//         controller:   controller,
//         obscureText:  obscure,
//         keyboardType: keyboardType,
//         style: const TextStyle(
//             fontSize: 14, color: Color(0xFF1A1A2E)),
//         decoration: InputDecoration(
//           hintText: hint,
//           hintStyle:
//               const TextStyle(color: Colors.grey, fontSize: 14),
//           prefixIcon:
//               Icon(icon, color: Colors.grey, size: 20),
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

//   Widget _buildDivider() => Row(
//         children: [
//           Expanded(child: Divider(color: Colors.grey.shade300)),
//           Padding(
//             padding:
//                 const EdgeInsets.symmetric(horizontal: 14),
//             child: Text('OR',
//                 style: TextStyle(
//                     color: Colors.grey.shade500,
//                     fontSize: 13)),
//           ),
//           Expanded(child: Divider(color: Colors.grey.shade300)),
//         ],
//       );

//   Widget _socialButton({
//     required String text,
//     required String image,
//     required bool loading,
//     required VoidCallback? onTap,
//   }) =>
//       GestureDetector(
//         onTap: onTap,
//         child: Container(
//           height: 56,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(14),
//             border: Border.all(color: Colors.grey.shade300),
//           ),
//           child: loading
//               ? const Center(
//                   child: SizedBox(
//                     width: 22, height: 22,
//                     child: CircularProgressIndicator(
//                         color: Color(0xFF4CAF50),
//                         strokeWidth: 2.5),
//                   ),
//                 )
//               : Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Image.network(image, width: 24, height: 24),
//                     const SizedBox(width: 12),
//                     Text(text,
//                         style: const TextStyle(
//                             fontSize: 15,
//                             fontWeight: FontWeight.w600,
//                             color: Color(0xFF1A1A2E))),
//                   ],
//                 ),
//         ),
//       );
// }




// lib/modules/auth/views/login_view.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';
import 'package:grocery_app/core/services/credentials_storage.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure       = true;
  bool _rememberMe    = false; // ← tracks checkbox state

  @override
  void initState() {
    super.initState();
    _prefillIfSaved(); // ← runs synchronously, no flicker
  }

  /// Prefill email + password instantly if "Remember Me" was previously enabled.
  /// GetStorage reads are synchronous so there's no async gap / flicker.
  void _prefillIfSaved() {
    final saved = CredentialsStorage.getSaved();
    if (saved != null) {
      _emailCtrl.text    = saved['email']!;
      _passwordCtrl.text = saved['password']!;
      _rememberMe        = true;
      // No setState needed here — this runs before first build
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
    final controller = Get.put(AuthController());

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
        ),
        backgroundColor: const Color(0xFFF8F8F8),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // ── Header ─────────────────────────────────
                const Text(
                  'Welcome Back 👋',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Login to continue shopping',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
                ),
                const SizedBox(height: 36),

                // ── Email ──────────────────────────────────
                _buildLabel('Email Address'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller:   _emailCtrl,
                  hint:         'Enter your email',
                  icon:         Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),

                // ── Password ───────────────────────────────
                _buildLabel('Password'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _passwordCtrl,
                  hint:       'Enter your password',
                  icon:       Icons.lock_outline,
                  obscure:    _obscure,
                  suffix: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.grey,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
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

                        // If user UNCHECKS while already having saved creds,
                        // clear them immediately — don't wait until next login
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
                                  ? const Color(0xFF4CAF50)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _rememberMe
                                    ? const Color(0xFF4CAF50)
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
                          Text(
                            'Remember Me',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Forgot password side
                    GestureDetector(
                      onTap: () => _showForgotPassword(context, controller),
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                          color: Color(0xFF4CAF50),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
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
                          : () => ctrl.login(
                                email:      _emailCtrl.text.trim(),
                                password:   _passwordCtrl.text,
                                rememberMe: _rememberMe, // ← pass the flag
                              ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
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
                          : const Text(
                              'Login',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700),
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
                    onPressed: () =>
                        Get.find<GuestService>().enterGuestMode(),
                    icon: const Icon(Icons.person_outline_rounded,
                        color: Color(0xFF4CAF50), size: 20),
                    label: const Text(
                      'Continue as Guest',
                      style: TextStyle(
                        color: Color(0xFF4CAF50),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                          color: Color(0xFF4CAF50), width: 1.5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Divider ────────────────────────────────
                _buildDivider(),
                const SizedBox(height: 20),

                // ── Google button ──────────────────────────
                GetBuilder<AuthController>(
                  builder: (ctrl) => _socialButton(
                    text:    'Continue with Google',
                    image:   'https://cdn-icons-png.flaticon.com/512/281/281764.png',
                    loading: ctrl.isGoogleLoading,
                    onTap:   ctrl.isGoogleLoading
                        ? null
                        : () => ctrl.signInWithGoogle(),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Signup link ────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account?",
                        style: TextStyle(color: Colors.grey.shade600)),
                    TextButton(
                      onPressed: () => Get.toNamed('/signup'),
                      child: const Text(
                        'Sign Up',
                        style: TextStyle(
                            color: Color(0xFF4CAF50),
                            fontWeight: FontWeight.w700),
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

  // ── HELPERS — all unchanged from your original ──────────────────

  Widget _buildLabel(String text) => Text(
        text,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E)),
      );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffix,
  }) =>
      TextField(
        controller:   controller,
        obscureText:  obscure,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A2E)),
        decoration: InputDecoration(
          hintText:  hint,
          hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
          prefixIcon: Icon(icon, color: Colors.grey, size: 20),
          suffixIcon: suffix,
          filled:    true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
                  const BorderSide(color: Color(0xFF4CAF50), width: 1.5)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        ),
      );

  Widget _buildDivider() => Row(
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
      );

  Widget _socialButton({
    required String text,
    required String image,
    required bool loading,
    required VoidCallback? onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: loading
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
                    Image.network(image, width: 24, height: 24),
                    const SizedBox(width: 12),
                    Text(text,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A1A2E))),
                  ],
                ),
        ),
      );

  // ── FORGOT PASSWORD — unchanged from your original ──────────────
  void _showForgotPassword(BuildContext context, AuthController ctrl) {
    final emailCtrl = TextEditingController();
    bool sending    = false;
    bool sent       = false;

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
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(28)),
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
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.lock_reset_rounded,
                      color: Color(0xFF4CAF50), size: 30),
                ),
                const SizedBox(height: 16),
                const Text('Reset Password',
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  sent
                      ? 'Check your email for the reset link'
                      : 'Enter your email and we\'ll send a reset link',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 24),
                if (!sent) ...[
                  TextField(
                    controller:   emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText:  'Enter your email',
                      hintStyle:
                          const TextStyle(color: Colors.grey, fontSize: 14),
                      prefixIcon: const Icon(Icons.email_outlined,
                          color: Colors.grey, size: 20),
                      filled:    true,
                      fillColor: const Color(0xFFF8F8F8),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: Color(0xFFE0E0E0))),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: Color(0xFFE0E0E0))),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                              color: Color(0xFF4CAF50), width: 1.5)),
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
                                Get.snackbar('Error',
                                    'Please enter your email',
                                    backgroundColor:
                                        const Color(0xFFE53935),
                                    colorText: Colors.white,
                                    snackPosition: SnackPosition.BOTTOM);
                                return;
                              }
                              setSheetState(() => sending = true);
                              await ctrl
                                  .resetPassword(emailCtrl.text.trim());
                              setSheetState(() {
                                sending = false;
                                sent    = true;
                              });
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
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
                          : const Text('Send Reset Link',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700)),
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(14)),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle_rounded,
                            color: Color(0xFF4CAF50), size: 24),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Reset link sent! Check your inbox and spam folder.',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2E7D32)),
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
                        backgroundColor: const Color(0xFF4CAF50),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Text('Back to Login',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel',
                      style: TextStyle(color: Colors.grey)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}