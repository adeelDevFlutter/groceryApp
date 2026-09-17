



// // lib/shared/widgets/app_drawer.dart
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/auth_controllers.dart';
// import 'package:grocery_app/controllers/profile_controllers.dart';
// import 'package:grocery_app/core/constants/app_dialogues.dart';
// import 'package:grocery_app/core/routes/app_routes.dart';
// import 'package:grocery_app/core/services/guest_mode_service.dart';

// class AppDrawer extends StatelessWidget {
//   const AppDrawer({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       backgroundColor: const Color(0xFFF8F8F8),
//       child: Column(
//         children: [
//           // ── HEADER ────────────────────────────────────
//           // GetBuilder<ProfileController>(
//           //   builder: (ctrl) => _buildHeader(ctrl),
//           // ),
//           _buildHeader(context),

//           // ── MENU ──────────────────────────────────────
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.symmetric(vertical: 8),
//               children: [
//                 _tile(
//                   icon:  Icons.info_outline,
//                   title: 'about_us'.tr,
//                   onTap: () {
//                     Get.back();
//                     Get.toNamed(AppRoutes.about);
//                   },
//                 ),
//                 _tile(
//                   icon:  Icons.description_outlined,
//                   title: 'terms'.tr,
//                   onTap: () {
//                     Get.back();
//                     Get.toNamed(AppRoutes.terms);
//                   },
//                 ),
//                 _tile(
//                   icon:  Icons.privacy_tip_outlined,
//                   title: 'privacy'.tr,
//                   onTap: () {
//                     Get.back();
//                     Get.toNamed(AppRoutes.privacy);
//                   },
//                 ),
//                 _tile(
//                   icon:  Icons.help_outline_rounded,
//                   title: 'help_support'.tr,
//                   onTap: () {
//                     Get.back();
//                     Get.toNamed(AppRoutes.helpSupport);
//                   },
//                 ),
//                 _tile(
//                   icon:  Icons.help_outline,
//                   title: 'faqs'.tr,
//                   onTap: () {
//                     Get.back();
//                     Get.toNamed(AppRoutes.faqs);
//                   },
//                 ),
//                 _tile(
//   icon:  Icons.star_outline_rounded,
//   title: 'rate_app'.tr,
//   onTap: () {
//     Get.back();
//     Get.toNamed('/rate-us');
//   },
// ),

//                 // ── Hidden for guests ──────────────────
//                 Obx(() {
//                   final isGuest =
//                       Get.find<GuestService>().isGuest;
//                   if (isGuest) return const SizedBox.shrink();
//                   return Column(
//                     children: [
//                       Padding(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 20, vertical: 8),
//                         child: Divider(color: Colors.grey[300]),
//                       ),
//                       _tile(
//                         icon:      Icons.delete_forever_outlined,
//                         title:     'delete_account'.tr,
//                         iconColor: Colors.red,
//                         textColor: Colors.red,
//                         onTap: () {
//                           Get.back();
//                           AppDialogs.showDeleteAccountDialog();
//                         },
//                       ),
//                       _tile(
//                         icon:      Icons.logout,
//                         title:     'logout'.tr,
//                         iconColor: Colors.red,
//                         textColor: Colors.red,
//                         onTap: ()  {
//                           Get.back();
//                          AppDialogs.showLogoutDialog ();
                         
//                         },
//                       ),
//                     ],
//                   );
//                 }),

