// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/auth_controllers.dart';
// import 'package:grocery_app/controllers/profile_controllers.dart';


// import '../../core/routes/app_routes.dart';

// class AppDrawer extends StatelessWidget {
//   AppDrawer({super.key});

//     final AuthController authController =
//         Get.put(  AuthController());
  
//    final ProfileController profileController =
//         Get.put(  ProfileController());

//   @override
//   Widget build(BuildContext context) {

//     return Drawer(

//       backgroundColor: const Color(0xFFF8F8F8),

//       child: Column(

//         children: [

//           /// HEADER
//           Container(

//             width: double.infinity,

//             padding: const EdgeInsets.only(
//               top: 60,
//               left: 20,
//               right: 20,
//               bottom: 30,
//             ),

//             decoration: const BoxDecoration(

//               gradient: LinearGradient(
//                 colors: [
//                   Color(0xFF43A047),
//                   Color(0xFF66BB6A),
//                 ],
//               ),
//             ),

//             child: Column(

//               crossAxisAlignment:
//                   CrossAxisAlignment.start,

//               children: [

//                 Row(

//                   children: [

//                     Container(

//                       padding: const EdgeInsets.all(4),

//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius:
//                             BorderRadius.circular(50),
//                       ),

//                       child: const CircleAvatar(
//                         radius: 34,
//                         backgroundColor:
//                             Color(0xFFE8F5E9),

//                         child: Icon(
//                           Icons.person,
//                           size: 38,
//                           color: Colors.green,
//                         ),
//                       ),
//                     ),

//                     const SizedBox(width: 16),

//                     Expanded(

//                       child: Column(

//                         crossAxisAlignment:
//                             CrossAxisAlignment.start,

//                         children: [

//                           Text(

//                             Get.find<ProfileController>()
//                                 .name
//                                 ,

//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 22,
//                               fontWeight:
//                                   FontWeight.bold,
//                             ),
//                           ),

//                           const SizedBox(height: 6),

//                           Text(

//                               Get.find<ProfileController>()
//                                 .email
//                                 ,

//                             style: TextStyle(
//                               color:
//                                   Colors.white.withOpacity(
//                                 0.9,
//                               ),

//                               fontSize: 15,
//                             ),
//                           ),

//                         ],
//                       ),
//                     ),

//                   ],
//                 ),

//                 const SizedBox(height: 25),

//                 /// QUICK ACTIONS
//                 Row(

//                   children: [

//                     quickAction(
//                       icon: Icons.shopping_bag,
//                       title: "Orders",
//                     ),

//                     const SizedBox(width: 12),

//                     quickAction(
//                       icon: Icons.favorite,
//                       title: "Wishlist",
//                     ),

//                   ],
//                 ),

//               ],
//             ),
//           ),

//           /// MENU ITEMS
//           Expanded(

//             child: ListView(

//               padding: const EdgeInsets.symmetric(
//                 vertical: 12,
//               ),

//               children: [

//                 drawerTile(
//                   icon: Icons.home_outlined,
//                   title: "Home",
//                   onTap: () {
//                     Get.back();
//                   },
//                 ),

//                 drawerTile(
//                   icon: Icons.shopping_bag_outlined,
//                   title: "My Orders",
//                   onTap: () {
//                     Get.back();
//                     Get.toNamed(AppRoutes.orders);
//                   },
//                 ),

//                 drawerTile(
//                   icon: Icons.location_on_outlined,
//                   title: "My Addresses",
//                   onTap: () {},
//                 ),

//                 drawerTile(
//                   icon: Icons.notifications_none,
//                   title: "Notifications",
//                   onTap: () {},
//                 ),

//                 drawerTile(
//                   icon: Icons.support_agent,
//                   title: "Customer Support",
//                   onTap: () {},
//                 ),

//                 const Padding(

//                   padding: EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: 10,
//                   ),

//                   child: Divider(),
//                 ),

//                 drawerTile(
//                   icon: Icons.info_outline,
//                   title: "About Us",
//                   onTap: () {},
//                 ),

//                 drawerTile(
//                   icon: Icons.help_outline,
//                   title: "FAQs",
//                   onTap: () {},
//                 ),

