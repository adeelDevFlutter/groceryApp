// import 'dart:convert';
// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:grocery_app/controllers/profile_controllers.dart';

// class EditProfileView extends StatefulWidget {
//   const EditProfileView({super.key});

//   @override
//   State<EditProfileView> createState() => _EditProfileViewState();
// }

// class _EditProfileViewState extends State<EditProfileView>
//     with SingleTickerProviderStateMixin {
//   final ProfileController _ctrl = Get.find<ProfileController>();

//   late final TextEditingController _nameCtrl;
//   late final TextEditingController _emailCtrl;
//   late final TextEditingController _phoneCtrl;

//   late final AnimationController _fadeCtrl;
//   late final Animation<double> _fadeAnim;

//   File? _pickedImage;
//   final _formKey = GlobalKey<FormState>();

//   @override
//   void initState() {
//     super.initState();
//     _nameCtrl  = TextEditingController(text: _ctrl.name);
//     _emailCtrl = TextEditingController(text: _ctrl.email);
//     _phoneCtrl = TextEditingController(text: _ctrl.phone);

//     _fadeCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 400),
//     );
//     _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
//     _fadeCtrl.forward();
//   }

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     _emailCtrl.dispose();
//     _phoneCtrl.dispose();
//     _fadeCtrl.dispose();
//     super.dispose();
//   }

//   // ── IMAGE PICKER ──────────────────────────────────────
//   void _showImagePickerSheet() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       builder: (_) => SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 'Change Photo',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w800,
//                   color: Color(0xFF1A1A2E),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               _sheetOption(
//                 icon: Icons.photo_library_outlined,
//                 label: 'Choose from Gallery',
//                 color: const Color(0xFF1E88E5),
//                 bg: const Color(0xFFE3F2FD),
//                 onTap: () async {
//                   Get.back();
//                   final f = await _ctrl.pickImage(ImageSource.gallery);
//                   if (f != null) setState(() => _pickedImage = f);
//                 },
//               ),
//               const SizedBox(height: 12),
//               _sheetOption(
//                 icon: Icons.camera_alt_outlined,
//                 label: 'Take a Photo',
//                 color: const Color(0xFF4CAF50),
//                 bg: const Color(0xFFE8F5E9),
//                 onTap: () async {
//                   Get.back();
//                   final f = await _ctrl.pickImage(ImageSource.camera);
//                   if (f != null) setState(() => _pickedImage = f);
//                 },
//               ),
//               if (_pickedImage != null || _ctrl.avatarUrl.isNotEmpty) ...[
//                 const SizedBox(height: 12),
//                 _sheetOption(
//                   icon: Icons.delete_outline_rounded,
//                   label: 'Remove Photo',
//                   color: const Color(0xFFE53935),
//                   bg: const Color(0xFFFFEBEE),
//                   onTap: () {
//                     Get.back();
//                     setState(() => _pickedImage = null);
//                   },
//                 ),
//               ],
//               const SizedBox(height: 8),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _sheetOption({
//     required IconData icon,
//     required String label,
//     required Color color,
//     required Color bg,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//         decoration: BoxDecoration(
//           color: bg,
//           borderRadius: BorderRadius.circular(14),
//         ),
//         child: Row(
//           children: [
//             Icon(icon, color: color, size: 22),
//             const SizedBox(width: 14),
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//                 color: color,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── AVATAR ────────────────────────────────────────────
//   Widget _buildAvatar() {
//     Widget imageWidget;

//     if (_pickedImage != null) {
//   imageWidget = Image.file(_pickedImage!, fit: BoxFit.cover);
// } else if (_ctrl.avatarUrl.isNotEmpty) {
//   try {
//     final bytes = base64Decode(_ctrl.avatarUrl);
//     imageWidget = Image.memory(bytes, fit: BoxFit.cover,
//         errorBuilder: (_, __, ___) => _avatarFallback());
//   } catch (_) {
//     imageWidget = _avatarFallback();
//   }
// } else {
//   imageWidget = _avatarFallback();
// }

//     return Center(
//       child: Stack(
//         children: [
//           Container(
//             width: 100,
//             height: 100,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(color: const Color(0xFF4CAF50), width: 3),
//               boxShadow: [
//                 BoxShadow(
//                   color: const Color(0xFF4CAF50).withOpacity(0.2),
//                   blurRadius: 16,
//                   spreadRadius: 2,
//                 ),
//               ],
//             ),
//             child: ClipOval(child: imageWidget),
//           ),
//           Positioned(
//             bottom: 0,
//             right: 0,
//             child: GestureDetector(
//               onTap: _showImagePickerSheet,
//               child: Container(
//                 width: 32,
//                 height: 32,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF4CAF50),
//                   shape: BoxShape.circle,
//                   border: Border.all(color: Colors.white, width: 2),
//                 ),
//                 child: const Icon(
//                   Icons.camera_alt_rounded,
//                   color: Colors.white,
//                   size: 16,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _avatarFallback() {
//     return Container(
//       color: const Color(0xFFE8F5E9),
//       child: Center(
//         child: Text(
//           _ctrl.name.isNotEmpty ? _ctrl.name[0].toUpperCase() : 'U',
//           style: const TextStyle(
//             fontSize: 36,
//             fontWeight: FontWeight.w800,
//             color: Color(0xFF4CAF50),
//           ),
//         ),
//       ),
//     );
//   }