//                 // ── Guest: show login prompt instead ───
//                 Obx(() {
//                   final isGuest =
//                       Get.find<GuestService>().isGuest;
//                   if (!isGuest) return const SizedBox.shrink();
//                   return Column(
//                     children: [
//                       Padding(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 20, vertical: 8),
//                         child: Divider(color: Colors.grey[300]),
//                       ),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 20, vertical: 8),
//                         child: SizedBox(
//                           width: double.infinity,
//                           height: 48,
//                           child: ElevatedButton.icon(
//                             onPressed: () {
//                               Get.back();
//                               Get.find<GuestService>()
//                                   .exitGuestMode();
//                               Get.offAllNamed(AppRoutes.login);
//                             },
//                             icon: const Icon(
//                                 Icons.login_rounded,
//                                 size: 18),
//                             label:  Text('login_signup'.tr,
//                                 style: TextStyle(
//                                     fontWeight:
//                                         FontWeight.w700)),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor:
//                                   const Color(0xFF4CAF50),
//                               foregroundColor: Colors.white,
//                               shape: RoundedRectangleBorder(
//                                   borderRadius:
//                                       BorderRadius.circular(
//                                           14)),
//                               elevation: 0,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   );
//                 }),
//               ],
//             ),
//           ),

//           // ── VERSION ───────────────────────────────────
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

//   // Widget _buildHeader(ProfileController ctrl) {
//   //   final isGuest =
//   //       Get.find<GuestService>().isGuest;

//   //   return Container(
//   //     width: double.infinity,
//   //     padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
//   //     decoration: const BoxDecoration(
//   //       gradient: LinearGradient(
//   //         colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
//   //       ),
//   //     ),
//   //     child: Row(
//   //       children: [
//   //         // Avatar
//   //         CircleAvatar(
//   //           radius: 36,
//   //           backgroundColor: Colors.white.withOpacity(0.3),
//   //           child: isGuest
//   //               ? const Icon(Icons.person_rounded,
//   //                   color: Colors.white, size: 36)
//   //               : ctrl.avatarUrl.isNotEmpty
//   //                   ? ClipOval(
//   //                       child: Image.network(
//   //                         ctrl.avatarUrl,
//   //                         fit: BoxFit.cover,
//   //                         width: 72, height: 72,
//   //                         errorBuilder: (_, __, ___) =>
//   //                             _avatarFallback(ctrl.name),
//   //                       ),
//   //                     )
//   //                   : _avatarFallback(ctrl.name),
//   //         ),
//   //         const SizedBox(width: 14),

//   //         // Name + email
//   //         Expanded(
//   //           child: Column(
//   //             crossAxisAlignment: CrossAxisAlignment.start,
//   //             children: [
//   //               Text(
//   //                 isGuest
//   //                     ? 'Guest User'
//   //                     : (ctrl.name.isNotEmpty
//   //                         ? ctrl.name
//   //                         : 'Welcome!'),
//   //                 style: const TextStyle(
//   //                   color: Colors.white,
//   //                   fontSize: 18,
//   //                   fontWeight: FontWeight.w700,
//   //                 ),
//   //                 maxLines: 1,
//   //                 overflow: TextOverflow.ellipsis,
//   //               ),
//   //               const SizedBox(height: 4),
//   //               Text(
//   //                 isGuest
//   //                     ? 'Browsing as guest'
//   //                     : ctrl.email,
//   //                 style: TextStyle(
//   //                   color: Colors.white.withOpacity(0.85),
//   //                   fontSize: 12,
//   //                 ),
//   //                 maxLines: 1,
//   //                 overflow: TextOverflow.ellipsis,
//   //               ),
//   //             ],
//   //           ),
//   //         ),
//   //       ],
//   //     ),
//   //   );
//   // }

//   // app_drawer.dart — replace _buildHeader method:
// Widget _buildHeader(BuildContext context) {
//   final isGuest = Get.find<GuestService>().isGuest;

//   // ── Safe profile access — may not exist in guest mode ──
//   String name      = '';
//   String email     = '';
//   String avatarUrl = '';