//                 drawerTile(
//                   icon: Icons.description_outlined,
//                   title: "Terms & Conditions",
//                   onTap: () {},
//                 ),

//                 drawerTile(
//                   icon: Icons.privacy_tip_outlined,
//                   title: "Privacy Policy",
//                   onTap: () {},
//                 ),

//                 drawerTile(
//                   icon: Icons.phone_outlined,
//                   title: "Contact Us",
//                   onTap: () {},
//                 ),

//                 drawerTile(
//                   icon: Icons.settings_outlined,
//                   title: "Settings",
//                   onTap: () {},
//                 ),

//                 const Padding(

//                   padding: EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: 10,
//                   ),

//                   child: Divider(),
//                 ),

//                 drawerTile(
                
//                   icon: Icons.logout,
                
//                   title: "Logout",
                
//                   iconColor: Colors.red,
                
//                   textColor: Colors.red,
                
//                   onTap: () async {
                
//                     await Get.find<AuthController>().logout();
                
//                     Get.offAllNamed(
//                       AppRoutes.login,
//                     );
//                   },
//                 ),
//                 SizedBox(height: 15,)

//               ],
//             ),
//           ),

//           /// VERSION
//           Padding(

//             padding: const EdgeInsets.only(
//               bottom: 20,
//             ),

//             child: Text(

//               "Version 1.0.0",

//               style: TextStyle(
//                 color: Colors.grey.shade600,
//               ),
//             ),
//           ),

//         ],
//       ),
//     );
//   }

//   Widget drawerTile({

//     required IconData icon,
//     required String title,
//     required VoidCallback onTap,

//     Color iconColor = Colors.black87,
//     Color textColor = Colors.black87,

//   }) {

//     return ListTile(

//       leading: Container(

//         padding: const EdgeInsets.all(10),

//         decoration: BoxDecoration(

//           color: Colors.white,

//           borderRadius:
//               BorderRadius.circular(14),
//         ),

//         child: Icon(
//           icon,
//           color: iconColor,
//         ),
//       ),

//       title: Text(

//         title,

//         style: TextStyle(
//           color: textColor,
//           fontSize: 16,
//           fontWeight: FontWeight.w500,
//         ),
//       ),

//       trailing: const Icon(
//         Icons.arrow_forward_ios,
//         size: 16,
//       ),

//       onTap: onTap,
//     );
//   }

//   Widget quickAction({

//     required IconData icon,
//     required String title,

//   }) {

//     return Expanded(

//       child: Container(

//         padding: const EdgeInsets.symmetric(
//           vertical: 12,
//         ),

//         decoration: BoxDecoration(

//           color: Colors.white.withOpacity(0.2),

//           borderRadius:
//               BorderRadius.circular(18),
//         ),

//         child: Column(

//           children: [

//             Icon(
//               icon,
//               color: Colors.white,
//             ),

//             const SizedBox(height: 6),

//             Text(

//               title,

//               style: const TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),

//           ],
//         ),
//       ),
//     );
//   }
// }



// // lib/shared/widgets/app_drawer.dart
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/auth_controllers.dart';

// import 'package:grocery_app/controllers/order_controller.dart';
// import 'package:grocery_app/controllers/profile_controllers.dart';
// import 'package:grocery_app/core/routes/app_routes.dart';

// class AppDrawer extends StatelessWidget {
//   const AppDrawer({super.key});

//   // Safe finder — returns null if not registered yet
//   ProfileController? get _profile =>
//       Get.isRegistered<ProfileController>()
//           ? Get.find<ProfileController>()
//           : null;

//   AuthController get _auth => Get.find<AuthController>();

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       backgroundColor: const Color(0xFFF8F8F8),
//       child: Column(
//         children: [
//           // ── HEADER ──────────────────────────────────
//           GetBuilder<ProfileController>(
//             // init: ProfileController() ← removed, use existing instance
//             builder: (ctrl) => _buildHeader(ctrl),
//           ),