//   // ── FIELD ─────────────────────────────────────────────
//   Widget _buildField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     TextInputType keyboardType = TextInputType.text,
//     String? Function(String?)? validator,
//     List<TextInputFormatter>? inputFormatters,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: const TextStyle(
//             fontSize: 12,
//             fontWeight: FontWeight.w700,
//             color: Color(0xFF4CAF50),
//             letterSpacing: 0.5,
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextFormField(
//           controller: controller,
//           keyboardType: keyboardType,
//           inputFormatters: inputFormatters,
//           validator: validator,
//           style: const TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//             color: Color(0xFF1A1A2E),
//           ),
//           decoration: InputDecoration(
//             prefixIcon: Icon(icon, color: const Color(0xFF4CAF50), size: 20),
//             filled: true,
//             fillColor: Colors.white,
//             contentPadding:
//                 const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: BorderSide(
//                 color: Colors.grey.shade200,
//                 width: 1.5,
//               ),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: const BorderSide(
//                 color: Color(0xFF4CAF50),
//                 width: 2,
//               ),
//             ),
//             errorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: const BorderSide(
//                 color: Color(0xFFE53935),
//                 width: 1.5,
//               ),
//             ),
//             focusedErrorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: const BorderSide(
//                 color: Color(0xFFE53935),
//                 width: 2,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // ── SAVE ──────────────────────────────────────────────
//   Future<void> _save() async {
//     if (!_formKey.currentState!.validate()) return;
//     FocusScope.of(context).unfocus();

//     final success = await _ctrl.updateProfileFull(
//       name: _nameCtrl.text,
//       phone: _phoneCtrl.text,
//       email: _emailCtrl.text,
//       imageFile: _pickedImage,
//     );

//     if (success) Get.back();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF2F5F0),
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
//             decoration: BoxDecoration(
//               color: Colors.white,
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.06),
//                   blurRadius: 8,
//                 ),
//               ],
//             ),
//             child: const Icon(
//               Icons.arrow_back_ios_new_rounded,
//               size: 18,
//               color: Color(0xFF1A1A2E),
//             ),
//           ),
//         ),
//         title: const Text(
//           'Edit Profile',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w800,
//             color: Color(0xFF1A1A2E),
//           ),
//         ),
//         centerTitle: true,
//       ),
//       body: FadeTransition(
//         opacity: _fadeAnim,
//         child: GetBuilder<ProfileController>(
//           builder: (ctrl) => SingleChildScrollView(
//             physics: const BouncingScrollPhysics(),
//             padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // ── AVATAR ──
//                   const SizedBox(height: 8),
//                   _buildAvatar(),
//                   const SizedBox(height: 8),
//                   Center(
//                     child: TextButton(
//                       onPressed: _showImagePickerSheet,
//                       child: const Text(
//                         'Change Profile Photo',
//                         style: TextStyle(
//                           color: Color(0xFF4CAF50),
//                           fontWeight: FontWeight.w700,
//                           fontSize: 13,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 28),

//                   // ── FIELDS ──
//                   _buildField(
//                     controller: _nameCtrl,
//                     label: 'FULL NAME',
//                     icon: Icons.person_outline_rounded,
//                     validator: (v) {
//                       if (v == null || v.trim().isEmpty) {
//                         return 'Name is required';
//                       }
//                       if (v.trim().length < 2) {
//                         return 'Name must be at least 2 characters';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 20),

//                   _buildField(
//                     controller: _emailCtrl,
//                     label: 'EMAIL',
//                     icon: Icons.email_outlined,
//                     keyboardType: TextInputType.emailAddress,
//                     validator: (v) {
//                       if (v == null || v.trim().isEmpty) {
//                         return 'Email is required';
//                       }
//                       if (!GetUtils.isEmail(v.trim())) {
//                         return 'Enter a valid email';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 20),

//                   _buildField(
//                     controller: _phoneCtrl,
//                     label: 'PHONE NUMBER',
//                     icon: Icons.phone_outlined,
//                     keyboardType: TextInputType.phone,
//                     inputFormatters: [
//                       FilteringTextInputFormatter.digitsOnly,
//                       LengthLimitingTextInputFormatter(15),
//                     ],
//                     validator: (v) {
//                       if (v != null && v.isNotEmpty && v.length < 7) {
//                         return 'Enter a valid phone number';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 40),

//                   // ── SAVE BUTTON ──
//                   GestureDetector(
//                     onTap: ctrl.isUpdating ? null : _save,
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 200),
//                       width: double.infinity,
//                       height: 56,
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: ctrl.isUpdating
//                               ? [Colors.grey.shade300, Colors.grey.shade300]
//                               : const [
//                                   Color(0xFF4CAF50),
//                                   Color(0xFF2E7D32),
//                                 ],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(16),
//                         boxShadow: ctrl.isUpdating
//                             ? []
//                             : [
//                                 BoxShadow(
//                                   color: const Color(0xFF4CAF50)
//                                       .withOpacity(0.35),
//                                   blurRadius: 16,
//                                   offset: const Offset(0, 6),
//                                 ),
//                               ],
//                       ),
//                       child: Center(
//                         child: ctrl.isUpdating
//                             ? const SizedBox(
//                                 width: 24,
//                                 height: 24,
//                                 child: CircularProgressIndicator(
//                                   color: Colors.white,
//                                   strokeWidth: 2.5,
//                                 ),
//                               )
//                             : const Text(
//                                 'Save Changes',
//                                 style: TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w700,
//                                   letterSpacing: 0.3,
//                                 ),
//                               ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }




// import 'dart:convert';
// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/core/constants/widgetHelpers.dart';
// import 'package:grocery_app/core/theme/app_colors.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:grocery_app/controllers/profile_controllers.dart';
// import 'package:grocery_app/core/constants/app_colors.dart';
// import 'package:grocery_app/core/theme/app_bar_extension.dart';
// import 'package:grocery_app/shared/widgets/app_text.dart';

// class EditProfileView extends StatefulWidget {
//   const EditProfileView({super.key});

//   @override
//   State<EditProfileView> createState() => _EditProfileViewState();
// }

// class _EditProfileViewState extends State<EditProfileView>
//     with SingleTickerProviderStateMixin {
//   final ProfileController _ctrl = Get.find<ProfileController>();

//   late final TextEditingController _nameCtrl;
//   late final TextEditingController _emailCtrl;
//   late final TextEditingController _phoneCtrl;

//   late final AnimationController _fadeCtrl;
//   late final Animation<double> _fadeAnim;

//   File? _pickedImage;
//   final _formKey = GlobalKey<FormState>();

//   @override
//   void initState() {
//     super.initState();
//     _nameCtrl = TextEditingController(text: _ctrl.name);
//     _emailCtrl = TextEditingController(text: _ctrl.email);
//     _phoneCtrl = TextEditingController(text: _ctrl.phone);