//   if (!isGuest && Get.isRegistered<ProfileController>()) {
//     final profile = Get.find<ProfileController>();
//     name      = profile.name;
//     email     = profile.email;
//     avatarUrl = profile.avatarUrl;
//   }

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
//           child: isGuest || avatarUrl.isEmpty
//               ? (isGuest
//                   ? const Icon(Icons.person_rounded,
//                       color: Colors.white, size: 36)
//                   : Text(
//                       name.isNotEmpty ? name[0].toUpperCase() : 'U',
//                       style: const TextStyle(
//                           fontSize: 28,
//                           fontWeight: FontWeight.w800,
//                           color: Colors.white),
//                     ))
//               : ClipOval(
//                   child: Image.network(
//                     avatarUrl,
//                     fit: BoxFit.cover,
//                     width: 72, height: 72,
//                     errorBuilder: (_, __, ___) => Text(
//                       name.isNotEmpty ? name[0].toUpperCase() : 'U',
//                       style: const TextStyle(
//                           fontSize: 28,
//                           fontWeight: FontWeight.w800,
//                           color: Colors.white),
//                     ),
//                   ),
//                 ),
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
//                     : (name.isNotEmpty ? name : 'Welcome!'),
//                 style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 18,
//                     fontWeight: FontWeight.w700),
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 isGuest
//                     ? 'Browsing as guest'
//                     : (email.isNotEmpty ? email : ''),
//                 style: TextStyle(
//                     color: Colors.white.withOpacity(0.85),
//                     fontSize: 12),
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

//   // void _showDeleteAccountDialog() {
//   //   Get.dialog(
//   //     AlertDialog(
//   //       shape: RoundedRectangleBorder(
//   //           borderRadius: BorderRadius.circular(20)),
//   //       title: const Text(
//   //         '⚠️ Delete Account',
//   //         style: TextStyle(
//   //             fontWeight: FontWeight.w800, fontSize: 16),
//   //       ),
//   //       content: const Text(
//   //         'This will permanently delete your account, all your orders, '
//   //         'and personal data. This action cannot be undone.',
//   //         style: TextStyle(
//   //             color: Colors.grey, fontSize: 13, height: 1.5),
//   //       ),
//   //       actions: [
//   //         TextButton(
//   //           onPressed: () => Get.back(),
//   //           child: const Text('Cancel',
//   //               style: TextStyle(
//   //                   color: Colors.grey,
//   //                   fontWeight: FontWeight.w600)),
//   //         ),
//   //         TextButton(
//   //           onPressed: () {
//   //             Get.back();
//   //             Get.find<AuthController>().deleteAccount();
//   //           },
//   //           child: const Text('Delete',
//   //               style: TextStyle(
//   //                   color: Color(0xFFE53935),
//   //                   fontWeight: FontWeight.w700)),
//   //         ),
//   //       ],
//   //     ),
//   //     barrierDismissible: false,
//   //   );
//   // }-
// }




