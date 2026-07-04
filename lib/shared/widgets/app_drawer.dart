
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/auth_controllers.dart';
// import 'package:grocery_app/controllers/profile_controllers.dart';
// import 'package:grocery_app/core/routes/app_routes.dart';

// class AppDrawer extends StatelessWidget {
//   const AppDrawer({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       backgroundColor: const Color(0xFFF8F8F8),
//       child: Column(
//         children: [
//           // ── HEADER ──
//           GetBuilder<ProfileController>(
//             builder: (ctrl) => _buildHeader(ctrl),
//           ),

//           // ── MENU ──
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.symmetric(vertical: 8),
//               children: [
//                 _tile(
//   icon: Icons.info_outline,
//   title: 'About Us',
//   onTap: () { Get.back(); Get.toNamed(AppRoutes.about); },
// ),
// _tile(
//   icon: Icons.description_outlined,
//   title: 'Terms & Conditions',
//   onTap: () { Get.back(); Get.toNamed(AppRoutes.terms); },
// ),
// _tile(
//   icon: Icons.privacy_tip_outlined,
//   title: 'Privacy Policy',
//   onTap: () { Get.back(); Get.toNamed(AppRoutes.privacy); },
// ),
// _tile(
//   icon: Icons.help_outline,
//   title: 'FAQs',
//   onTap: () { Get.back(); Get.toNamed(AppRoutes.faqs); },
// ),
// _tile(
//   icon: Icons.star_outline_rounded,
//   title: 'Rate Our App',
//   onTap: () { Get.back();  },
// ),

// // Add this inside the ListView, after the Divider before Logout:
// _tile(
//   icon: Icons.delete_forever_outlined,
//   title: 'Delete Account',
//   iconColor: Colors.red,
//   textColor: Colors.red,
//   onTap: () {
//     Get.back();
//     _showDeleteAccountDialog();
//   },
// ),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(
//                       horizontal: 20, vertical: 8),
//                   child: Divider(color: Colors.grey[300]),
//                 ),
//                 _tile(
//                   icon: Icons.logout,
//                   title: 'Logout',
//                   iconColor: Colors.red,
//                   textColor: Colors.red,
//                   onTap: () async {
//                     Get.back();
//                     await Get.find<AuthController>().logout();
//                     Get.offAllNamed(AppRoutes.login);
//                   },
//                 ),
//               ],
//             ),
//           ),

//           // ── VERSION ──
//           Padding(
//             padding: const EdgeInsets.only(bottom: 20),
//             child: Text(
//               'Version 1.0.0',
//               style: TextStyle(
//                   fontSize: 12, color: Colors.grey[500]),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeader(ProfileController ctrl) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
//         ),
//       ),
//       child: Row(
//         children: [
//           // Avatar
//           CircleAvatar(
//             radius: 36,
//             backgroundColor: Colors.white.withOpacity(0.3),
//             child: ctrl.avatarUrl.isNotEmpty
//                 ? ClipOval(
//                     child: Image.network(ctrl.avatarUrl,
//                         fit: BoxFit.cover,
//                         width: 72,
//                         height: 72,
//                         errorBuilder: (_, __, ___) =>
//                             _avatarFallback(ctrl.name)),
//                   )
//                 : _avatarFallback(ctrl.name),
//           ),
//           const SizedBox(width: 14),

//           // Name + email
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   ctrl.name.isNotEmpty ? ctrl.name : 'Welcome!',
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 18,
//                     fontWeight: FontWeight.w700,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 if (ctrl.email.isNotEmpty) ...[
//                   const SizedBox(height: 4),
//                   Text(
//                     ctrl.email,
//                     style: TextStyle(
//                       color: Colors.white.withOpacity(0.85),
//                       fontSize: 12,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _avatarFallback(String name) => Text(
//         name.isNotEmpty ? name[0].toUpperCase() : 'U',
//         style: const TextStyle(
//           fontSize: 28,
//           fontWeight: FontWeight.w800,
//           color: Colors.white,
//         ),
//       );

//   Widget _tile({
//     required IconData icon,
//     required String title,
//     required VoidCallback onTap,
//     Color iconColor = Colors.black87,
//     Color textColor = Colors.black87,
//   }) {
//     return ListTile(
//       leading: Icon(icon, color: iconColor, size: 22),
//       title: Text(
//         title,
//         style: TextStyle(
//           color: textColor,
//           fontSize: 15,
//           fontWeight: FontWeight.w500,
//         ),
//       ),
//       trailing: Icon(Icons.chevron_right_rounded,
//           color: Colors.grey[400], size: 18),
//       onTap: onTap,
//       contentPadding:
//           const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
//     );
//   }