//     _fadeCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 400),
//     );
//     _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
//     _fadeCtrl.forward();
//   }

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     _emailCtrl.dispose();
//     _phoneCtrl.dispose();
//     _fadeCtrl.dispose();
//     super.dispose();
//   }

//   // ── IMAGE PICKER ──────────────────────────────────────
//   void _showImagePickerSheet() {
//     final theme = Theme.of(context);
    
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: theme.cardColor,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       builder: (_) => SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               AppText(
//                 'edit_change_photo'.tr,
//                 isBody: true,
//                 fontWeight: FontWeight.w800,
//                 color: theme.colorScheme.onSurface,
//               ),
//               const SizedBox(height: 20),
//               _sheetOption(
//                 icon: Icons.photo_library_outlined,
//                 label: 'edit_choose_from_gallery'.tr,
//                 color: const Color(0xFF1E88E5),
//                 bg: const Color(0xFFE3F2FD),
//                 onTap: () async {
//                   Get.back();
//                   final f = await _ctrl.pickImage(ImageSource.gallery);
//                   if (f != null) setState(() => _pickedImage = f);
//                 },
//               ),
//               const SizedBox(height: 12),
//               _sheetOption(
//                 icon: Icons.camera_alt_outlined,
//                 label: 'edit_take_photo'.tr,
//                 color: AppColors.primary,
//                 bg: AppColors.primary.withValues(alpha: 0.1),
//                 onTap: () async {
//                   Get.back();
//                   final f = await _ctrl.pickImage(ImageSource.camera);
//                   if (f != null) setState(() => _pickedImage = f);
//                 },
//               ),
//               if (_pickedImage != null || _ctrl.avatarUrl.isNotEmpty) ...[
//                 const SizedBox(height: 12),
//                 _sheetOption(
//                   icon: Icons.delete_outline_rounded,
//                   label: 'edit_remove_photo'.tr,
//                   color: AppColors.error,
//                   bg: AppColors.error.withValues(alpha: 0.1),
//                   onTap: () {
//                     Get.back();
//                     setState(() => _pickedImage = null);
//                   },
//                 ),
//               ],
//               const SizedBox(height: 8),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _sheetOption({
//     required IconData icon,
//     required String label,
//     required Color color,
//     required Color bg,
//     required VoidCallback onTap,
//   }) {
//     final theme = Theme.of(context);
    
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//         decoration: BoxDecoration(
//           color: bg,
//           borderRadius: BorderRadius.circular(14),
//         ),
//         child: Row(
//           children: [
//             Icon(icon, color: color, size: 22),
//             const SizedBox(width: 14),
//             AppText(
//               label,
//               isBody: true,
//               fontWeight: FontWeight.w600,
//               color: color,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── AVATAR ────────────────────────────────────────────
//   Widget _buildAvatar() {
//     final theme = Theme.of(context);
//     Widget imageWidget;

//     if (_pickedImage != null) {
//       imageWidget = Image.file(_pickedImage!, fit: BoxFit.cover);
//     } else if (_ctrl.avatarUrl.isNotEmpty) {
//       try {
//         final bytes = base64Decode(_ctrl.avatarUrl);
//         imageWidget = Image.memory(bytes, fit: BoxFit.cover,
//             errorBuilder: (_, __, ___) => _avatarFallback());
//       } catch (_) {
//         imageWidget = _avatarFallback();
//       }
//     } else {
//       imageWidget = _avatarFallback();
//     }

//     return Center(
//       child: Stack(
//         children: [
//           Container(
//             width: 100,
//             height: 100,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(color: AppColors.primary, width: 3),
//               boxShadow: [
//                 BoxShadow(
//                   color: AppColors.primary.withValues(alpha: 0.2),
//                   blurRadius: 16,
//                   spreadRadius: 2,
//                 ),
//               ],
//             ),
//             child: ClipOval(child: imageWidget),
//           ),
//           Positioned(
//             bottom: 0,
//             right: 0,
//             child: GestureDetector(
//               onTap: _showImagePickerSheet,
//               child: Container(
//                 width: 32,
//                 height: 32,
//                 decoration: BoxDecoration(
//                   color: AppColors.primary,
//                   shape: BoxShape.circle,
//                   border: Border.all(color: theme.cardColor, width: 2),
//                 ),
//                 child: const Icon(
//                   Icons.camera_alt_rounded,
//                   color: Colors.white,
//                   size: 16,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _avatarFallback() {
//     final theme = Theme.of(context);
    
//     return Container(
//       color: AppColors.primary.withValues(alpha: 0.1),
//       child: Center(
//         child: AppText(
//           _ctrl.name.isNotEmpty ? _ctrl.name[0].toUpperCase() : 'U',
//           fontSize: 36,
//           fontWeight: FontWeight.w800,
//           color: AppColors.primary,
//         ),
//       ),
//     );
//   }

//   // ── FIELD ─────────────────────────────────────────────
//   Widget _buildField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     TextInputType keyboardType = TextInputType.text,
//     String? Function(String?)? validator,
//     List<TextInputFormatter>? inputFormatters,
//   }) {
//     final theme = Theme.of(context);
    
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         AppText(
//           label,
//           isCaption: true,
//           fontWeight: FontWeight.w700,
//           color: AppColors.primary,
//          style: TextStyle(letterSpacing: 0.5),
//         ),
//         const SizedBox(height: 8),
//         TextFormField(
//           controller: controller,
//           keyboardType: keyboardType,
//           inputFormatters: inputFormatters,
//           validator: validator,
//           style: TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//             color: theme.colorScheme.onSurface,
//           ),
//           decoration: InputDecoration(
//             prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
//             filled: true,
//             fillColor: theme.cardColor,
//             contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: BorderSide(
//                 color: Colors.grey.shade200,
//                 width: 1.5,
//               ),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: const BorderSide(
//                 color: AppColors.primary,
//                 width: 2,
//               ),
//             ),
//             errorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: const BorderSide(
//                 color: AppColors.error,
//                 width: 1.5,
//               ),
//             ),
//             focusedErrorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: const BorderSide(
//                 color: AppColors.error,
//                 width: 2,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // ── SAVE ──────────────────────────────────────────────
//   Future<void> _save() async {
//     if (!_formKey.currentState!.validate()) return;
//     FocusScope.of(context).unfocus();

//     final success = await _ctrl.updateProfileFull(
//       name: _nameCtrl.text,
//       phone: _phoneCtrl.text,
//       email: _emailCtrl.text,
//       imageFile: _pickedImage,
//     );

//     if (success) Get.back();
//     WidgetHelpers.successSnackbar('success'.tr, 'profile_updated'.tr);

//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return Scaffold(
//       backgroundColor: theme.scaffoldBackgroundColor,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         forceMaterialTransparency: true,
//         elevation: 0,
//         systemOverlayStyle: context.statusBarStyle,
//         leading: GestureDetector(
//           onTap: () => Get.back(),
//           child: Container(
//             margin: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: theme.cardColor,
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withValues(alpha: 0.06),
//                   blurRadius: 8,
//                 ),
//               ],
//             ),
//             child: Icon(
//               Icons.arrow_back_ios_new_rounded,
//               size: 18,
//               color: theme.colorScheme.onSurface,
//             ),
//           ),
//         ),
//         title: AppText(
//           'edit_profile'.tr,
//           isTitle: true,
//           color: theme.colorScheme.onSurface,
//         ),
//         centerTitle: true,
//       ),
//       body: FadeTransition(
//         opacity: _fadeAnim,
//         child: GetBuilder<ProfileController>(
//           builder: (ctrl) => SingleChildScrollView(
//             physics: const BouncingScrollPhysics(),
//             padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // ── AVATAR ──
//                   const SizedBox(height: 8),
//                   _buildAvatar(),
//                   const SizedBox(height: 8),
//                   Center(
//                     child: TextButton(
//                       onPressed: _showImagePickerSheet,
//                       child: AppText(
//                         'edit_change_profile_photo'.tr,
//                         isButton: true,
//                         color: AppColors.primary,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 28),

//                   // ── FIELDS ──
//                   _buildField(
//                     controller: _nameCtrl,
//                     label: 'edit_full_name_label'.tr,
//                     icon: Icons.person_outline_rounded,
//                     validator: (v) {
//                       if (v == null || v.trim().isEmpty) {
//                         return 'edit_name_required'.tr;
//                       }
//                       if (v.trim().length < 2) {
//                         return 'edit_name_min_length'.tr;
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 20),

//                   _buildField(
//                     controller: _emailCtrl,
//                     label: 'edit_email_label'.tr,
//                     icon: Icons.email_outlined,
//                     keyboardType: TextInputType.emailAddress,
//                     validator: (v) {
//                       if (v == null || v.trim().isEmpty) {
//                         return 'edit_email_required'.tr;
//                       }
//                       if (!GetUtils.isEmail(v.trim())) {
//                         return 'edit_valid_email'.tr;
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 20),

