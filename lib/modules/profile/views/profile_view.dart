// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';

// import 'package:grocery_app/controllers/profile_controllers.dart';

// class ProfileView extends StatefulWidget {
//   const ProfileView({super.key});

//   @override
//   State<ProfileView> createState() => _ProfileViewState();
// }

// class _ProfileViewState extends State<ProfileView>
//     with TickerProviderStateMixin {
//   late final AnimationController _fadeCtrl;
//   late final Animation<double> _fadeAnim;
//   late final ProfileController ctrl;

//   @override
//   void initState() {
//     super.initState();
//     // ✅ Find existing instance — registered by NavigationBinding
//     ctrl = Get.find<ProfileController>();
//     // Refresh data when profile screen opens
//     ctrl.loadUserData();

//     _fadeCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 500));
//     _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
//     _fadeCtrl.forward();
//   }

//   @override
//   void dispose() {
//     _fadeCtrl.dispose();
//     super.dispose(); // ← do NOT delete ProfileController here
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
//                   color: Colors.black.withOpacity(0.07),
//                   blurRadius: 8,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: const Icon(Icons.arrow_back_ios_new_rounded,
//                 size: 16, color: Color(0xFF1A1A2E)),
//           ),
//         ),
//         title: const Text(
//           'My Profile',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w800,
//             color: Color(0xFF1A1A2E),
//           ),
//         ),
//         centerTitle: true,
//         actions: [
//           GestureDetector(
//             onTap: () => Get.toNamed('/edit-profile'),
//             child: Container(
//               margin: const EdgeInsets.all(8),
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFE8F5E9),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: const Text(
//                 'Edit',
//                 style: TextStyle(
//                   color: Color(0xFF4CAF50),
//                   fontSize: 12,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: FadeTransition(
//         opacity: _fadeAnim,
//         child: GetBuilder<ProfileController>(
//           builder: (ctrl) {
//             return SingleChildScrollView(
//               physics: const BouncingScrollPhysics(),
//               child: Column(
//                 children: [
//                   // ── PROFILE HEADER ──
//                   _buildProfileHeader(ctrl),
//                   const SizedBox(height: 24),

//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 20),
//                     child: Column(
//                       children: [
//                         // ── ORDER STATS ──
//                         _buildOrderStats(ctrl),
//                         const SizedBox(height: 24),

//                         // ── ACCOUNT SECTION ──
//                         _buildSectionTitle('Account'),
//                         const SizedBox(height: 12),
//                         _buildMenuCard([
//                           _MenuItem(
//                             icon: Icons.person_outline_rounded,
//                             label: 'Personal Information',
//                             iconBg: const Color(0xFFE3F2FD),
//                             iconColor: const Color(0xFF1E88E5),
//                             onTap: () => Get.toNamed('/edit-profile'),
//                           ),
//                           _MenuItem(
//                             icon: Icons.location_on_outlined,
//                             label: 'My Addresses',
//                             iconBg: const Color(0xFFE8F5E9),
//                             iconColor: const Color(0xFF4CAF50),
//                             onTap: () => Get.toNamed('/addresses'),
//                           ),
//                           _MenuItem(
//                             icon: Icons.payment_outlined,
//                             label: 'Payment Methods',
//                             iconBg: const Color(0xFFFFF3E0),
//                             iconColor: const Color(0xFFFF9800),
//                             onTap: () => Get.toNamed('/payment-methods'),
//                           ),
//                         ]),
//                         const SizedBox(height: 20),

//                         // ── ORDERS SECTION ──
//                         _buildSectionTitle('Orders'),
//                         const SizedBox(height: 12),
//                         _buildMenuCard([
//                           _MenuItem(
//                             icon: Icons.receipt_long_outlined,
//                             label: 'Order History',
//                             iconBg: const Color(0xFFF3E5F5),
//                             iconColor: const Color(0xFF9C27B0),
//                             onTap: () => Get.toNamed('/order-history'),
//                           ),
//                           _MenuItem(
//                             icon: Icons.local_shipping_outlined,
//                             label: 'Track Order',
//                             iconBg: const Color(0xFFE8F5E9),
//                             iconColor: const Color(0xFF4CAF50),
//                             onTap: () => Get.toNamed('/track-order'),
//                           ),
//                           _MenuItem(
//                             icon: Icons.replay_outlined,
//                             label: 'Returns & Refunds',
//                             iconBg: const Color(0xFFFFEBEE),
//                             iconColor: const Color(0xFFE53935),
//                             onTap: () => Get.toNamed('/returns'),
//                           ),
//                         ]),
//                         const SizedBox(height: 20),

//                         // ── PREFERENCES SECTION ──
//                         _buildSectionTitle('Preferences'),
//                         const SizedBox(height: 12),
//                         _buildMenuCard([
//                           _MenuItem(
//                             icon: Icons.notifications_outlined,
//                             label: 'Notifications',
//                             iconBg: const Color(0xFFFFF3E0),
//                             iconColor: const Color(0xFFFF9800),
//                             onTap: () => Get.toNamed('/notifications'),
//                             trailing: _buildToggle(
//                                 ctrl.notificationsEnabled,
//                                 (v) => ctrl.toggleNotifications(v)),
//                           ),
//                           _MenuItem(
//                             icon: Icons.dark_mode_outlined,
//                             label: 'Dark Mode',
//                             iconBg: const Color(0xFF1A1A2E).withOpacity(0.08),
//                             iconColor: const Color(0xFF1A1A2E),
//                             onTap: () {},
//                             trailing: _buildToggle(
//                                 ctrl.darkModeEnabled,
//                                 (v) => ctrl.toggleDarkMode(v)),
//                           ),
//                           _MenuItem(
//                             icon: Icons.language_outlined,
//                             label: 'Language',
//                             iconBg: const Color(0xFFE3F2FD),
//                             iconColor: const Color(0xFF1E88E5),
//                             onTap: () {},
//                             value: ctrl.selectedLanguage,
//                           ),
//                         ]),
//                         const SizedBox(height: 20),

//                         // ── SUPPORT SECTION ──
//                         _buildSectionTitle('Support'),
//                         const SizedBox(height: 12),
//                         _buildMenuCard([
//                           _MenuItem(
//                             icon: Icons.help_outline_rounded,
//                             label: 'Help & Support',
//                             iconBg: const Color(0xFFE8F5E9),
//                             iconColor: const Color(0xFF4CAF50),
//                             onTap: () => Get.toNamed('/support'),
//                           ),
//                           _MenuItem(
//                             icon: Icons.privacy_tip_outlined,
//                             label: 'Privacy Policy',
//                             iconBg: const Color(0xFFF3E5F5),
//                             iconColor: const Color(0xFF9C27B0),
//                             onTap: () => Get.toNamed('/privacy'),
//                           ),
//                           _MenuItem(
//                             icon: Icons.star_outline_rounded,
//                             label: 'Rate Our App',
//                             iconBg: const Color(0xFFFFF9C4),
//                             iconColor: const Color(0xFFF9A825),
//                             onTap: () {},
//                           ),
//                         ]),
//                         const SizedBox(height: 20),

//                         // ── LOGOUT BUTTON ──
//                         _buildLogoutButton(ctrl),
//                         const SizedBox(height: 12),

//                         // App version
//                         Text(
//                           'Version 1.0.0',
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: Colors.grey[400],
//                           ),
//                         ),
//                         const SizedBox(height: 40),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   // ── PROFILE HEADER ──────────────────────────────────────
//   Widget _buildProfileHeader(ProfileController ctrl) {
//     return Container(
//       width: double.infinity,
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.only(
//           bottomLeft: Radius.circular(32),
//           bottomRight: Radius.circular(32),
//         ),
//       ),
//       padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
//       child: Column(
//         children: [
//           // Avatar
//           Stack(
//             alignment: Alignment.bottomRight,
//             children: [
//               Container(
//                 width: 90,
//                 height: 90,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: Colors.white.withOpacity(0.2),
//                   border: Border.all(color: Colors.white, width: 3),
//                 ),
//                 child: ClipOval(
//                   child: ctrl.avatarUrl.isNotEmpty
//                       ? Image.network(ctrl.avatarUrl, fit: BoxFit.cover,
//                           errorBuilder: (_, __, ___) =>
//                               _buildAvatarFallback(ctrl.name))
//                       : _buildAvatarFallback(ctrl.name),
//                 ),
//               ),
//               Container(
//                 width: 26,
//                 height: 26,
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   shape: BoxShape.circle,
//                   boxShadow: [
//                     BoxShadow(
//                         color: Colors.black.withOpacity(0.15), blurRadius: 6)
//                   ],
//                 ),
//                 child: const Icon(Icons.camera_alt_rounded,
//                     size: 14, color: Color(0xFF4CAF50)),
//               ),
//             ],
//           ),
//           const SizedBox(height: 14),
//           Text(
//             ctrl.name,
//             style: const TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.w800,
//               color: Colors.white,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             ctrl.email,
//             style: TextStyle(
//               fontSize: 13,
//               color: Colors.white.withOpacity(0.8),
//             ),
//           ),
//           const SizedBox(height: 4),
//           if (ctrl.phone.isNotEmpty)
//             Text(
//               ctrl.phone,
//               style: TextStyle(
//                 fontSize: 12,
//                 color: Colors.white.withOpacity(0.7),
//               ),
//             ),
//           const SizedBox(height: 12),
//           // Member badge
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(20),
//               border: Border.all(color: Colors.white.withOpacity(0.4)),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const Icon(Icons.verified_rounded,
//                     color: Colors.white, size: 14),
//                 const SizedBox(width: 6),
//                 // Text(
//                 //   ctrl.membershipLevel,
//                 //   style: const TextStyle(
//                 //     color: Colors.white,
//                 //     fontSize: 12,
//                 //     fontWeight: FontWeight.w700,
//                 //   ),
//                 // ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildAvatarFallback(String name) {
//     return Container(
//       color: Colors.white.withOpacity(0.3),
//       child: Center(
//         child: Text(
//           name.isNotEmpty ? name[0].toUpperCase() : 'U',
//           style: const TextStyle(
//             fontSize: 36,
//             fontWeight: FontWeight.w800,
//             color: Colors.white,
//           ),
//         ),
//       ),
//     );
//   }

//   // ── ORDER STATS ─────────────────────────────────────────
//   Widget _buildOrderStats(ProfileController ctrl) {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           _StatItem(
//               value: '${ctrl.totalOrders}',
//               label: 'Orders',
//               icon: '📦'),
//           _buildDivider(),
//           _StatItem(
//               value: '${ctrl.totalFavourites}',
//               label: 'Saved',
//               icon: '❤️'),
//           _buildDivider(),
//           _StatItem(
//               value: 'Rs ${ctrl.totalSpent.toStringAsFixed(0)}',
//               label: 'Spent',
//               icon: '💰'),
//         ],
//       ),
//     );
//   }

//   Widget _buildDivider() {
//     return Container(height: 40, width: 1, color: Colors.grey[200]);
//   }

//   // ── SECTION TITLE ───────────────────────────────────────
//   Widget _buildSectionTitle(String title) {
//     return Align(
//       alignment: Alignment.centerLeft,
//       child: Text(
//         title,
//         style: const TextStyle(
//           fontSize: 15,
//           fontWeight: FontWeight.w800,
//           color: Color(0xFF1A1A2E),
//         ),
//       ),
//     );
//   }

//   // ── MENU CARD ───────────────────────────────────────────
//   Widget _buildMenuCard(List<_MenuItem> items) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         children: items.asMap().entries.map((entry) {
//           final isLast = entry.key == items.length - 1;
//           return Column(
//             children: [
//               _buildMenuTile(entry.value),
//               if (!isLast)
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                   child: Divider(
//                       height: 1, color: Colors.grey[100]),
//                 ),
//             ],
//           );
//         }).toList(),
//       ),
//     );
//   }

//   Widget _buildMenuTile(_MenuItem item) {
//     return GestureDetector(
//       onTap: item.onTap,
//       child: Container(
//         color: Colors.transparent,
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//         child: Row(
//           children: [
//             Container(
//               width: 38,
//               height: 38,
//               decoration: BoxDecoration(
//                 color: item.iconBg,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Icon(item.icon, color: item.iconColor, size: 18),
//             ),
//             const SizedBox(width: 14),
//             Expanded(
//               child: Text(
//                 item.label,
//                 style: const TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: Color(0xFF1A1A2E),
//                 ),
//               ),
//             ),
//             if (item.trailing != null) item.trailing!,
//             if (item.value != null)
//               Text(
//                 item.value!,
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: Colors.grey[500],
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             if (item.trailing == null && item.value == null)
//               Icon(Icons.chevron_right_rounded,
//                   color: Colors.grey[400], size: 20),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildToggle(bool value, Function(bool) onChanged) {
//     return Transform.scale(
//       scale: 0.85,
//       child: Switch(
//         value: value,
//         onChanged: onChanged,
//         activeColor: const Color(0xFF4CAF50),
//         materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//       ),
//     );
//   }

//   // ── LOGOUT BUTTON ───────────────────────────────────────
//   Widget _buildLogoutButton(ProfileController ctrl) {
//     return GestureDetector(
//       onTap: () => _showLogoutDialog(ctrl),
//       child: Container(
//         width: double.infinity,
//         height: 54,
//         decoration: BoxDecoration(
//           color: const Color(0xFFFFEBEE),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: const Color(0xFFFFCDD2)),
//         ),
//         child: const Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.logout_rounded, color: Color(0xFFE53935), size: 20),
//             SizedBox(width: 10),
//             Text(
//               'Log Out',
//               style: TextStyle(
//                 color: Color(0xFFE53935),
//                 fontSize: 15,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showLogoutDialog(ProfileController ctrl) {
//     Get.dialog(
//       AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Text(
//           'Log Out?',
//           style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
//         ),
//         content: const Text(
//           'Are you sure you want to log out of your account?',
//           style: TextStyle(color: Colors.grey, fontSize: 13),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(),
//             child: const Text('Cancel',
//                 style: TextStyle(
//                     color: Colors.grey, fontWeight: FontWeight.w600)),
//           ),
//           TextButton(
//             onPressed: () {
//               Get.back();
//               ctrl.logout();
//             },
//             child: const Text('Log Out',
//                 style: TextStyle(
//                     color: Color(0xFFE53935),
//                     fontWeight: FontWeight.w700)),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── STAT ITEM ───────────────────────────────────────────────
// class _StatItem extends StatelessWidget {
//   final String value;
//   final String label;
//   final String icon;

//   const _StatItem({
//     required this.value,
//     required this.label,
//     required this.icon,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: Column(
//         children: [
//           Text(icon, style: const TextStyle(fontSize: 22)),
//           const SizedBox(height: 6),
//           Text(
//             value,
//             style: const TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.w800,
//               color: Color(0xFF1A1A2E),
//             ),
//           ),
//           const SizedBox(height: 2),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 11,
//               color: Colors.grey[500],
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── MENU ITEM MODEL ─────────────────────────────────────────
// class _MenuItem {
//   final IconData icon;
//   final String label;
//   final Color iconBg;
//   final Color iconColor;
//   final VoidCallback onTap;
//   final Widget? trailing;
//   final String? value;

//   const _MenuItem({
//     required this.icon,
//     required this.label,
//     required this.iconBg,
//     required this.iconColor,
//     required this.onTap,
//     this.trailing,
//     this.value,
//   });
// }


















// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/language_controller.dart';
// import 'package:grocery_app/controllers/profile_controllers.dart';
// import 'package:grocery_app/core/constants/app_dialogues.dart';
// import 'package:grocery_app/core/constants/widgetHelpers.dart';
// import 'package:grocery_app/core/routes/app_routes.dart';
// import 'package:grocery_app/core/services/guest_mode_service.dart';

// class ProfileView extends StatefulWidget {
//   const ProfileView({super.key});

//   @override
//   State<ProfileView> createState() => _ProfileViewState();
// }

// class _ProfileViewState extends State<ProfileView>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController _fadeCtrl;
//   late final Animation<double>   _fadeAnim;
//   final languageController = Get.find<LanguageController>();

//   @override
//   void initState() {
//     super.initState();
//     _fadeCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 400));
//     _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
//     _fadeCtrl.forward();
//   }

//   @override
//   void dispose() {
//     _fadeCtrl.dispose();
//     super.dispose();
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
//         title:  Text(
//           'profile'.tr,
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w800,
//             color: Color(0xFF1A1A2E),
//           ),
//         ),
//         centerTitle: true,
//         actions: [
//           GestureDetector(
//             onTap: () => {},
//             // Get.toNamed(AppRoutes.editProfile),
//             child: Container(
//               margin: const EdgeInsets.all(8),
//               padding:
//                   const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFE8F5E9),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: GestureDetector(
//   onTap: () {
//     if (Get.find<GuestService>().isGuest) {
//       AppDialogs.showLoginRequired(
//         action: 'edit your profile',
//       );
//       return;
//     }

//     Get.toNamed(AppRoutes.editProfile);
//   },
//   child:  Text(
//     'edit'.tr,
//     style: TextStyle(
//       color: Color(0xFF4CAF50),
//       fontSize: 12,
//       fontWeight: FontWeight.w700,
//     ),
//   ),
// ),
//             ),
//           ),
//         ],
//       ),
//       body: FadeTransition(
//         opacity: _fadeAnim,
//         child: GetBuilder<ProfileController>(
//           builder: (ctrl) => SingleChildScrollView(
//             physics: const AlwaysScrollableScrollPhysics(),
//             child: Column(
//               children: [
//                 _buildHeader(ctrl),
//                 const SizedBox(height: 24),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   child: SafeArea(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // ── ACCOUNT ──
//                         _sectionTitle('account'.tr),
//                         const SizedBox(height: 12),
//                         _menuCard([
//                           _tile(
//                             icon: Icons.person_outline_rounded,
//                             label: 'personal_information'.tr,
//                             iconBg: const Color(0xFFE3F2FD),
//                             iconColor: const Color(0xFF1E88E5),
//                             onTap: () => {
//                               Fluttertoast.showToast(
//                                   msg: 'coming_soon'.tr,
//                                   toastLength: Toast.LENGTH_SHORT,
//                                   gravity: ToastGravity.CENTER,
//                                   backgroundColor: Colors.black.withOpacity(0.7),
//                                   textColor: Colors.white,
//                                   fontSize: 14.0)
//                             }
                            
//                             // Get.toNamed(AppRoutes.editProfile),
//                           ),
//                           _tile(
//                             icon: Icons.receipt_long_outlined,
//                             label: 'order_history'.tr,
//                             iconBg: const Color(0xFFF3E5F5),
//                             iconColor: const Color(0xFF9C27B0),
//                             onTap: () => Get.toNamed(AppRoutes.orders),
//                           ),
//                           _tile(
//                             icon: Icons.location_on_outlined,
//                             label: 'saved_addresses'.tr,
//                             iconBg: const Color(0xFFE8F5E9),
//                             iconColor: const Color(0xFF4CAF50),
//                             onTap: () {
//                               Fluttertoast.showToast(
//                                   msg: 'coming_soon'.tr,
//                                   toastLength: Toast.LENGTH_SHORT,
//                                   gravity: ToastGravity.CENTER,
//                                   backgroundColor: Colors.black.withOpacity(0.7),
//                                   textColor: Colors.white,
//                                   fontSize: 14.0);
//                             },
//                           ),
//                         ]),
//                         const SizedBox(height: 20),
                    
//                         // ── PREFERENCES ──
//                         _sectionTitle('preferences'.tr),
//                         const SizedBox(height: 12),
//                         _menuCard([
//                           _tile(
//                             icon: Icons.notifications_outlined,
//                             label: 'notifications'.tr,
//                             iconBg: const Color(0xFFFFF3E0),
//                             iconColor: const Color(0xFFFF9800),
//                             onTap: () {},
//                             trailing: _toggle(ctrl.notificationsEnabled,
//                                 ctrl.toggleNotifications),
//                           ),
//                           _tile(
//                             icon: Icons.dark_mode_outlined,
//                             label: 'dark_mode'.tr,
//                             iconBg: const Color(0xFFEEEEEE),
//                             iconColor: const Color(0xFF1A1A2E),
//                             onTap: () {},
//                             trailing: _toggle(
//                                 ctrl.darkModeEnabled, ctrl.toggleDarkMode),
//                           ),
//                           // _tile(
//                           //   icon: Icons.language_outlined,
//                           //   label: 'Language',
//                           //   iconBg: const Color(0xFFE3F2FD),
//                           //   iconColor: const Color(0xFF1E88E5),
//                           //   onTap: () {
//                           //     Fluttertoast.showToast(
//                           //         msg: 'Comming soon!',
//                           //         toastLength: Toast.LENGTH_SHORT,
//                           //         gravity: ToastGravity.CENTER,
//                           //         backgroundColor: Colors.black.withOpacity(0.7),
//                           //         textColor: Colors.white,
//                           //         fontSize: 14.0);
//                           //   },
//                           //   value: ctrl.selectedLanguage,
//                           // ),
                          

// // Replace GetBuilder<LanguageController> with Obx:
// _tile(
//   icon: Icons.language_outlined,
//   label: 'language'.tr,
//   iconBg: const Color(0xFFE3F2FD),
//   iconColor: const Color(0xFF1E88E5),
//   onTap: () {},
//   trailing: Obx(() {
//     final lang = Get.find<LanguageController>();
//     return DropdownButtonHideUnderline(
//       child: DropdownButton<String>(
//         value: lang.isUrdu.value ? 'ur_PK' : 'en_US',
//         isDense: true,
//         icon: const Icon(Icons.keyboard_arrow_down),
//         items: const [
//           DropdownMenuItem(value: 'en_US', child: Text('English')),
//           DropdownMenuItem(value: 'ur_PK', child: Text('اردو')),
//         ],
//         onChanged: (value) {
//           if (value == 'ur_PK') {
//             lang.setUrdu();
//           } else {
//             lang.setEnglish();
//           }
//         },
//       ),
//     );
//   }),

// ),
//                         ]),
//                         const SizedBox(height: 20),
                    
//                         // ── SUPPORT ──
//                         // _sectionTitle('Support'),
//                         // const SizedBox(height: 12),
//                         // _menuCard([
//                         //   _tile(
//                         //     icon: Icons.help_outline_rounded,
//                         //     label: 'Help & Support',
//                         //     iconBg: const Color(0xFFE8F5E9),
//                         //     iconColor: const Color(0xFF4CAF50),
//                         //     onTap: () {},
//                         //   ),
//                         //   _tile(
//                         //     icon: Icons.privacy_tip_outlined,
//                         //     label: 'Privacy Policy',
//                         //     iconBg: const Color(0xFFF3E5F5),
//                         //     iconColor: const Color(0xFF9C27B0),
//                         //     onTap: () {},
//                         //   ),
//                         //   _tile(
//                         //     icon: Icons.star_outline_rounded,
//                         //     label: 'Rate Our App',
//                         //     iconBg: const Color(0xFFFFF9C4),
//                         //     iconColor: const Color(0xFFF9A825),
//                         //     onTap: () {},
//                         //   ),
//                         // ]),
//                         const SizedBox(height: 24),
                    
//                         // ── LOGOUT ──
//                         _logoutButton(ctrl),
//                         const SizedBox(height: 12),
                        
                       
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ── HEADER ────────────────────────────────────────────
//   Widget _buildHeader(ProfileController ctrl) {
//     return Container(
//       width: double.infinity,
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.only(
//           bottomLeft:  Radius.circular(32),
//           bottomRight: Radius.circular(32),
//         ),
//       ),
//       padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
//       child: Column(
//         children: [
//           // Avatar
//           Container(
//             width: 88,
//             height: 88,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.white, width: 3),
//               color: Colors.white.withOpacity(0.2),
//             ),
//             child: ClipOval(
//   child: ctrl.avatarUrl.isNotEmpty
//       ? (() {
//           try {
//             final bytes = base64Decode(ctrl.avatarUrl);
//             return Image.memory(bytes, fit: BoxFit.cover,
//                 errorBuilder: (_, __, ___) => _avatarFallback(ctrl.name));
//           } catch (_) {
//             return Image.network(ctrl.avatarUrl, fit: BoxFit.cover,
//                 errorBuilder: (_, __, ___) => _avatarFallback(ctrl.name));
//           }
//         })()
//       : _avatarFallback(ctrl.name),
// ),
//           ),
//           const SizedBox(height: 12),
//           Text(
//             ctrl.name.isNotEmpty ? ctrl.name : '—',
//             style: const TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.w800,
//               color: Colors.white,
//             ),
//           ),
//           const SizedBox(height: 4),
//           if (ctrl.email.isNotEmpty)
//             Text(
//               ctrl.email,
//               style: TextStyle(
//                   fontSize: 13, color: Colors.white.withOpacity(0.8)),
//             ),
//           if (ctrl.phone.isNotEmpty) ...[
//             const SizedBox(height: 2),
//             Text(
//               ctrl.phone,
//               style: TextStyle(
//                   fontSize: 12, color: Colors.white.withOpacity(0.7)),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _avatarFallback(String name) {
//     return Container(
//       color: Colors.white.withOpacity(0.3),
//       child: Center(
//         child: Text(
//           name.isNotEmpty ? name[0].toUpperCase() : 'U',
//           style: const TextStyle(
//             fontSize: 34,
//             fontWeight: FontWeight.w800,
//             color: Colors.white,
//           ),
//         ),
//       ),
//     );
//   }

//   // ── SECTION TITLE ─────────────────────────────────────
//   Widget _sectionTitle(String title) => Text(
//         title,
//         style: const TextStyle(
//           fontSize: 15,
//           fontWeight: FontWeight.w800,
//           color: Color(0xFF1A1A2E),
//         ),
//       );

//   // ── MENU CARD ─────────────────────────────────────────
//   Widget _menuCard(List<_TileData> tiles) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         children: tiles.asMap().entries.map((e) {
//           final isLast = e.key == tiles.length - 1;
//           return Column(
//             children: [
//               _buildTile(e.value),
//               if (!isLast)
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                   child: Divider(height: 1, color: Colors.grey[100]),
//                 ),
//             ],
//           );
//         }).toList(),
//       ),
//     );
//   }

//   Widget _buildTile(_TileData t) {
//     return GestureDetector(
//       onTap: t.onTap,
//       child: Container(
//         color: Colors.transparent,
//         padding:
//             const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//         child: Row(
//           children: [
//             Container(
//               width: 38,
//               height: 38,
//               decoration: BoxDecoration(
//                 color: t.iconBg,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Icon(t.icon, color: t.iconColor, size: 18),
//             ),
//             const SizedBox(width: 14),
//             Expanded(
//               child: Text(
//                 t.label,
//                 style: const TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: Color(0xFF1A1A2E),
//                 ),
//               ),
//             ),
//             if (t.trailing != null) t.trailing!,
//             if (t.value != null)
//               Text(t.value!,
//                   style: TextStyle(
//                       fontSize: 13,
//                       color: Colors.grey[500],
//                       fontWeight: FontWeight.w500)),
//             if (t.trailing == null && t.value == null)
//               Icon(Icons.chevron_right_rounded,
//                   color: Colors.grey[400], size: 20),
//           ],
//         ),
//       ),
//     );
//   }

//   _TileData _tile({
//     required IconData icon,
//     required String label,
//     required Color iconBg,
//     required Color iconColor,
//     required VoidCallback onTap,
//     Widget? trailing,
//     String? value,
//   }) =>
//       _TileData(
//         icon: icon,
//         label: label,
//         iconBg: iconBg,
//         iconColor: iconColor,
//         onTap: onTap,
//         trailing: trailing,
//         value: value,
//       );

//   Widget _toggle(bool value, Function(bool) onChanged) =>
//       Transform.scale(
//         scale: 0.85,
//         child: Switch(
//           value: value,
//           onChanged: onChanged,
//           activeColor: const Color(0xFF4CAF50),
//           materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//         ),
//       );

//   // ── LOGOUT ────────────────────────────────────────────
//   Widget _logoutButton(ProfileController ctrl) {
//     return GestureDetector(
//       onTap: () => AppDialogs.showLogoutDialog(),
      
//       child: Container(
//         width: double.infinity,
//         height: 54,
//         decoration: BoxDecoration(
//           color: const Color(0xFFFFEBEE),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: const Color(0xFFFFCDD2)),
//         ),
//         child:  Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.logout_rounded,
//                 color: Color(0xFFE53935), size: 20),
//             SizedBox(width: 10),
//             Text(
//               'logout'.tr,
//               style: TextStyle(
//                 color: Color(0xFFE53935),
//                 fontSize: 15,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _TileData {
//   final IconData     icon;
//   final String       label;
//   final Color        iconBg;
//   final Color        iconColor;
//   final VoidCallback onTap;
//   final Widget?      trailing;
//   final String?      value;

//   const _TileData({
//     required this.icon,
//     required this.label,
//     required this.iconBg,
//     required this.iconColor,
//     required this.onTap,
//     this.trailing,
//     this.value,
//   });
// }




import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/controllers/theme_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/constants/app_dialogues.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver  {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;
  final languageController = Get.find<LanguageController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
      WidgetsBinding.instance.removeObserver(this);
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
void didChangeAppLifecycleState(
  AppLifecycleState state,
) {
  if (state == AppLifecycleState.resumed) {
    final controller =
        Get.find<ProfileController>();

    controller.refreshNotificationPermission();
  }
}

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
          'profile'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        centerTitle: true,
        actions: [
          GestureDetector(
            onTap: () {
              if (Get.find<GuestService>().isGuest) {
                AppDialogs.showLoginRequired(
                  action: 'edit your profile',
                );
                return;
              }
              Get.toNamed(AppRoutes.editProfile);
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: AppText(
                'edit'.tr,
                isCaption: true,
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: GetBuilder<ProfileController>(
          builder: (ctrl) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                _buildHeader(context, ctrl),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── ACCOUNT ──
                        _sectionTitle(context, 'account'.tr),
                        const SizedBox(height: 12),
                        _menuCard(context, [
                          _tile(
                            context,
                            icon: Icons.miscellaneous_services_outlined,
                            label: 'Everyday Services'.tr,
                            iconBg: const Color(0xFFE3F2FD),
                            iconColor: const Color(0xFF1E88E5),
                            onTap: () {
                              Fluttertoast.showToast(
                                  msg: 'coming_soon'.tr,
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.CENTER,
                                  backgroundColor: Theme.of(context).colorScheme.onSurface,
                                  textColor: theme.colorScheme.surface,
                                  fontSize: 14.0);
                            },
                          ),
                          _tile(
                            context,
                            icon: Icons.receipt_long_outlined,
                            label: 'order_history'.tr,
                            iconBg: const Color(0xFFF3E5F5),
                            iconColor: const Color(0xFF9C27B0),
                            onTap: () => Get.toNamed(AppRoutes.orders),
                          ),
                          _tile(
  context,
  icon: Icons.support_agent_outlined,
  label: 'contact_us'.tr,
  iconBg: const Color(0xFFE0F7FA),
  iconColor: const Color(0xFF00ACC1),
  onTap: () {
    if (Get.find<GuestService>().isGuest) {
      AppDialogs.showLoginRequired(action: 'contact us');
      return;
    }
    Get.toNamed(AppRoutes.contactUs);
  },
),
                        ]),
                        const SizedBox(height: 24),

                        // ── PREFERENCES ──
                        _sectionTitle(context, 'preferences'.tr),
                        const SizedBox(height: 12),
                        _menuCard(context, [
                          _tile(
                            context,
                            icon: Icons.notifications_outlined,
                            label: 'notifications'.tr,
                            iconBg: const Color(0xFFFFF3E0),
                            iconColor: const Color(0xFFFF9800),
                            onTap: () {},
                            trailing: _toggle(ctrl.notificationsEnabled,
                                ctrl.toggleNotifications),
                          ),
                        _tile(
  context,
  icon: Icons.brightness_6_outlined,
  label: 'Theme',
  iconBg: const Color(0xFFEEEEEE),
  iconColor: const Color(0xFF1A1A2E),
  onTap: () {
    _showThemeSelector(context);
  },
  trailing: const Icon(
    Icons.chevron_right,
  ),
),
                          _tile(
                            context,
                            icon: Icons.language_outlined,
                            label: 'language'.tr,
                            iconBg: const Color(0xFFE3F2FD),
                            iconColor: const Color(0xFF1E88E5),
                            onTap: () {},
                            trailing: Obx(() {
                              final lang = Get.find<LanguageController>();
                              return DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: lang.isUrdu.value ? 'ur_PK' : 'en_US',
                                  isDense: true,
                                  icon: const Icon(Icons.keyboard_arrow_down),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'en_US', child: Text('English')),
                                    DropdownMenuItem(
                                        value: 'ur_PK', child: Text('اردو')),
                                  ],
                                  onChanged: (value) {
                                    if (value == 'ur_PK') {
                                      lang.setUrdu();
                                    } else {
                                      lang.setEnglish();
                                    }
                                  },
                                ),
                              );
                            }),
                          ),
                        ]),
                        const SizedBox(height: 30),

                        // ── LOGOUT ──
                        _logoutButton(context, ctrl),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  

  // ── HEADER ────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, ProfileController ctrl) {
  final name    = ctrl.name.trim();
  final email   = ctrl.email.trim();
  final phone   = ctrl.phone.trim();
  final address = ctrl.address.trim();

  final hasEmail   = email.isNotEmpty;
  final hasPhone   = phone.isNotEmpty;
  final hasAddress = address.isNotEmpty;
  final hasInfo    = hasEmail || hasPhone || hasAddress;

  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [AppColors.primary, AppColors.success],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(32),
        bottomRight: Radius.circular(32),
      ),
    ),
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ── AVATAR ─────────────────────────────────────
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            color: Colors.white.withOpacity(0.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipOval(
            child: ctrl.avatarUrl.isNotEmpty
                ? (() {
                    try {
                      final bytes = base64Decode(ctrl.avatarUrl);
                      return Image.memory(
                        bytes,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _avatarFallback(ctrl.name),
                      );
                    } catch (_) {
                      return Image.network(
                        ctrl.avatarUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _avatarFallback(ctrl.name),
                      );
                    }
                  })()
                : _avatarFallback(ctrl.name),
          ),
        ),

        const SizedBox(height: 14),

        // ── NAME ──────────────────────────────────────
        AppText(
          name.isNotEmpty ? name : '—',
          isHeading: true,
          color: Colors.white,
        ),

        // ── INFO BLOCK ────────────────────────────────
        if (hasInfo) ...[
          const SizedBox(height: 16),
          ConstrainedBox(
            // SAME max width for every row → icons align vertically
            constraints: const BoxConstraints(maxWidth: 280),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasEmail)
                  _infoRow(
                    icon: Icons.mail_outline_rounded,
                    text: email,
                  ),

                if (hasEmail && hasPhone)
                  const SizedBox(height: 8),

                if (hasPhone)
                  _infoRow(
                    icon: Icons.phone_outlined,
                    text: phone,
                  ),

                if ((hasEmail || hasPhone) && hasAddress)
                  const SizedBox(height: 8),

                if (hasAddress)
                  _infoRow(
                    icon: Icons.location_on_rounded,
                    text: address,
                    maxLines: 3,
                  ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

// ── REUSABLE INFO ROW ────────────────────────────────
Widget _infoRow({
  required IconData icon,
  required String text,
  int maxLines = 1,
}) {
  return Row(
    crossAxisAlignment: maxLines > 1
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center,
    children: [
      // Fixed-width icon slot → perfect vertical alignment
      SizedBox(
        width: 22,
        child: Padding(
          padding: EdgeInsets.only(top: maxLines > 1 ? 2 : 0),
          child: Icon(
            icon,
            size: 16,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          text,
          textAlign: TextAlign.start,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,          // ← SAME for all rows
            fontWeight: FontWeight.w500,
            height: 1.35,
            letterSpacing: 0.1,
          ),
        ),
      ),
    ],
  );
}

  Widget _avatarFallback(String name) {
    return Container(
      color: Colors.white.withOpacity(0.3),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'U',
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // ── SECTION TITLE ─────────────────────────────────────
  Widget _sectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: AppText(
        title,
        isBody: true,
        fontWeight: FontWeight.w800,
        color: theme.colorScheme.onSurface,
      ),
    );
  }

  // ── MENU CARD ─────────────────────────────────────────
  Widget _menuCard(BuildContext context, List<_TileData> tiles) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: tiles.map((tile) => _buildTile(context, tile)).toList(),
      ),
    );
  }

  Widget _buildTile(BuildContext context, _TileData t) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: t.onTap,
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: t.iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(t.icon, color: t.iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: AppText(
                t.label,
                isBody: true,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            if (t.trailing != null) t.trailing!,
            if (t.value != null)
              AppText(
                t.value!,
                isCaption: true,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
            if (t.trailing == null && t.value == null)
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey[400],
                size: 22,
              ),
          ],
        ),
      ),
    );
  }

  _TileData _tile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color iconBg,
    required Color iconColor,
    required VoidCallback onTap,
    Widget? trailing,
    String? value,
  }) =>
      _TileData(
        icon: icon,
        label: label,
        iconBg: iconBg,
        iconColor: iconColor,
        onTap: onTap,
        trailing: trailing,
        value: value,
      );

  Widget _toggle(
  bool value,
  Future<void> Function(bool) onChanged,
) {
  return Transform.scale(
    scale: 0.85,
    child: Switch(
      value: value,
      onChanged: (newValue) {
        onChanged(newValue);
      },
      activeColor: AppColors.primary,
      materialTapTargetSize:
          MaterialTapTargetSize.shrinkWrap,
    ),
  );
}

  // ── LOGOUT ────────────────────────────────────────────
  Widget _logoutButton(BuildContext context, ProfileController ctrl) {
    return GestureDetector(
      onTap: () => AppDialogs.showLogoutDialog(),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.error.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.logout_rounded,
              color: AppColors.error,
              size: 22,
            ),
            const SizedBox(width: 12),
            AppText(
              'logout'.tr,
              isButton: true,
              color: AppColors.error,
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeSelector(BuildContext context) {
  final ThemeController themeController =
      Get.find<ThemeController>();

  Get.bottomSheet(
    SafeArea(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose Theme',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
      
              const SizedBox(height: 20),
      
              RadioListTile<AppThemeMode>(
                value: AppThemeMode.system,
                groupValue: themeController.themeMode.value,
                title: const Text('System default'),
                secondary: const Icon(
                  Icons.brightness_auto_outlined,
                ),
                onChanged: (value) {
                  if (value != null) {
                    themeController.setTheme(value);
                    Get.back();
                  }
                },
              ),
      
              RadioListTile<AppThemeMode>(
                value: AppThemeMode.light,
                groupValue: themeController.themeMode.value,
                title: const Text('Light'),
                secondary: const Icon(
                  Icons.light_mode_outlined,
                ),
                onChanged: (value) {
                  if (value != null) {
                    themeController.setTheme(value);
                    Get.back();
                  }
                },
              ),
      
              RadioListTile<AppThemeMode>(
                value: AppThemeMode.dark,
                groupValue: themeController.themeMode.value,
                title: const Text('Dark'),
                secondary: const Icon(
                  Icons.dark_mode_outlined,
                ),
                onChanged: (value) {
                  if (value != null) {
                    themeController.setTheme(value);
                    Get.back();
                  }
                },
              ),
      
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    ),
  );
}
}

class _TileData {
  final IconData icon;
  final String label;
  final Color iconBg;
  final Color iconColor;
  final VoidCallback onTap;
  final Widget? trailing;
  final String? value;

  const _TileData({
    required this.icon,
    required this.label,
    required this.iconBg,
    required this.iconColor,
    required this.onTap,
    this.trailing,
    this.value,
  });
}
