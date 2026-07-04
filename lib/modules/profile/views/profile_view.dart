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


















import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/app_dialogues.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        title: const Text(
          'My Profile',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1A1A2E),
          ),
        ),
        centerTitle: true,
        actions: [
          GestureDetector(
            onTap: () => {},
            // Get.toNamed(AppRoutes.editProfile),
            child: Container(
              margin: const EdgeInsets.all(8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: GestureDetector(
  onTap: () {
    if (Get.find<GuestService>().isGuest) {
      AppDialogs.showLoginRequired(
        action: 'edit your profile',
      );
      return;
    }

    Get.toNamed(AppRoutes.editProfile);
  },
  child: const Text(
    'Edit',
    style: TextStyle(
      color: Color(0xFF4CAF50),
      fontSize: 12,
      fontWeight: FontWeight.w700,
    ),
  ),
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
                _buildHeader(ctrl),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── ACCOUNT ──
                        _sectionTitle('Account'),
                        const SizedBox(height: 12),
                        _menuCard([
                          _tile(
                            icon: Icons.person_outline_rounded,
                            label: 'Personal Information',
                            iconBg: const Color(0xFFE3F2FD),
                            iconColor: const Color(0xFF1E88E5),
                            onTap: () => {
                              Fluttertoast.showToast(
                                  msg: 'Comming soon!',
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.CENTER,
                                  backgroundColor: Colors.black.withOpacity(0.7),
                                  textColor: Colors.white,
                                  fontSize: 14.0)
                            }
                            
                            // Get.toNamed(AppRoutes.editProfile),
                          ),
                          _tile(
                            icon: Icons.receipt_long_outlined,
                            label: 'Order History',
                            iconBg: const Color(0xFFF3E5F5),
                            iconColor: const Color(0xFF9C27B0),
                            onTap: () => Get.toNamed(AppRoutes.orders),
                          ),
                          _tile(
                            icon: Icons.location_on_outlined,
                            label: 'Saved Addresses',
                            iconBg: const Color(0xFFE8F5E9),
                            iconColor: const Color(0xFF4CAF50),
                            onTap: () {
                              Fluttertoast.showToast(
                                  msg: 'Comming soon!',
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.CENTER,
                                  backgroundColor: Colors.black.withOpacity(0.7),
                                  textColor: Colors.white,
                                  fontSize: 14.0);
                            },
                          ),
                        ]),
                        const SizedBox(height: 20),
                    
                        // ── PREFERENCES ──
                        _sectionTitle('Preferences'),
                        const SizedBox(height: 12),
                        _menuCard([
                          _tile(
                            icon: Icons.notifications_outlined,
                            label: 'Notifications',
                            iconBg: const Color(0xFFFFF3E0),
                            iconColor: const Color(0xFFFF9800),
                            onTap: () {},
                            trailing: _toggle(ctrl.notificationsEnabled,
                                ctrl.toggleNotifications),
                          ),
                          _tile(
                            icon: Icons.dark_mode_outlined,
                            label: 'Dark Mode',
                            iconBg: const Color(0xFFEEEEEE),
                            iconColor: const Color(0xFF1A1A2E),
                            onTap: () {},
                            trailing: _toggle(
                                ctrl.darkModeEnabled, ctrl.toggleDarkMode),
                          ),
                          _tile(
                            icon: Icons.language_outlined,
                            label: 'Language',
                            iconBg: const Color(0xFFE3F2FD),
                            iconColor: const Color(0xFF1E88E5),
                            onTap: () {
                              Fluttertoast.showToast(
                                  msg: 'Comming soon!',
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.CENTER,
                                  backgroundColor: Colors.black.withOpacity(0.7),
                                  textColor: Colors.white,
                                  fontSize: 14.0);
                            },
                            value: ctrl.selectedLanguage,
                          ),
                        ]),
                        const SizedBox(height: 20),
                    
                        // ── SUPPORT ──
                        // _sectionTitle('Support'),
                        // const SizedBox(height: 12),
                        // _menuCard([
                        //   _tile(
                        //     icon: Icons.help_outline_rounded,
                        //     label: 'Help & Support',
                        //     iconBg: const Color(0xFFE8F5E9),
                        //     iconColor: const Color(0xFF4CAF50),
                        //     onTap: () {},
                        //   ),
                        //   _tile(
                        //     icon: Icons.privacy_tip_outlined,
                        //     label: 'Privacy Policy',
                        //     iconBg: const Color(0xFFF3E5F5),
                        //     iconColor: const Color(0xFF9C27B0),
                        //     onTap: () {},
                        //   ),
                        //   _tile(
                        //     icon: Icons.star_outline_rounded,
                        //     label: 'Rate Our App',
                        //     iconBg: const Color(0xFFFFF9C4),
                        //     iconColor: const Color(0xFFF9A825),
                        //     onTap: () {},
                        //   ),
                        // ]),
                        const SizedBox(height: 24),
                    
                        // ── LOGOUT ──
                        _logoutButton(ctrl),
                        const SizedBox(height: 12),
                        
                       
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
  Widget _buildHeader(ProfileController ctrl) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft:  Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        children: [
          // Avatar
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              color: Colors.white.withOpacity(0.2),
            ),
            child: ClipOval(
  child: ctrl.avatarUrl.isNotEmpty
      ? (() {
          try {
            final bytes = base64Decode(ctrl.avatarUrl);
            return Image.memory(bytes, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _avatarFallback(ctrl.name));
          } catch (_) {
            return Image.network(ctrl.avatarUrl, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _avatarFallback(ctrl.name));
          }
        })()
      : _avatarFallback(ctrl.name),
),
          ),
          const SizedBox(height: 12),
          Text(
            ctrl.name.isNotEmpty ? ctrl.name : '—',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          if (ctrl.email.isNotEmpty)
            Text(
              ctrl.email,
              style: TextStyle(
                  fontSize: 13, color: Colors.white.withOpacity(0.8)),
            ),
          if (ctrl.phone.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              ctrl.phone,
              style: TextStyle(
                  fontSize: 12, color: Colors.white.withOpacity(0.7)),
            ),
          ],
        ],
      ),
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
  Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: Color(0xFF1A1A2E),
        ),
      );

  // ── MENU CARD ─────────────────────────────────────────
  Widget _menuCard(List<_TileData> tiles) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: tiles.asMap().entries.map((e) {
          final isLast = e.key == tiles.length - 1;
          return Column(
            children: [
              _buildTile(e.value),
              if (!isLast)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(height: 1, color: Colors.grey[100]),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTile(_TileData t) {
    return GestureDetector(
      onTap: t.onTap,
      child: Container(
        color: Colors.transparent,
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: t.iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(t.icon, color: t.iconColor, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                t.label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ),
            if (t.trailing != null) t.trailing!,
            if (t.value != null)
              Text(t.value!,
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w500)),
            if (t.trailing == null && t.value == null)
              Icon(Icons.chevron_right_rounded,
                  color: Colors.grey[400], size: 20),
          ],
        ),
      ),
    );
  }

  _TileData _tile({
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

  Widget _toggle(bool value, Function(bool) onChanged) =>
      Transform.scale(
        scale: 0.85,
        child: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFF4CAF50),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      );

  // ── LOGOUT ────────────────────────────────────────────
  Widget _logoutButton(ProfileController ctrl) {
    return GestureDetector(
      onTap: () => AppDialogs.showLogoutDialog(),
      
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFFCDD2)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded,
                color: Color(0xFFE53935), size: 20),
            SizedBox(width: 10),
            Text(
              'Log Out',
              style: TextStyle(
                color: Color(0xFFE53935),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TileData {
  final IconData     icon;
  final String       label;
  final Color        iconBg;
  final Color        iconColor;
  final VoidCallback onTap;
  final Widget?      trailing;
  final String?      value;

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

//   @override
//   void initState() {
//     super.initState();
//     _fadeCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 500));
//     _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
//     _fadeCtrl.forward();
//   }

//   @override
//   void dispose() {
//     _fadeCtrl.dispose();
//     super.dispose();
//   }

//   // Store controller once — never call Get.find inside builder callbacks
//   final ProfileController _ctrl = Get.find<ProfileController>();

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
//                     color: Colors.black.withOpacity(0.07),
//                     blurRadius: 8,
//                     offset: const Offset(0, 2)),
//               ],
//             ),
//             child: const Icon(Icons.arrow_back_ios_new_rounded,
//                 size: 16, color: Color(0xFF1A1A2E)),
//           ),
//         ),
//         title: const Text(
//           'My Profile',
//           style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.w800,
//               color: Color(0xFF1A1A2E)),
//         ),
//         centerTitle: true,
//         actions: [
//           GetBuilder<ProfileController>(
//             builder: (ctrl) => GestureDetector(
//               onTap: ctrl.isLoading ? null : () => _showEditSheet(ctrl),
//               child: Container(
//                 margin: const EdgeInsets.all(8),
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFE8F5E9),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: const Text(
//                   'Edit',
//                   style: TextStyle(
//                       color: Color(0xFF4CAF50),
//                       fontSize: 12,
//                       fontWeight: FontWeight.w700),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       // FIX: RefreshIndicator OUTSIDE GetBuilder.
//       // If inside, every update() recreated it → fired onRefresh → infinite loop.
//       body: RefreshIndicator(
//         color: const Color(0xFF4CAF50),
//         onRefresh: _ctrl.refresh,
//         child: GetBuilder<ProfileController>(
//           builder: (ctrl) {
//             if (ctrl.isLoading) {
//               return const CustomScrollView(
//                 slivers: [
//                   SliverFillRemaining(
//                     child: Center(
//                       child: CircularProgressIndicator(
//                           color: Color(0xFF4CAF50)),
//                     ),
//                   ),
//                 ],
//               );
//             }

//             return FadeTransition(
//               opacity: _fadeAnim,
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(
//                     parent: BouncingScrollPhysics()),
//                 child: Column(
//                   children: [
//                     _buildProfileHeader(ctrl),
//                     const SizedBox(height: 24),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 20),
//                       child: Column(
//                         children: [
//                           _buildOrderStats(ctrl),
//                           const SizedBox(height: 20),

//                           // ── Bio (if set) ──
//                           if (ctrl.bio.isNotEmpty) ...[
//                             _buildBioCard(ctrl),
//                             const SizedBox(height: 20),
//                           ],

//                           // ── Social Links (if any set) ──
//                           if (ctrl.instagramHandle.isNotEmpty ||
//                               ctrl.facebookHandle.isNotEmpty ||
//                               ctrl.twitterHandle.isNotEmpty) ...[
//                             _buildSocialCard(ctrl),
//                             const SizedBox(height: 20),
//                           ],

//                           _buildSectionTitle('Account'),
//                           const SizedBox(height: 12),
//                           _buildMenuCard([
//                             _MenuItem(
//                               icon: Icons.person_outline_rounded,
//                               label: 'Personal Information',
//                               iconBg: const Color(0xFFE3F2FD),
//                               iconColor: const Color(0xFF1E88E5),
//                               onTap: () => _showEditSheet(ctrl),
//                             ),
//                             _MenuItem(
//                               icon: Icons.location_on_outlined,
//                               label: 'My Addresses',
//                               iconBg: const Color(0xFFE8F5E9),
//                               iconColor: const Color(0xFF4CAF50),
//                               onTap: () => Get.toNamed('/addresses'),
//                             ),
//                             _MenuItem(
//                               icon: Icons.payment_outlined,
//                               label: 'Payment Methods',
//                               iconBg: const Color(0xFFFFF3E0),
//                               iconColor: const Color(0xFFFF9800),
//                               onTap: () => Get.toNamed('/payment-methods'),
//                             ),
//                           ]),
//                           const SizedBox(height: 20),

//                           _buildSectionTitle('Orders'),
//                           const SizedBox(height: 12),
//                           _buildMenuCard([
//                             _MenuItem(
//                               icon: Icons.receipt_long_outlined,
//                               label: 'Order History',
//                               iconBg: const Color(0xFFF3E5F5),
//                               iconColor: const Color(0xFF9C27B0),
//                               onTap: () => Get.toNamed('/order-history'),
//                             ),
//                             _MenuItem(
//                               icon: Icons.local_shipping_outlined,
//                               label: 'Track Order',
//                               iconBg: const Color(0xFFE8F5E9),
//                               iconColor: const Color(0xFF4CAF50),
//                               onTap: () => Get.toNamed('/track-order'),
//                             ),
//                             _MenuItem(
//                               icon: Icons.replay_outlined,
//                               label: 'Returns & Refunds',
//                               iconBg: const Color(0xFFFFEBEE),
//                               iconColor: const Color(0xFFE53935),
//                               onTap: () => Get.toNamed('/returns'),
//                             ),
//                           ]),
//                           const SizedBox(height: 20),

//                           _buildSectionTitle('Preferences'),
//                           const SizedBox(height: 12),
//                           _buildMenuCard([
//                             _MenuItem(
//                               icon: Icons.notifications_outlined,
//                               label: 'Notifications',
//                               iconBg: const Color(0xFFFFF3E0),
//                               iconColor: const Color(0xFFFF9800),
//                               onTap: () {},
//                               trailing: _buildToggle(
//                                   ctrl.notificationsEnabled,
//                                   ctrl.toggleNotifications),
//                             ),
//                             _MenuItem(
//                               icon: Icons.dark_mode_outlined,
//                               label: 'Dark Mode',
//                               iconBg:
//                                   const Color(0xFF1A1A2E).withOpacity(0.08),
//                               iconColor: const Color(0xFF1A1A2E),
//                               onTap: () {},
//                               trailing: _buildToggle(
//                                   ctrl.darkModeEnabled, ctrl.toggleDarkMode),
//                             ),
//                             _MenuItem(
//                               icon: Icons.language_outlined,
//                               label: 'Language',
//                               iconBg: const Color(0xFFE3F2FD),
//                               iconColor: const Color(0xFF1E88E5),
//                               onTap: () {},
//                               value: ctrl.selectedLanguage,
//                             ),
//                           ]),
//                           const SizedBox(height: 20),

//                           _buildSectionTitle('Support'),
//                           const SizedBox(height: 12),
//                           _buildMenuCard([
//                             _MenuItem(
//                               icon: Icons.help_outline_rounded,
//                               label: 'Help & Support',
//                               iconBg: const Color(0xFFE8F5E9),
//                               iconColor: const Color(0xFF4CAF50),
//                               onTap: () => Get.toNamed('/support'),
//                             ),
//                             _MenuItem(
//                               icon: Icons.privacy_tip_outlined,
//                               label: 'Privacy Policy',
//                               iconBg: const Color(0xFFF3E5F5),
//                               iconColor: const Color(0xFF9C27B0),
//                               onTap: () => Get.toNamed('/privacy'),
//                             ),
//                             _MenuItem(
//                               icon: Icons.star_outline_rounded,
//                               label: 'Rate Our App',
//                               iconBg: const Color(0xFFFFF9C4),
//                               iconColor: const Color(0xFFF9A825),
//                               onTap: () {},
//                             ),
//                           ]),
//                           const SizedBox(height: 20),

//                           _buildLogoutButton(ctrl),
//                           const SizedBox(height: 12),
//                           Text('Version 1.0.0',
//                               style: TextStyle(
//                                   fontSize: 12, color: Colors.grey[400])),
//                           const SizedBox(height: 40),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//             ),
//           );
//         },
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
//                       ? Image.network(ctrl.avatarUrl,
//                           fit: BoxFit.cover,
//                           errorBuilder: (_, __, ___) =>
//                               _buildAvatarFallback(ctrl.name))
//                       : _buildAvatarFallback(ctrl.name),
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => _showEditSheet(ctrl),
//                 child: Container(
//                   width: 26,
//                   height: 26,
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     shape: BoxShape.circle,
//                     boxShadow: [
//                       BoxShadow(
//                           color: Colors.black.withOpacity(0.15),
//                           blurRadius: 6)
//                     ],
//                   ),
//                   child: const Icon(Icons.camera_alt_rounded,
//                       size: 14, color: Color(0xFF4CAF50)),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 14),
//           // ✅ Real name from Firestore
//           Text(
//             ctrl.name.isNotEmpty ? ctrl.name : 'User',
//             style: const TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w800,
//                 color: Colors.white),
//           ),
//           const SizedBox(height: 4),
//           // ✅ Real email from Firebase Auth
//           Text(
//             ctrl.email,
//             style: TextStyle(
//                 fontSize: 13, color: Colors.white.withOpacity(0.8)),
//           ),
//           const SizedBox(height: 4),
//           // ✅ Real phone from Firestore
//           if (ctrl.phone.isNotEmpty)
//             Text(ctrl.phone,
//                 style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.white.withOpacity(0.7))),
//           const SizedBox(height: 12),
//           // Membership badge (computed from totalSpent)
//           Container(
//             padding:
//                 const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
//                 Text(
//                   ctrl.membershipLevel,
//                   style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 12,
//                       fontWeight: FontWeight.w700),
//                 ),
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
//               fontSize: 36,
//               fontWeight: FontWeight.w800,
//               color: Colors.white),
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
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 10,
//               offset: const Offset(0, 4)),
//         ],
//       ),
//       child: Row(
//         children: [
//           _StatItem(value: '${ctrl.totalOrders}', label: 'Orders', icon: '📦'),
//           Container(height: 40, width: 1, color: Colors.grey[200]),
//           _StatItem(
//               value: '${ctrl.totalFavourites}', label: 'Saved', icon: '❤️'),
//           Container(height: 40, width: 1, color: Colors.grey[200]),
//           _StatItem(
//               value: 'Rs ${ctrl.totalSpent.toStringAsFixed(0)}',
//               label: 'Spent',
//               icon: '💰'),
//         ],
//       ),
//     );
//   }

//   // ── BIO CARD ────────────────────────────────────────────
//   Widget _buildBioCard(ProfileController ctrl) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 3)),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text('About Me',
//               style: TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w700,
//                   color: Color(0xFF4CAF50))),
//           const SizedBox(height: 6),
//           Text(ctrl.bio,
//               style: TextStyle(
//                   fontSize: 13,
//                   color: Colors.grey[700],
//                   height: 1.5)),
//         ],
//       ),
//     );
//   }

//   // ── SOCIAL LINKS CARD ───────────────────────────────────
//   Widget _buildSocialCard(ProfileController ctrl) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 3)),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text('Social Links',
//               style: TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w700,
//                   color: Color(0xFF4CAF50))),
//           const SizedBox(height: 12),
//           if (ctrl.instagramHandle.isNotEmpty)
//             _SocialRow(
//                 icon: '📸',
//                 platform: 'Instagram',
//                 handle: '@${ctrl.instagramHandle}',
//                 color: const Color(0xFFE1306C)),
//           if (ctrl.facebookHandle.isNotEmpty)
//             _SocialRow(
//                 icon: '👤',
//                 platform: 'Facebook',
//                 handle: ctrl.facebookHandle,
//                 color: const Color(0xFF1877F2)),
//           if (ctrl.twitterHandle.isNotEmpty)
//             _SocialRow(
//                 icon: '🐦',
//                 platform: 'X (Twitter)',
//                 handle: '@${ctrl.twitterHandle}',
//                 color: const Color(0xFF1DA1F2)),
//         ],
//       ),
//     );
//   }

//   // ── EDIT BOTTOM SHEET ───────────────────────────────────
//   void _showEditSheet(ProfileController ctrl) {
//     final avatarCtrl = TextEditingController(text: ctrl.avatarUrl);
//     final bioCtrl = TextEditingController(text: ctrl.bio);
//     final igCtrl = TextEditingController(text: ctrl.instagramHandle);
//     final fbCtrl = TextEditingController(text: ctrl.facebookHandle);
//     final twCtrl = TextEditingController(text: ctrl.twitterHandle);

//     Get.bottomSheet(
//       Container(
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
//         ),
//         padding: EdgeInsets.fromLTRB(
//             20, 16, 20, MediaQuery.of(Get.context!).viewInsets.bottom + 24),
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Handle
//               Center(
//                 child: Container(
//                   width: 40,
//                   height: 4,
//                   decoration: BoxDecoration(
//                       color: Colors.grey[300],
//                       borderRadius: BorderRadius.circular(10)),
//                 ),
//               ),
//               const SizedBox(height: 20),

//               const Text('Edit Profile',
//                   style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w800,
//                       color: Color(0xFF1A1A2E))),
//               const SizedBox(height: 4),

//               // ── READ-ONLY info notice ──
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFF3E5F5),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Row(
//                   children: [
//                     const Icon(Icons.lock_outline_rounded,
//                         color: Color(0xFF9C27B0), size: 16),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: RichText(
//                         text: TextSpan(
//                           style: const TextStyle(
//                               fontSize: 12, color: Color(0xFF6A1B9A)),
//                           children: [
//                             const TextSpan(
//                                 text: 'Name, email & phone ',
//                                 style: TextStyle(fontWeight: FontWeight.w700)),
//                             const TextSpan(
//                                 text:
//                                     'are set from your account and cannot be changed here.'),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // ── READ-ONLY DISPLAY ──
//               _ReadOnlyField(label: 'Name', value: ctrl.name, icon: Icons.person_outline_rounded),
//               const SizedBox(height: 10),
//               _ReadOnlyField(label: 'Email', value: ctrl.email, icon: Icons.email_outlined),
//               const SizedBox(height: 10),
//               _ReadOnlyField(label: 'Phone', value: ctrl.phone, icon: Icons.phone_outlined),
//               const SizedBox(height: 20),

//               const Text('Editable',
//                   style: TextStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFF4CAF50))),
//               const SizedBox(height: 12),

//               // Photo URL
//               _EditField(
//                 controller: avatarCtrl,
//                 label: 'Profile Photo URL',
//                 hint: 'https://...',
//                 icon: Icons.camera_alt_outlined,
//               ),
//               const SizedBox(height: 12),

//               // Bio
//               _EditField(
//                 controller: bioCtrl,
//                 label: 'Bio',
//                 hint: 'Tell something about yourself...',
//                 icon: Icons.info_outline_rounded,
//                 maxLines: 3,
//               ),
//               const SizedBox(height: 20),

//               const Text('Social Links',
//                   style: TextStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFF4CAF50))),
//               const SizedBox(height: 12),

//               _EditField(
//                 controller: igCtrl,
//                 label: 'Instagram Username',
//                 hint: 'your_handle (without @)',
//                 icon: Icons.camera_alt_outlined,
//               ),
//               const SizedBox(height: 12),
//               _EditField(
//                 controller: fbCtrl,
//                 label: 'Facebook Name / URL',
//                 hint: 'your.facebook',
//                 icon: Icons.facebook_outlined,
//               ),
//               const SizedBox(height: 12),
//               _EditField(
//                 controller: twCtrl,
//                 label: 'X (Twitter) Username',
//                 hint: 'your_handle (without @)',
//                 icon: Icons.alternate_email_rounded,
//               ),
//               const SizedBox(height: 24),

//               // Save button
//               GetBuilder<ProfileController>(
//                 builder: (c) => GestureDetector(
//                   onTap: c.isSaving
//                       ? null
//                       : () async {
//                           await c.updateEditableProfile(
//                             avatarUrl: avatarCtrl.text.trim(),
//                             bio: bioCtrl.text.trim(),
//                             instagramHandle: igCtrl.text.trim(),
//                             facebookHandle: fbCtrl.text.trim(),
//                             twitterHandle: twCtrl.text.trim(),
//                           );
//                           Get.back();
//                         },
//                   child: Container(
//                     height: 54,
//                     decoration: BoxDecoration(
//                       gradient: const LinearGradient(
//                         colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
//                         begin: Alignment.centerLeft,
//                         end: Alignment.centerRight,
//                       ),
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: Center(
//                       child: c.isSaving
//                           ? const SizedBox(
//                               width: 22,
//                               height: 22,
//                               child: CircularProgressIndicator(
//                                   color: Colors.white, strokeWidth: 2.5))
//                           : const Text(
//                               'Save Changes',
//                               style: TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 15,
//                                   fontWeight: FontWeight.w700),
//                             ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       isScrollControlled: true,
//     );
//   }

//   Widget _buildSectionTitle(String title) {
//     return Align(
//       alignment: Alignment.centerLeft,
//       child: Text(title,
//           style: const TextStyle(
//               fontSize: 15,
//               fontWeight: FontWeight.w800,
//               color: Color(0xFF1A1A2E))),
//     );
//   }

//   Widget _buildMenuCard(List<_MenuItem> items) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 10,
//               offset: const Offset(0, 4)),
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
//                     padding: const EdgeInsets.symmetric(horizontal: 16),
//                     child: Divider(height: 1, color: Colors.grey[100])),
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
//                   color: item.iconBg,
//                   borderRadius: BorderRadius.circular(10)),
//               child: Icon(item.icon, color: item.iconColor, size: 18),
//             ),
//             const SizedBox(width: 14),
//             Expanded(
//               child: Text(item.label,
//                   style: const TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                       color: Color(0xFF1A1A2E))),
//             ),
//             if (item.trailing != null) item.trailing!,
//             if (item.value != null)
//               Text(item.value!,
//                   style: TextStyle(
//                       fontSize: 13,
//                       color: Colors.grey[500],
//                       fontWeight: FontWeight.w500)),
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

//   Widget _buildLogoutButton(ProfileController ctrl) {
//     return GestureDetector(
//       onTap: () => Get.dialog(AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Text('Log Out?',
//             style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
//         content: const Text(
//             'Are you sure you want to log out of your account?',
//             style: TextStyle(color: Colors.grey, fontSize: 13)),
//         actions: [
//           TextButton(
//               onPressed: () => Get.back(),
//               child: const Text('Cancel',
//                   style: TextStyle(
//                       color: Colors.grey, fontWeight: FontWeight.w600))),
//           TextButton(
//               onPressed: () {
//                 Get.back();
//                 ctrl.logout();
//               },
//               child: const Text('Log Out',
//                   style: TextStyle(
//                       color: Color(0xFFE53935),
//                       fontWeight: FontWeight.w700))),
//         ],
//       )),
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
//             Text('Log Out',
//                 style: TextStyle(
//                     color: Color(0xFFE53935),
//                     fontSize: 15,
//                     fontWeight: FontWeight.w700)),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ── SOCIAL ROW ───────────────────────────────────────────────
// class _SocialRow extends StatelessWidget {
//   final String icon;
//   final String platform;
//   final String handle;
//   final Color color;

//   const _SocialRow(
//       {required this.icon,
//       required this.platform,
//       required this.handle,
//       required this.color});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 10),
//       child: Row(
//         children: [
//           Text(icon, style: const TextStyle(fontSize: 18)),
//           const SizedBox(width: 10),
//           Text(platform,
//               style: TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.grey[600])),
//           const Spacer(),
//           Text(handle,
//               style: TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w700,
//                   color: color)),
//         ],
//       ),
//     );
//   }
// }

// // ── READ-ONLY FIELD ─────────────────────────────────────────
// class _ReadOnlyField extends StatelessWidget {
//   final String label;
//   final String value;
//   final IconData icon;

//   const _ReadOnlyField(
//       {required this.label, required this.value, required this.icon});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF5F5F5),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey[200]!),
//       ),
//       child: Row(
//         children: [
//           Icon(icon, size: 18, color: Colors.grey[400]),
//           const SizedBox(width: 10),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(label,
//                   style: TextStyle(
//                       fontSize: 10,
//                       color: Colors.grey[500],
//                       fontWeight: FontWeight.w600)),
//               const SizedBox(height: 2),
//               Text(
//                 value.isNotEmpty ? value : '—',
//                 style: const TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: Color(0xFF1A1A2E)),
//               ),
//             ],
//           ),
//           const Spacer(),
//           const Icon(Icons.lock_outline_rounded,
//               size: 14, color: Colors.grey),
//         ],
//       ),
//     );
//   }
// }

// // ── EDITABLE FIELD ───────────────────────────────────────────
// class _EditField extends StatelessWidget {
//   final TextEditingController controller;
//   final String label;
//   final String hint;
//   final IconData icon;
//   final int maxLines;

//   const _EditField({
//     required this.controller,
//     required this.label,
//     required this.hint,
//     required this.icon,
//     this.maxLines = 1,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return TextField(
//       controller: controller,
//       maxLines: maxLines,
//       style: const TextStyle(
//           fontSize: 14,
//           fontWeight: FontWeight.w600,
//           color: Color(0xFF1A1A2E)),
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hint,
//         prefixIcon: Icon(icon, size: 18, color: const Color(0xFF4CAF50)),
//         labelStyle:
//             const TextStyle(fontSize: 12, color: Color(0xFF4CAF50)),
//         filled: true,
//         fillColor: const Color(0xFFF9FFF9),
//         contentPadding:
//             const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//         border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
//         enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
//         focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide:
//                 const BorderSide(color: Color(0xFF4CAF50), width: 1.5)),
//       ),
//     );
//   }
// }

// // ── STAT ITEM ────────────────────────────────────────────────
// class _StatItem extends StatelessWidget {
//   final String value;
//   final String label;
//   final String icon;

//   const _StatItem(
//       {required this.value, required this.label, required this.icon});

//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: Column(
//         children: [
//           Text(icon, style: const TextStyle(fontSize: 22)),
//           const SizedBox(height: 6),
//           Text(value,
//               style: const TextStyle(
//                   fontSize: 15,
//                   fontWeight: FontWeight.w800,
//                   color: Color(0xFF1A1A2E))),
//           const SizedBox(height: 2),
//           Text(label,
//               style: TextStyle(
//                   fontSize: 11,
//                   color: Colors.grey[500],
//                   fontWeight: FontWeight.w500)),
//         ],
//       ),
//     );
//   }
// }

// // ── MENU ITEM MODEL ──────────────────────────────────────────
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