//                   _buildField(
//                     controller: _phoneCtrl,
//                     label: 'edit_phone_label'.tr,
//                     icon: Icons.phone_outlined,
//                     keyboardType: TextInputType.phone,
//                     inputFormatters: [
//                       FilteringTextInputFormatter.digitsOnly,
//                       LengthLimitingTextInputFormatter(15),
//                     ],
//                     validator: (v) {
//                       if (v != null && v.isNotEmpty && v.length < 7) {
//                         return 'edit_valid_phone'.tr;
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 40),

//                   // ── SAVE BUTTON ──
//                   GestureDetector(
//                     onTap: ctrl.isUpdating ? null : _save,
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 200),
//                       width: double.infinity,
//                       height: 56,
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: ctrl.isUpdating
//                               ? [Colors.grey.shade300, Colors.grey.shade300]
//                               : [AppColors.primary, AppColors.success],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(16),
//                         boxShadow: ctrl.isUpdating
//                             ? []
//                             : [
//                                 BoxShadow(
//                                   color: AppColors.primary.withValues(alpha: 0.35),
//                                   blurRadius: 16,
//                                   offset: const Offset(0, 6),
//                                 ),
//                               ],
//                       ),
//                       child: Center(
//                         child: ctrl.isUpdating
//                             ? const SizedBox(
//                                 width: 24,
//                                 height: 24,
//                                 child: CircularProgressIndicator(
//                                   color: Colors.white,
//                                   strokeWidth: 2.5,
//                                 ),
//                               )
//                             : AppText(
//                                 'edit_save_changes'.tr,
//                                 isButton: true,
//                                 color: Colors.white,
//                                 style: TextStyle(letterSpacing: ctrl.isUpdating ? 0 : 0.3),
//                               ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }






// import 'dart:convert';
// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/core/constants/widgetHelpers.dart';
// import 'package:grocery_app/core/theme/app_colors.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:grocery_app/controllers/profile_controllers.dart';
// import 'package:grocery_app/core/constants/app_colors.dart';
// import 'package:grocery_app/core/theme/app_bar_extension.dart';
// import 'package:grocery_app/shared/widgets/app_text.dart';

// class EditProfileView extends StatefulWidget {
//   const EditProfileView({super.key});

//   @override
//   State<EditProfileView> createState() => _EditProfileViewState();
// }

// class _EditProfileViewState extends State<EditProfileView>
//     with SingleTickerProviderStateMixin {
//   final ProfileController _ctrl = Get.find<ProfileController>();

//   late final TextEditingController _nameCtrl;
//   late final TextEditingController _emailCtrl;
//   late final TextEditingController _phoneCtrl;
//   late final TextEditingController _addressCtrl;   // ← NEW

//   late final AnimationController _fadeCtrl;
//   late final Animation<double> _fadeAnim;

//   File? _pickedImage;
//   final _formKey = GlobalKey<FormState>();

//   @override
//   void initState() {
//     super.initState();
//     _nameCtrl    = TextEditingController(text: _ctrl.name);
//     _emailCtrl   = TextEditingController(text: _ctrl.email);
//     _phoneCtrl   = TextEditingController(text: _ctrl.phone);
//     _addressCtrl = TextEditingController(text: _ctrl.address);   // ← NEW