//   void _showDeleteAccountDialog() {
//   Get.dialog(
//     AlertDialog(
//       shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20)),
//       title: const Text(
//         '⚠️ Delete Account',
//         style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
//       ),
//       content: const Text(
//         'This will permanently delete your account, all your orders, and personal data. '
//         'This action cannot be undone.',
//         style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Get.back(),
//           child: const Text('Cancel',
//               style: TextStyle(
//                   color: Colors.grey, fontWeight: FontWeight.w600)),
//         ),
//         TextButton(
//           onPressed: () {
//             Get.back();
//             Get.find<AuthController>().deleteAccount();
//           },
//           child: const Text(
//             'Delete',
//             style: TextStyle(
//                 color: Color(0xFFE53935),
//                 fontWeight: FontWeight.w700),
//           ),
//         ),
//       ],
//     ),
//     barrierDismissible: false,
//   );
// }
// }



// lib/shared/widgets/app_drawer.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/app_dialogues.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFFF8F8F8),
      child: Column(
        children: [
          // ── HEADER ────────────────────────────────────
          // GetBuilder<ProfileController>(
          //   builder: (ctrl) => _buildHeader(ctrl),
          // ),
          _buildHeader(context),

          // ── MENU ──────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _tile(
                  icon:  Icons.info_outline,
                  title: 'About Us',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.about);
                  },
                ),
                _tile(
                  icon:  Icons.description_outlined,
                  title: 'Terms & Conditions',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.terms);
                  },
                ),
                _tile(
                  icon:  Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.privacy);
                  },
                ),
                _tile(
                  icon:  Icons.help_outline_rounded,
                title: 'Help & Support',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.helpSupport);
                  },
                ),
                _tile(
                  icon:  Icons.help_outline,
                  title: 'FAQs',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.faqs);
                  },
                ),
                _tile(
  icon:  Icons.star_outline_rounded,
  title: 'Rate Our App',
  onTap: () {
    Get.back();
    Get.toNamed('/rate-us');
  },
),

                // ── Hidden for guests ──────────────────
                Obx(() {
                  final isGuest =
                      Get.find<GuestService>().isGuest;
                  if (isGuest) return const SizedBox.shrink();
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        child: Divider(color: Colors.grey[300]),
                      ),
                      _tile(
                        icon:      Icons.delete_forever_outlined,
                        title:     'Delete Account',
                        iconColor: Colors.red,
                        textColor: Colors.red,
                        onTap: () {
                          Get.back();
                          AppDialogs.showDeleteAccountDialog();
                        },
                      ),
                      _tile(
                        icon:      Icons.logout,
                        title:     'Logout',
                        iconColor: Colors.red,
                        textColor: Colors.red,
                        onTap: () async {
                          Get.back();
                          await Get.find<AuthController>()
                              .logout();
                        },
                      ),
                    ],
                  );
                }),

                // ── Guest: show login prompt instead ───
                Obx(() {
                  final isGuest =
                      Get.find<GuestService>().isGuest;
                  if (!isGuest) return const SizedBox.shrink();
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        child: Divider(color: Colors.grey[300]),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        child: SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Get.back();
                              Get.find<GuestService>()
                                  .exitGuestMode();
                              Get.offAllNamed(AppRoutes.login);
                            },
                            icon: const Icon(
                                Icons.login_rounded,
                                size: 18),
                            label: const Text('Login / Sign Up',
                                style: TextStyle(
                                    fontWeight:
                                        FontWeight.w700)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFF4CAF50),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(
                                          14)),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),

          // ── VERSION ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Text(
              'Version 1.0.0',
              style: TextStyle(
                  fontSize: 12, color: Colors.grey[500]),
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildHeader(ProfileController ctrl) {
  //   final isGuest =
  //       Get.find<GuestService>().isGuest;

  //   return Container(
  //     width: double.infinity,
  //     padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
  //     decoration: const BoxDecoration(
  //       gradient: LinearGradient(
  //         colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
  //       ),
  //     ),
  //     child: Row(
  //       children: [
  //         // Avatar
  //         CircleAvatar(
  //           radius: 36,
  //           backgroundColor: Colors.white.withOpacity(0.3),
  //           child: isGuest
  //               ? const Icon(Icons.person_rounded,
  //                   color: Colors.white, size: 36)
  //               : ctrl.avatarUrl.isNotEmpty
  //                   ? ClipOval(
  //                       child: Image.network(
  //                         ctrl.avatarUrl,
  //                         fit: BoxFit.cover,
  //                         width: 72, height: 72,
  //                         errorBuilder: (_, __, ___) =>
  //                             _avatarFallback(ctrl.name),
  //                       ),
  //                     )
  //                   : _avatarFallback(ctrl.name),
  //         ),
  //         const SizedBox(width: 14),

  //         // Name + email
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 isGuest
  //                     ? 'Guest User'
  //                     : (ctrl.name.isNotEmpty
  //                         ? ctrl.name
  //                         : 'Welcome!'),
  //                 style: const TextStyle(
  //                   color: Colors.white,
  //                   fontSize: 18,
  //                   fontWeight: FontWeight.w700,
  //                 ),
  //                 maxLines: 1,
  //                 overflow: TextOverflow.ellipsis,
  //               ),
  //               const SizedBox(height: 4),
  //               Text(
  //                 isGuest
  //                     ? 'Browsing as guest'
  //                     : ctrl.email,
  //                 style: TextStyle(
  //                   color: Colors.white.withOpacity(0.85),
  //                   fontSize: 12,
  //                 ),
  //                 maxLines: 1,
  //                 overflow: TextOverflow.ellipsis,
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // app_drawer.dart — replace _buildHeader method:
Widget _buildHeader(BuildContext context) {
  final isGuest = Get.find<GuestService>().isGuest;

  // ── Safe profile access — may not exist in guest mode ──
  String name      = '';
  String email     = '';
  String avatarUrl = '';

  if (!isGuest && Get.isRegistered<ProfileController>()) {
    final profile = Get.find<ProfileController>();
    name      = profile.name;
    email     = profile.email;
    avatarUrl = profile.avatarUrl;
  }

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
      ),
    ),
    child: Row(
      children: [
        // Avatar
        CircleAvatar(
          radius: 36,
          backgroundColor: Colors.white.withOpacity(0.3),
          child: isGuest || avatarUrl.isEmpty
              ? (isGuest
                  ? const Icon(Icons.person_rounded,
                      color: Colors.white, size: 36)
                  : Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white),
                    ))
              : ClipOval(
                  child: Image.network(
                    avatarUrl,
                    fit: BoxFit.cover,
                    width: 72, height: 72,
                    errorBuilder: (_, __, ___) => Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white),
                    ),
                  ),
                ),
        ),
        const SizedBox(width: 14),

        // Name + email
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isGuest
                    ? 'Guest User'
                    : (name.isNotEmpty ? name : 'Welcome!'),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                isGuest
                    ? 'Browsing as guest'
                    : (email.isNotEmpty ? email : ''),
                style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

  Widget _avatarFallback(String name) => Text(
        name.isNotEmpty ? name[0].toUpperCase() : 'U',
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      );

  Widget _tile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = Colors.black87,
    Color textColor = Colors.black87,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor, size: 22),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(Icons.chevron_right_rounded,
          color: Colors.grey[400], size: 18),
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
    );
  }

  // void _showDeleteAccountDialog() {
  //   Get.dialog(
  //     AlertDialog(
  //       shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(20)),
  //       title: const Text(
  //         '⚠️ Delete Account',
  //         style: TextStyle(
  //             fontWeight: FontWeight.w800, fontSize: 16),
  //       ),
  //       content: const Text(
  //         'This will permanently delete your account, all your orders, '
  //         'and personal data. This action cannot be undone.',
  //         style: TextStyle(
  //             color: Colors.grey, fontSize: 13, height: 1.5),
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Get.back(),
  //           child: const Text('Cancel',
  //               style: TextStyle(
  //                   color: Colors.grey,
  //                   fontWeight: FontWeight.w600)),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             Get.back();
  //             Get.find<AuthController>().deleteAccount();
  //           },
  //           child: const Text('Delete',
  //               style: TextStyle(
  //                   color: Color(0xFFE53935),
  //                   fontWeight: FontWeight.w700)),
  //         ),
  //       ],
  //     ),
  //     barrierDismissible: false,
  //   );
  // }-
}