//           // ── MENU ────────────────────────────────────
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.symmetric(vertical: 12),
//               children: [
//                 _drawerTile(
//                   icon: Icons.home_outlined,
//                   title: 'Home',
//                   onTap: () => Get.back(),
//                 ),
//                 _drawerTile(
//                   icon: Icons.shopping_bag_outlined,
//                   title: 'My Orders',
//                   onTap: () {
//                     Get.back();
//                     Get.toNamed(AppRoutes.orders);
//                   },
//                 ),
//                 _drawerTile(
//                   icon: Icons.favorite_outline,
//                   title: 'Wishlist',
//                   onTap: () {
//                     Get.back();
//                     // navigate to favourites tab
//                   },
//                 ),
//                 _drawerTile(
//                   icon: Icons.location_on_outlined,
//                   title: 'My Addresses',
//                   onTap: () {},
//                 ),
//                 _drawerTile(
//                   icon: Icons.notifications_none,
//                   title: 'Notifications',
//                   onTap: () {},
//                 ),
//                 _drawerTile(
//                   icon: Icons.support_agent,
//                   title: 'Customer Support',
//                   onTap: () {},
//                 ),
//                 const Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                   child: Divider(),
//                 ),
//                 _drawerTile(
//                   icon: Icons.info_outline,
//                   title: 'About Us',
//                   onTap: () {},
//                 ),
//                 _drawerTile(
//                   icon: Icons.help_outline,
//                   title: 'FAQs',
//                   onTap: () {},
//                 ),
//                 _drawerTile(
//                   icon: Icons.description_outlined,
//                   title: 'Terms & Conditions',
//                   onTap: () {},
//                 ),
//                 _drawerTile(
//                   icon: Icons.privacy_tip_outlined,
//                   title: 'Privacy Policy',
//                   onTap: () {},
//                 ),
//                 const Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                   child: Divider(),
//                 ),
//                 _drawerTile(
//                   icon: Icons.logout,
//                   title: 'Logout',
//                   iconColor: Colors.red,
//                   textColor: Colors.red,
//                   onTap: () async {
//                     Get.back();
//                     await _auth.logout();
//                     Get.offAllNamed(AppRoutes.login);
//                   },
//                 ),
//                 const SizedBox(height: 15),
//               ],
//             ),
//           ),

//           // ── VERSION ──────────────────────────────────
//           Padding(
//             padding: const EdgeInsets.only(bottom: 20),
//             child: Text(
//               'Version 1.0.0',
//               style: TextStyle(color: Colors.grey.shade600),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeader(ProfileController ctrl) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.only(
//           top: 60, left: 20, right: 20, bottom: 30),
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               // Avatar
//               Container(
//                 padding: const EdgeInsets.all(4),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(50),
//                 ),
//                 child: CircleAvatar(
//                   radius: 34,
//                   backgroundColor: const Color(0xFFE8F5E9),
//                   child: ctrl.avatarUrl.isNotEmpty
//                       ? ClipOval(
//                           child: Image.network(
//                             ctrl.avatarUrl,
//                             fit: BoxFit.cover,
//                             width: 68,
//                             height: 68,
//                             errorBuilder: (_, __, ___) => _avatarFallback(ctrl.name),
//                           ),
//                         )
//                       : _avatarFallback(ctrl.name),
//                 ),
//               ),
//               const SizedBox(width: 16),

//               // Name + Email
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       ctrl.name.isNotEmpty ? ctrl.name : 'Welcome!',
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       ctrl.email.isNotEmpty ? ctrl.email : '',
//                       style: TextStyle(
//                         color: Colors.white.withOpacity(0.9),
//                         fontSize: 13,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 20),

//           // Quick actions
//           Row(
//             children: [
//               _quickAction(
//                 icon: Icons.shopping_bag,
//                 title: 'Orders',
//                 onTap: () {
//                   Get.back();
//                   Get.toNamed(AppRoutes.orders);
//                 },
//               ),
//               const SizedBox(width: 12),
//               _quickAction(
//                 icon: Icons.favorite,
//                 title: 'Wishlist',
//                 onTap: () => Get.back(),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _avatarFallback(String name) {
//     return Icon(
//       name.isNotEmpty ? Icons.person : Icons.person_outline,
//       size: 38,
//       color: Colors.green,
//     );
//   }