//     _fadeCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 400),
//     );
//     _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
//     _fadeCtrl.forward();
//   }

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     _emailCtrl.dispose();
//     _phoneCtrl.dispose();
//     _addressCtrl.dispose();   // ← NEW
//     _fadeCtrl.dispose();
//     super.dispose();
//   }

//   // ── IMAGE PICKER ──────────────────────────────────────
//   void _showImagePickerSheet() {
//     final theme = Theme.of(context);

//     showModalBottomSheet(
//       context: context,
//       backgroundColor: theme.cardColor,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       builder: (_) => SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               AppText(
//                 'edit_change_photo'.tr,
//                 isBody: true,
//                 fontWeight: FontWeight.w800,
//                 color: theme.colorScheme.onSurface,
//               ),
//               const SizedBox(height: 20),
//               _sheetOption(
//                 icon: Icons.photo_library_outlined,
//                 label: 'edit_choose_from_gallery'.tr,
//                 color: const Color(0xFF1E88E5),
//                 bg: const Color(0xFFE3F2FD),
//                 onTap: () async {
//                   Get.back();
//                   final f = await _ctrl.pickImage(ImageSource.gallery);
//                   if (f != null) setState(() => _pickedImage = f);
//                 },
//               ),
//               const SizedBox(height: 12),
//               _sheetOption(
//                 icon: Icons.camera_alt_outlined,
//                 label: 'edit_take_photo'.tr,
//                 color: AppColors.primary,
//                 bg: AppColors.primary.withValues(alpha: 0.1),
//                 onTap: () async {
//                   Get.back();
//                   final f = await _ctrl.pickImage(ImageSource.camera);
//                   if (f != null) setState(() => _pickedImage = f);
//                 },
//               ),
//               if (_pickedImage != null || _ctrl.avatarUrl.isNotEmpty) ...[
//                 const SizedBox(height: 12),
//                 _sheetOption(
//                   icon: Icons.delete_outline_rounded,
//                   label: 'edit_remove_photo'.tr,
//                   color: AppColors.error,
//                   bg: AppColors.error.withValues(alpha: 0.1),
//                   onTap: () {
//                     Get.back();
//                     setState(() => _pickedImage = null);
//                   },
//                 ),
//               ],
//               const SizedBox(height: 8),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _sheetOption({
//     required IconData icon,
//     required String label,
//     required Color color,
//     required Color bg,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//         decoration: BoxDecoration(
//           color: bg,
//           borderRadius: BorderRadius.circular(14),
//         ),
//         child: Row(
//           children: [
//             Icon(icon, color: color, size: 22),
//             const SizedBox(width: 14),
//             AppText(
//               label,
//               isBody: true,
//               fontWeight: FontWeight.w600,
//               color: color,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── AVATAR ────────────────────────────────────────────
//   Widget _buildAvatar() {
//     final theme = Theme.of(context);
//     Widget imageWidget;

//     if (_pickedImage != null) {
//       imageWidget = Image.file(_pickedImage!, fit: BoxFit.cover);
//     } else if (_ctrl.avatarUrl.isNotEmpty) {
//       try {
//         final bytes = base64Decode(_ctrl.avatarUrl);
//         imageWidget = Image.memory(bytes, fit: BoxFit.cover,
//             errorBuilder: (_, __, ___) => _avatarFallback());
//       } catch (_) {
//         imageWidget = _avatarFallback();
//       }
//     } else {
//       imageWidget = _avatarFallback();
//     }

//     return Center(
//       child: Stack(
//         children: [
//           Container(
//             width: 100,
//             height: 100,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(color: AppColors.primary, width: 3),
//               boxShadow: [
//                 BoxShadow(
//                   color: AppColors.primary.withValues(alpha: 0.2),
//                   blurRadius: 16,
//                   spreadRadius: 2,
//                 ),
//               ],
//             ),
//             child: ClipOval(child: imageWidget),
//           ),
//           Positioned(
//             bottom: 0,
//             right: 0,
//             child: GestureDetector(
//               onTap: _showImagePickerSheet,
//               child: Container(
//                 width: 32,
//                 height: 32,
//                 decoration: BoxDecoration(
//                   color: AppColors.primary,
//                   shape: BoxShape.circle,
//                   border: Border.all(color: theme.cardColor, width: 2),
//                 ),
//                 child: const Icon(
//                   Icons.camera_alt_rounded,
//                   color: Colors.white,
//                   size: 16,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _avatarFallback() {
//     return Container(
//       color: AppColors.primary.withValues(alpha: 0.1),
//       child: Center(
//         child: AppText(
//           _ctrl.name.isNotEmpty ? _ctrl.name[0].toUpperCase() : 'U',
//           fontSize: 36,
//           fontWeight: FontWeight.w800,
//           color: AppColors.primary,
//         ),
//       ),
//     );
//   }

//   // ── FIELD ─────────────────────────────────────────────
//   Widget _buildField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     TextInputType keyboardType = TextInputType.text,
//     String? Function(String?)? validator,
//     List<TextInputFormatter>? inputFormatters,
//     int maxLines = 1,     // ← NEW
//     int? minLines,        // ← NEW
//   }) {
//     final theme = Theme.of(context);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         AppText(
//           label,
//           isCaption: true,
//           fontWeight: FontWeight.w700,
//           color: AppColors.primary,
//           style: const TextStyle(letterSpacing: 0.5),
//         ),
//         const SizedBox(height: 8),
//         TextFormField(
//           controller: controller,
//           keyboardType: keyboardType,
//           inputFormatters: inputFormatters,
//           validator: validator,
//           maxLines: maxLines,     // ← NEW
//           minLines: minLines,     // ← NEW
//           style: TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//             color: theme.colorScheme.onSurface,
//           ),
//           decoration: InputDecoration(
//             prefixIcon: Padding(
//               padding: EdgeInsets.only(
//                 left: 12,
//                 right: 12,
//                 top: maxLines > 1 ? 12 : 0,
//                 bottom: maxLines > 1 ? 12 : 0,
//               ),
//               child: Icon(icon, color: AppColors.primary, size: 20),
//             ),
//             prefixIconConstraints: const BoxConstraints(
//               minWidth: 44,
//               minHeight: 0,
//             ),
//             filled: true,
//             fillColor: theme.cardColor,
//             contentPadding:
//                 const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: BorderSide(
//                 color: Colors.grey.shade200,
//                 width: 1.5,
//               ),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: const BorderSide(
//                 color: AppColors.primary,
//                 width: 2,
//               ),
//             ),
//             errorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: const BorderSide(
//                 color: AppColors.error,
//                 width: 1.5,
//               ),
//             ),
//             focusedErrorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(14),
//               borderSide: const BorderSide(
//                 color: AppColors.error,
//                 width: 2,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // ── SAVE ──────────────────────────────────────────────
//   Future<void> _save() async {
//     if (!_formKey.currentState!.validate()) return;
//     FocusScope.of(context).unfocus();