// lib/shared/widgets/app_drawer.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/constants/app_dialogues.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/shared/widgets/social_meida_links.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;

    // Responsive drawer width.
    // On phones it takes most of the screen.
    // On tablets it doesn't become excessively wide.
    final drawerWidth = screenWidth < 600
        ? screenWidth * 0.86
        : 380.0;

    return SizedBox(
      width: drawerWidth.clamp(280.0, 380.0),
      child: Drawer(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 8,
        child: Column(
          children: [
            // ─────────────────────────────────────────────
            // HEADER
            // ─────────────────────────────────────────────
            _buildHeader(context),

            // ─────────────────────────────────────────────
            // SCROLLABLE MENU
            // ─────────────────────────────────────────────
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(
                  top: 8,
                  bottom: 8,
                ),
                children: [
                  _tile(
                    context,
                    icon: Icons.info_outline,
                    title: 'about_us'.tr,
                    onTap: () {
                      Get.back();
                      Get.toNamed(AppRoutes.about);
                    },
                  ),

                  _tile(
                    context,
                    icon: Icons.description_outlined,
                    title: 'terms'.tr,
                    onTap: () {
                      Get.back();
                      Get.toNamed(AppRoutes.terms);
                    },
                  ),

                  _tile(
                    context,
                    icon: Icons.privacy_tip_outlined,
                    title: 'privacy'.tr,
                    onTap: () {
                      Get.back();
                      Get.toNamed(AppRoutes.privacy);
                    },
                  ),

                  _tile(
                    context,
                    icon: Icons.help_outline_rounded,
                    title: 'help_support'.tr,
                    onTap: () {
                      Get.back();
                      Get.toNamed(AppRoutes.helpSupport);
                    },
                  ),

                  _tile(
                    context,
                    icon: Icons.help_outline,
                    title: 'faqs'.tr,
                    onTap: () {
                      Get.back();
                      Get.toNamed(AppRoutes.faqs);
                    },
                  ),

                  _tile(
                    context,
                    icon: Icons.star_outline_rounded,
                    title: 'rate_app'.tr,
                    onTap: () {
                      Get.back();
                      Get.toNamed('/rate-us');
                    },
                  ),

                  // ─────────────────────────────────────
                  // LOGGED IN / GUEST OPTIONS
                  // ─────────────────────────────────────
                  Obx(() {
                    final guestService = Get.find<GuestService>();
                    final isGuest = guestService.isGuest;

                    if (isGuest) {
                      return _buildGuestSection(context);
                    }

                    return _buildLoggedInSection(context);
                  }),
                ],
              ),
            ),

            // ─────────────────────────────────────────────
            // FIXED SOCIAL SECTION
            //
            // This is OUTSIDE the ListView.
            // SafeArea keeps it above Android navigation bar.
            // ─────────────────────────────────────────────
            SafeArea(
              top: false,
              left: false,
              right: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  12,
                ),
                child: _buildSocialSection(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  // LOGGED-IN SECTION
  // ═══════════════════════════════════════════════════════

  Widget _buildLoggedInSection(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),

        _tile(
          context,
          icon: Icons.delete_forever_outlined,
          title: 'delete_account'.tr,
          iconColor: AppColors.error,
          textColor: AppColors.error,
          onTap: () {
            Get.back();
            AppDialogs.showDeleteAccountDialog();
          },
        ),

        _tile(
          context,
          icon: Icons.logout,
          title: 'logout'.tr,
          iconColor: AppColors.error,
          textColor: AppColors.error,
          onTap: () {
            Get.back();
            AppDialogs.showLogoutDialog();
          },
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════
  // GUEST SECTION
  // ═══════════════════════════════════════════════════════

  Widget _buildGuestSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        16,
        20,
        8,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: () {
            Get.back();

            Get.find<GuestService>().exitGuestMode();

            Get.offAllNamed(AppRoutes.login);
          },
          icon: const Icon(
            Icons.login_rounded,
            size: 18,
            color: Colors.white,
          ),
          label: AppText(
            'login_signup'.tr,
            isButton: true,
            color: Colors.white,
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  // SOCIAL LINKS
  // ═══════════════════════════════════════════════════════

  Widget _buildSocialSection(BuildContext context) {
    return const SocialMediaLinks(
      facebookUrl: 'https://facebook.com/share/1DJjW2kxLF/',
      youtubeUrl: 'https://www.youtube.com/channel/UCzrQv2iovaqiEJa3KmmVQmA',
      instagramUrl: 'https://instagram.com/ghar.grocery',
      tiktokUrl: 'https://tiktok.com/@grocery.ghar',
    );
  }

  // ═══════════════════════════════════════════════════════
  // HEADER
  // ═══════════════════════════════════════════════════════

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final media = MediaQuery.of(context);

    final width = media.size.width;
    final height = media.size.height;

    final isSmallPhone = height < 700;
    final isLargeScreen = width >= 600;

    final isGuest = Get.find<GuestService>().isGuest;

    // ────────────────────────────────────────────────────
    // Responsive values
    // ────────────────────────────────────────────────────

    final horizontalPadding = isLargeScreen
        ? 24.0
        : 20.0;

    final topPadding = isSmallPhone
        ? 32.0
        : 48.0;

    final bottomPadding = isSmallPhone
        ? 18.0
        : 24.0;

    final avatarRadius = isLargeScreen
        ? 38.0
        : 34.0;

    // ────────────────────────────────────────────────────
    // Profile information
    // ────────────────────────────────────────────────────

    String name = '';
    String email = '';
    String avatarUrl = '';

    if (!isGuest && Get.isRegistered<ProfileController>()) {
      final profile = Get.find<ProfileController>();

      name = profile.name;
      email = profile.email;
      avatarUrl = profile.avatarUrl;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        topPadding,
        horizontalPadding,
        bottomPadding,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.success,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ─────────────────────────────────────────────
          // AVATAR
          // ─────────────────────────────────────────────

          _buildProfileAvatar(
  avatarUrl: avatarUrl,
  name: name,
  radius: avatarRadius,
  isGuest: isGuest,
),

          const SizedBox(width: 14),

          // ─────────────────────────────────────────────
          // NAME + EMAIL
          // ─────────────────────────────────────────────

          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  isGuest
                      ? 'Guest User'
                      : (name.isNotEmpty ? name : 'Welcome!'),
                  isTitle: true,
                  color: Colors.white,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 4),

                AppText(
                  isGuest
                      ? 'Browsing as guest'
                      : (email.isNotEmpty ? email : ''),
                  isCaption: true,
                  color: Colors.white.withOpacity(0.85),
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


  Widget _buildProfileAvatar({
  required String avatarUrl,
  required String name,
  required double radius,
  required bool isGuest,
}) {
  // Guest user
  if (isGuest) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white.withOpacity(0.3),
      child: Icon(
        Icons.person_rounded,
        color: Colors.white,
        size: radius,
      ),
    );
  }

  // No profile image → show first letter
  if (avatarUrl.trim().isEmpty) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white.withOpacity(0.3),
      child: AppText(
        name.trim().isNotEmpty
            ? name.trim()[0].toUpperCase()
            : 'U',
        fontSize: radius >= 38 ? 30 : 28,
        fontWeight: FontWeight.w800,
        color: Colors.white,
      ),
    );
  }

  // Profile image
  Widget fallback() {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white.withOpacity(0.3),
      child: AppText(
        name.trim().isNotEmpty
            ? name.trim()[0].toUpperCase()
            : 'U',
        fontSize: radius >= 38 ? 30 : 28,
        fontWeight: FontWeight.w800,
        color: Colors.white,
      ),
    );
  }

  // Try Base64 first
  try {
    final bytes = base64Decode(avatarUrl);

    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white.withOpacity(0.3),
      child: ClipOval(
        child: Image.memory(
          bytes,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback(),
        ),
      ),
    );
  } catch (_) {
    // Not Base64 → treat it as URL
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white.withOpacity(0.3),
      child: ClipOval(
        child: Image.network(
          avatarUrl,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback(),
        ),
      ),
    );
  }
}

  // ═══════════════════════════════════════════════════════
  // MENU TILE
  // ═══════════════════════════════════════════════════════

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    final theme = Theme.of(context);

    final normalIconColor = theme.colorScheme.onSurface;
    final normalTextColor = theme.colorScheme.onSurface;

    return ListTile(
      dense: true,

      // Responsive vertical padding
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 2,
      ),

      leading: Icon(
        icon,
        color: iconColor ?? normalIconColor,
        size: 22,
      ),

      title: AppText(
        title,
        isBody: true,
        fontWeight: FontWeight.w500,
        color: textColor ?? normalTextColor,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),

      trailing: Icon(
        Icons.chevron_right_rounded,
        color: theme.colorScheme.onSurface.withOpacity(0.35),
        size: 18,
      ),

      onTap: onTap,
    );
  }
}