//   Widget _drawerTile({
//     required IconData icon,
//     required String title,
//     required VoidCallback onTap,
//     Color iconColor = Colors.black87,
//     Color textColor = Colors.black87,
//   }) {
//     return ListTile(
//       leading: Container(
//         padding: const EdgeInsets.all(10),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(14),
//         ),
//         child: Icon(icon, color: iconColor),
//       ),
//       title: Text(
//         title,
//         style: TextStyle(
//           color: textColor,
//           fontSize: 16,
//           fontWeight: FontWeight.w500,
//         ),
//       ),
//       trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//       onTap: onTap,
//     );
//   }

//   Widget _quickAction({
//     required IconData icon,
//     required String title,
//     required VoidCallback onTap,
//   }) {
//     return Expanded(
//       child: GestureDetector(
//         onTap: onTap,
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 12),
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.2),
//             borderRadius: BorderRadius.circular(18),
//           ),
//           child: Column(
//             children: [
//               Icon(icon, color: Colors.white),
//               const SizedBox(height: 6),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }




import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/routes/app_routes.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFFF8F8F8),
      child: Column(
        children: [
          // ── HEADER ──
          GetBuilder<ProfileController>(
            builder: (ctrl) => _buildHeader(ctrl),
          ),

          // ── MENU ──
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _tile(
  icon: Icons.info_outline,
  title: 'About Us',
  onTap: () { Get.back(); Get.toNamed(AppRoutes.about); },
),
_tile(
  icon: Icons.description_outlined,
  title: 'Terms & Conditions',
  onTap: () { Get.back(); Get.toNamed(AppRoutes.terms); },
),
_tile(
  icon: Icons.privacy_tip_outlined,
  title: 'Privacy Policy',
  onTap: () { Get.back(); Get.toNamed(AppRoutes.privacy); },
),
_tile(
  icon: Icons.help_outline,
  title: 'FAQs',
  onTap: () { Get.back(); Get.toNamed(AppRoutes.faqs); },
),
_tile(
  icon: Icons.star_outline_rounded,
  title: 'Rate Our App',
  onTap: () { Get.back();  },
),

// Add this inside the ListView, after the Divider before Logout:
_tile(
  icon: Icons.delete_forever_outlined,
  title: 'Delete Account',
  iconColor: Colors.red,
  textColor: Colors.red,
  onTap: () {
    Get.back();
    _showDeleteAccountDialog();
  },
),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 8),
                  child: Divider(color: Colors.grey[300]),
                ),
                _tile(
                  icon: Icons.logout,
                  title: 'Logout',
                  iconColor: Colors.red,
                  textColor: Colors.red,
                  onTap: () async {
                    Get.back();
                    await Get.find<AuthController>().logout();
                    Get.offAllNamed(AppRoutes.login);
                  },
                ),
              ],
            ),
          ),

          // ── VERSION ──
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

  Widget _buildHeader(ProfileController ctrl) {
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
            child: ctrl.avatarUrl.isNotEmpty
                ? ClipOval(
                    child: Image.network(ctrl.avatarUrl,
                        fit: BoxFit.cover,
                        width: 72,
                        height: 72,
                        errorBuilder: (_, __, ___) =>
                            _avatarFallback(ctrl.name)),
                  )
                : _avatarFallback(ctrl.name),
          ),
          const SizedBox(width: 14),

          // Name + email
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ctrl.name.isNotEmpty ? ctrl.name : 'Welcome!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (ctrl.email.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    ctrl.email,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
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




  void _showDeleteAccountDialog() {
  Get.dialog(
    AlertDialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20)),
      title: const Text(
        '⚠️ Delete Account',
        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
      ),
      content: const Text(
        'This will permanently delete your account, all your orders, and personal data. '
        'This action cannot be undone.',
        style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel',
              style: TextStyle(
                  color: Colors.grey, fontWeight: FontWeight.w600)),
        ),
        TextButton(
          onPressed: () {
            Get.back();
            Get.find<AuthController>().deleteAccount();
          },
          child: const Text(
            'Delete',
            style: TextStyle(
                color: Color(0xFFE53935),
                fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
    barrierDismissible: false,
  );
}
}