//     final success = await _ctrl.updateProfileFull(
//       name: _nameCtrl.text,
//       phone: _phoneCtrl.text,
//       email: _emailCtrl.text,
//       address: _addressCtrl.text,   // ← NEW
//       imageFile: _pickedImage,
//     );

//     if (success) Get.back();
//     WidgetHelpers.successSnackbar('success'.tr, 'profile_updated'.tr);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return Scaffold(
//       backgroundColor: theme.scaffoldBackgroundColor,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         forceMaterialTransparency: true,
//         elevation: 0,
//         systemOverlayStyle: context.statusBarStyle,
//         leading: GestureDetector(
//           onTap: () => Get.back(),
//           child: Container(
//             margin: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: theme.cardColor,
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withValues(alpha: 0.06),
//                   blurRadius: 8,
//                 ),
//               ],
//             ),
//             child: Icon(
//               Icons.arrow_back_ios_new_rounded,
//               size: 18,
//               color: theme.colorScheme.onSurface,
//             ),
//           ),
//         ),
//         title: AppText(
//           'edit_profile'.tr,
//           isTitle: true,
//           color: theme.colorScheme.onSurface,
//         ),
//         centerTitle: true,
//       ),
//       body: FadeTransition(
//         opacity: _fadeAnim,
//         child: GetBuilder<ProfileController>(
//           builder: (ctrl) => SingleChildScrollView(
//             physics: const BouncingScrollPhysics(),
//             padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // ── AVATAR ──
//                   const SizedBox(height: 8),
//                   _buildAvatar(),
//                   const SizedBox(height: 8),
//                   Center(
//                     child: TextButton(
//                       onPressed: _showImagePickerSheet,
//                       child: AppText(
//                         'edit_change_profile_photo'.tr,
//                         isButton: true,
//                         color: AppColors.primary,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 28),

//                   // ── FIELDS ──
//                   _buildField(
//                     controller: _nameCtrl,
//                     label: 'edit_full_name_label'.tr,
//                     icon: Icons.person_outline_rounded,
//                     validator: (v) {
//                       if (v == null || v.trim().isEmpty) {
//                         return 'edit_name_required'.tr;
//                       }
//                       if (v.trim().length < 2) {
//                         return 'edit_name_min_length'.tr;
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 20),

//                   _buildField(
//                     controller: _emailCtrl,
//                     label: 'edit_email_label'.tr,
//                     icon: Icons.email_outlined,
//                     keyboardType: TextInputType.emailAddress,
//                     validator: (v) {
//                       if (v == null || v.trim().isEmpty) {
//                         return 'edit_email_required'.tr;
//                       }
//                       if (!GetUtils.isEmail(v.trim())) {
//                         return 'edit_valid_email'.tr;
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 20),

//                   _buildField(
//                     controller: _phoneCtrl,
//                     label: 'edit_phone_label'.tr,
//                     icon: Icons.phone_outlined,
//                     keyboardType: TextInputType.phone,
//                     inputFormatters: [
//                       FilteringTextInputFormatter.digitsOnly,
//                       LengthLimitingTextInputFormatter(15),
//                     ],
//                     validator: (v) {
//                       if (v != null && v.isNotEmpty && v.length < 7) {
//                         return 'edit_valid_phone'.tr;
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 20),

//                   // ── ADDRESS FIELD (NEW) ──
//                   _buildField(
//                     controller: _addressCtrl,
//                     label: 'edit_address_label'.tr,
//                     icon: Icons.location_on_outlined,
//                     keyboardType: TextInputType.streetAddress,
//                     maxLines: 3,
//                     minLines: 2,
//                     validator: (v) {
//                       // Optional — allow empty so user can clear it.
//                       if (v != null &&
//                           v.trim().isNotEmpty &&
//                           v.trim().length < 10) {
//                         return 'valid_address_required'.tr;
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 40),

//                   // ── SAVE BUTTON ──
//                   GestureDetector(
//                     onTap: ctrl.isUpdating ? null : _save,
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 200),
//                       width: double.infinity,
//                       height: 56,
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: ctrl.isUpdating
//                               ? [Colors.grey.shade300, Colors.grey.shade300]
//                               : [AppColors.primary, AppColors.success],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(16),
//                         boxShadow: ctrl.isUpdating
//                             ? []
//                             : [
//                                 BoxShadow(
//                                   color: AppColors.primary
//                                       .withValues(alpha: 0.35),
//                                   blurRadius: 16,
//                                   offset: const Offset(0, 6),
//                                 ),
//                               ],
//                       ),
//                       child: Center(
//                         child: ctrl.isUpdating
//                             ? const SizedBox(
//                                 width: 24,
//                                 height: 24,
//                                 child: CircularProgressIndicator(
//                                   color: Colors.white,
//                                   strokeWidth: 2.5,
//                                 ),
//                               )
//                             : AppText(
//                                 'edit_save_changes'.tr,
//                                 isButton: true,
//                                 color: Colors.white,
//                                 style: TextStyle(
//                                   letterSpacing:
//                                       ctrl.isUpdating ? 0 : 0.3,
//                                 ),
//                               ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }





import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key});

  @override
  State<EditProfileView> createState() =>
      _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView>
    with SingleTickerProviderStateMixin {
  final ProfileController _ctrl =
      Get.find<ProfileController>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  File? _pickedImage;

  // NEW
  bool _removeImage = false;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    _nameCtrl =
        TextEditingController(text: _ctrl.name);

    _emailCtrl =
        TextEditingController(text: _ctrl.email);

    _phoneCtrl =
        TextEditingController(text: _ctrl.phone);

    _addressCtrl =
        TextEditingController(text: _ctrl.address);

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _fadeAnim = CurvedAnimation(
      parent: _fadeCtrl,
      curve: Curves.easeOut,
    );

    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();

    _fadeCtrl.dispose();

    super.dispose();
  }

  // ─────────────────────────────────────────────────────
  // IMAGE PICKER SHEET
  // ─────────────────────────────────────────────────────

  void _showImagePickerSheet() {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 20,
            horizontal: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              AppText(
                'edit_change_photo'.tr,
                isBody: true,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),

              const SizedBox(height: 20),

              // ─────────────────────────────
              // GALLERY
              // ─────────────────────────────

              _sheetOption(
                icon: Icons.photo_library_outlined,
                label:
                    'edit_choose_from_gallery'.tr,
                color: const Color(0xFF1E88E5),
                bg: const Color(0xFFE3F2FD),
                onTap: () async {
                  Get.back();

                  final f = await _ctrl.pickImage(
                    ImageSource.gallery,
                  );

                  if (f != null) {
                    setState(() {
                      _pickedImage = f;

                      // User selected a new image,
                      // so cancel remove operation.
                      _removeImage = false;
                    });
                  }
                },
              ),

              const SizedBox(height: 12),

              // ─────────────────────────────
              // CAMERA
              // ─────────────────────────────

              _sheetOption(
                icon: Icons.camera_alt_outlined,
                label: 'edit_take_photo'.tr,
                color: AppColors.primary,
                bg: AppColors.primary.withValues(
                  alpha: 0.1,
                ),
                onTap: () async {
                  Get.back();

                  final f = await _ctrl.pickImage(
                    ImageSource.camera,
                  );

                  if (f != null) {
                    setState(() {
                      _pickedImage = f;

                      // User selected a new image,
                      // so cancel remove operation.
                      _removeImage = false;
                    });
                  }
                },
              ),

              // ─────────────────────────────
              // REMOVE PHOTO
              // ─────────────────────────────

              if (_pickedImage != null ||
                  _ctrl.avatarUrl.isNotEmpty) ...[
                const SizedBox(height: 12),

                _sheetOption(
                  icon:
                      Icons.delete_outline_rounded,
                  label: 'edit_remove_photo'.tr,
                  color: AppColors.error,
                  bg: AppColors.error.withValues(
                    alpha: 0.1,
                  ),
                  onTap: () {
                    Get.back();

                    setState(() {
                      // Remove temporary image
                      _pickedImage = null;

                      // IMPORTANT:
                      // Tell controller to delete
                      // stored Firestore Base64 image.
                      _removeImage = true;
                    });
                  },
                ),
              ],

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────
  // SHEET OPTION
  // ─────────────────────────────────────────────────────

  Widget _sheetOption({
    required IconData icon,
    required String label,
    required Color color,
    required Color bg,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: color,
              size: 22,
            ),

            const SizedBox(width: 14),

            AppText(
              label,
              isBody: true,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────
  // AVATAR
  // ─────────────────────────────────────────────────────

  Widget _buildAvatar() {
    final theme = Theme.of(context);

    Widget imageWidget;

    // ─────────────────────────────────────────
    // NEWLY PICKED IMAGE
    // ─────────────────────────────────────────

    if (_pickedImage != null) {
      imageWidget = Image.file(
        _pickedImage!,
        fit: BoxFit.cover,
      );
    }

    // ─────────────────────────────────────────
    // REMOVE IMAGE REQUESTED
    // ─────────────────────────────────────────

    else if (_removeImage) {
      imageWidget = _avatarFallback();
    }

    // ─────────────────────────────────────────
    // EXISTING BASE64 IMAGE
    // ─────────────────────────────────────────

    else if (_ctrl.avatarUrl.isNotEmpty) {
      try {
        final bytes =
            base64Decode(_ctrl.avatarUrl);

        imageWidget = Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              _avatarFallback(),
        );
      } catch (_) {
        imageWidget = _avatarFallback();
      }
    }

    // ─────────────────────────────────────────
    // NO IMAGE
    // ─────────────────────────────────────────

    else {
      imageWidget = _avatarFallback();
    }

    return Center(
      child: Stack(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(
                    alpha: 0.2,
                  ),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ClipOval(
              child: imageWidget,
            ),
          ),

          // ─────────────────────────────
          // CAMERA BUTTON
          // ─────────────────────────────

          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _showImagePickerSheet,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.cardColor,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────
  // AVATAR FALLBACK
  // ─────────────────────────────────────────────────────

  Widget _avatarFallback() {
    return Container(
      color: AppColors.primary.withValues(
        alpha: 0.1,
      ),
      child: Center(
        child: AppText(
          _ctrl.name.isNotEmpty
              ? _ctrl.name[0].toUpperCase()
              : 'U',
          fontSize: 36,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────
  // FIELD
  // ─────────────────────────────────────────────────────

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType =
        TextInputType.text,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    int? minLines,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        AppText(
          label,
          isCaption: true,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
          style: const TextStyle(
            letterSpacing: 0.5,
          ),
        ),

        const SizedBox(height: 8),

        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          maxLines: maxLines,
          minLines: minLines,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color:
                theme.colorScheme.onSurface,
          ),
          decoration: InputDecoration(
            prefixIcon: Padding(
              padding: EdgeInsets.only(
                left: 12,
                right: 12,
                top: maxLines > 1 ? 12 : 0,
                bottom: maxLines > 1 ? 12 : 0,
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            prefixIconConstraints:
                const BoxConstraints(
              minWidth: 44,
              minHeight: 0,
            ),
            filled: true,
            fillColor: theme.cardColor,
            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(14),
              borderSide:
                  BorderSide.none,
            ),
            enabledBorder:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(14),
              borderSide: BorderSide(
                color: Colors.grey.shade200,
                width: 1.5,
              ),
            ),
            focusedBorder:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(14),
              borderSide:
                  const BorderSide(
                color: AppColors.primary,
                width: 2,
              ),
            ),
            errorBorder:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(14),
              borderSide:
                  const BorderSide(
                color: AppColors.error,
                width: 1.5,
              ),
            ),
            focusedErrorBorder:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(14),
              borderSide:
                  const BorderSide(
                color: AppColors.error,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────
  // SAVE
  // ─────────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final success =
        await _ctrl.updateProfileFull(
      name: _nameCtrl.text,
      phone: _phoneCtrl.text,
      email: _emailCtrl.text,
      address: _addressCtrl.text,
      imageFile: _pickedImage,

      // IMPORTANT
      removeImage: _removeImage,
    );

    if (success) {
      Get.back();

      WidgetHelpers.successSnackbar(
        'success'.tr,
        'profile_updated'.tr,
      );
    }
  }

  // ─────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor:
          theme.scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle:
            context.statusBarStyle,

        leading: GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            margin:
                const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.cardColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: 0.06,
                  ),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color:
                  theme.colorScheme.onSurface,
            ),
          ),
        ),

        title: AppText(
          'edit_profile'.tr,
          isTitle: true,
          color:
              theme.colorScheme.onSurface,
        ),

        centerTitle: true,
      ),

      body: FadeTransition(
        opacity: _fadeAnim,
        child:
            GetBuilder<ProfileController>(
          builder: (ctrl) =>
              SingleChildScrollView(
            physics:
                const BouncingScrollPhysics(),
            padding:
                const EdgeInsets.fromLTRB(
              20,
              8,
              20,
              40,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  // ─────────────────────
                  // AVATAR
                  // ─────────────────────

                  const SizedBox(height: 8),

                  _buildAvatar(),

                  const SizedBox(height: 8),

                  Center(
                    child: TextButton(
                      onPressed:
                          _showImagePickerSheet,
                      child: AppText(
                        'edit_change_profile_photo'
                            .tr,
                        isButton: true,
                        color:
                            AppColors.primary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ─────────────────────
                  // NAME
                  // ─────────────────────

                  _buildField(
                    controller: _nameCtrl,
                    label:
                        'edit_full_name_label'.tr,
                    icon: Icons
                        .person_outline_rounded,
                    validator: (v) {
                      if (v == null ||
                          v.trim().isEmpty) {
                        return 'edit_name_required'
                            .tr;
                      }

                      if (v.trim().length < 2) {
                        return 'edit_name_min_length'
                            .tr;
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // ─────────────────────
                  // EMAIL
                  // ─────────────────────

                  _buildField(
                    controller: _emailCtrl,
                    label:
                        'edit_email_label'.tr,
                    icon:
                        Icons.email_outlined,
                    keyboardType:
                        TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null ||
                          v.trim().isEmpty) {
                        return 'edit_email_required'
                            .tr;
                      }

                      if (!GetUtils.isEmail(
                        v.trim(),
                      )) {
                        return 'edit_valid_email'
                            .tr;
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // ─────────────────────
                  // PHONE
                  // ─────────────────────

                  _buildField(
                    controller: _phoneCtrl,
                    label:
                        'edit_phone_label'.tr,
                    icon:
                        Icons.phone_outlined,
                    keyboardType:
                        TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter
                          .digitsOnly,
                      LengthLimitingTextInputFormatter(
                        15,
                      ),
                    ],
                    validator: (v) {
                      if (v != null &&
                          v.isNotEmpty &&
                          v.length < 7) {
                        return 'edit_valid_phone'
                            .tr;
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // ─────────────────────
                  // ADDRESS
                  // ─────────────────────

                  _buildField(
                    controller:
                        _addressCtrl,
                    label:
                        'edit_address_label'.tr,
                    icon: Icons
                        .location_on_outlined,
                    keyboardType:
                        TextInputType.streetAddress,
                    maxLines: 3,
                    minLines: 2,
                    validator: (v) {
                      if (v != null &&
                          v.trim().isNotEmpty &&
                          v.trim().length < 10) {
                        return 'valid_address_required'
                            .tr;
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 40),

                  // ─────────────────────
                  // SAVE BUTTON
                  // ─────────────────────

                  GestureDetector(
                    onTap: ctrl.isUpdating
                        ? null
                        : _save,
                    child: AnimatedContainer(
                      duration:
                          const Duration(
                        milliseconds: 200,
                      ),
                      width: double.infinity,
                      height: 56,
                      decoration:
                          BoxDecoration(
                        gradient:
                            LinearGradient(
                          colors:
                              ctrl.isUpdating
                                  ? [
                                      Colors.grey
                                          .shade300,
                                      Colors.grey
                                          .shade300,
                                    ]
                                  : [
                                      AppColors
                                          .primary,
                                      AppColors
                                          .success,
                                    ],
                          begin:
                              Alignment.topLeft,
                          end:
                              Alignment.bottomRight,
                        ),
                        borderRadius:
                            BorderRadius
                                .circular(16),
                        boxShadow:
                            ctrl.isUpdating
                                ? []
                                : [
                                    BoxShadow(
                                      color: AppColors
                                          .primary
                                          .withValues(
                                        alpha:
                                            0.35,
                                      ),
                                      blurRadius:
                                          16,
                                      offset:
                                          const Offset(
                                        0,
                                        6,
                                      ),
                                    ),
                                  ],
                      ),
                      child: Center(
                        child: ctrl.isUpdating
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child:
                                    CircularProgressIndicator(
                                  color:
                                      Colors.white,
                                  strokeWidth:
                                      2.5,
                                ),
                              )
                            : AppText(
                                'edit_save_changes'
                                    .tr,
                                isButton: true,
                                color:
                                    Colors.white,
                                style:
                                    TextStyle(
                                  letterSpacing:
                                      ctrl.isUpdating
                                          ? 0
                                          : 0.3,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}