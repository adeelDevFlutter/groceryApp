
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/core/routes/app_routes.dart';
// import 'package:grocery_app/widgets/appBackButton.dart';
// import 'package:url_launcher/url_launcher.dart';

// class HelpSupportView extends StatelessWidget {
//   const HelpSupportView({super.key});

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
//         leading: AppBackButton(),
//         title: const Text(
//           'Help & Support',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w800,
//             color: Color(0xFF1A1A2E),
//           ),
//         ),
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [

//             // ── HERO BANNER ──────────────────────────────
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(24),
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 borderRadius: BorderRadius.circular(24),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           'How can we\nhelp you? 👋',
//                           style: TextStyle(
//                             fontSize: 22,
//                             fontWeight: FontWeight.w900,
//                             color: Colors.white,
//                             height: 1.2,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         Text(
//                           'We\'re here for you 7 days\na week, anytime.',
//                           style: TextStyle(
//                             fontSize: 13,
//                             color: Colors.white.withOpacity(0.85),
//                             height: 1.5,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const Text('🛵', style: TextStyle(fontSize: 52)),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 24),

//             // ── CONTACT OPTIONS ───────────────────────────
//             _sectionTitle('Contact Us'),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(
//                   child: _contactCard(
//                     emoji: '📞',
//                     title: 'Call Us',
//                     subtitle: '+92 3331727772',
//                     color: const Color(0xFFE8F5E9),
//                     accentColor: const Color(0xFF4CAF50),
//                     onTap: () {},
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                Expanded(
//   child: _contactCard(
//     emoji: '💬',
//     title: 'WhatsApp',
//     subtitle: 'Chat with us',
//     color: const Color(0xFFE8F5E9),
//     accentColor: const Color(0xFF4CAF50),
//     onTap: openWhatsApp,
//   ),
// ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(
//   child: _contactCard(
//     emoji: '📧',
//     title: 'Email',
//     subtitle: 'groceryghar.team@gmail.com',
//     color: const Color(0xFFE3F2FD),
//     accentColor: const Color(0xFF1976D2),
//     onTap: openEmail,
//   ),
// ),
//                 // const SizedBox(width: 12),
//                 // Expanded(
//                 //   child: _contactCard(
//                 //     emoji: '🤖',
//                 //     title: 'Ask Sabzi',
//                 //     subtitle: 'AI Assistant',
//                 //     color: const Color(0xFFF3E5F5),
//                 //     accentColor: const Color(0xFF7B1FA2),
//                 //     onTap: () => Get.toNamed(AppRoutes.assistant),
//                 //   ),
//                 // ),
//               ],
//             ),
//             const SizedBox(height: 28),

//             // ── QUICK HELP TOPICS ─────────────────────────
//             _sectionTitle('Quick Help'),
//             const SizedBox(height: 12),
//             _quickHelpTile(
//               icon: Icons.shopping_bag_outlined,
//               color: const Color(0xFF4CAF50),
//               title: 'Order Issues',
//               subtitle: 'Wrong item, missing product, order not received',
//               topics: const [
//                 'If you received a wrong item, contact us within 24 hours with a photo.',
//                 'Missing items from your order will be refunded or re-delivered promptly.',
//                 'If your order hasn\'t arrived, check your order status in Order History.',
//               ],
//             ),
//             const SizedBox(height: 10),
//             _quickHelpTile(
//               icon: Icons.delivery_dining_outlined,
//               color: const Color(0xFF00897B),
//               title: 'Delivery',
//               subtitle: 'Delivery time, areas, tracking',
//               topics: const [
//                 'We deliver to all major areas of Bahawalpur city.',
//                 'Standard delivery takes 1–3 hours depending on your location.',
//                 'Live order tracking is coming soon — check Order History for status updates.',
//               ],
//             ),
//             const SizedBox(height: 10),
//             _quickHelpTile(
//               icon: Icons.payment_outlined,
//               color: const Color(0xFF1976D2),
//               title: 'Payments & Refunds',
//               subtitle: 'Payment methods, refund process',
//               topics: const [
//                 'We currently accept Cash on Delivery (COD). Online payment coming soon.',
//                 'Refunds for damaged or wrong items are processed within 3–5 business days.',
//                 'Contact support within 24 hours of delivery for any payment issues.',
//               ],
//             ),
//             const SizedBox(height: 10),
//             _quickHelpTile(
//               icon: Icons.cancel_outlined,
//               color: const Color(0xFFE53935),
//               title: 'Cancellations',
//               subtitle: 'How to cancel, cancellation policy',
//               topics: const [
//                 'You can cancel your order before it is dispatched.',
//                 'Once your order is dispatched, cancellation is not possible.',
//                 'To cancel, go to Order History and tap on your active order.',
//               ],
//             ),
//             const SizedBox(height: 10),
//             _quickHelpTile(
//               icon: Icons.person_outline_rounded,
//               color: const Color(0xFF7B1FA2),
//               title: 'Account & Profile',
//               subtitle: 'Login issues, profile updates, password',
//               topics: const [
//                 'To update your profile, go to Profile tab and tap Edit.',
//                 'If you forgot your password, use the "Forgot Password" option on login.',
//                 'To delete your account, delete account form app drawer delete account option.',
//               ],
//             ),
//             const SizedBox(height: 28),

//             // ── LINKS ────────────────────────────────────
//             // _sectionTitle('More Information'),
//             // const SizedBox(height: 12),
//             // _linkTile(
//             //   icon: Icons.quiz_outlined,
//             //   title: 'Frequently Asked Questions',
//             //   subtitle: 'Find quick answers to common queries',
//             //   onTap: () => Get.toNamed(AppRoutes.faqs),
//             // ),
//             // const SizedBox(height: 10),
//             // _linkTile(
//             //   icon: Icons.privacy_tip_outlined,
//             //   title: 'Privacy Policy',
//             //   subtitle: 'How we handle your data',
//             //   onTap: () => Get.toNamed(AppRoutes.privacy),
//             // ),
//             // const SizedBox(height: 10),
//             // _linkTile(
//             //   icon: Icons.description_outlined,
//             //   title: 'Terms & Conditions',
//             //   subtitle: 'Our terms of service',
//             //   onTap: () => Get.toNamed(AppRoutes.terms),
//             // ),
//             // const SizedBox(height: 10),
//             // _linkTile(
//             //   icon: Icons.info_outline_rounded,
//             //   title: 'About FreshMart',
//             //   subtitle: 'Our story and mission',
//             //   onTap: () => Get.toNamed(AppRoutes.about),
//             // ),
//             // const SizedBox(height: 28),

//             // ── WORKING HOURS ─────────────────────────────
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(18),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(18),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.04),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     '🕐 Support Hours',
//                     style: TextStyle(
//                       fontSize: 15,
//                       fontWeight: FontWeight.w800,
//                       color: Color(0xFF1A1A2E),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   _hoursRow('Monday – Saturday', '9:00 AM – 9:00 PM'),
//                   const SizedBox(height: 8),
//                   _hoursRow('Sunday', '10:00 AM – 6:00 PM'),
//                   const SizedBox(height: 12),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 12, vertical: 8),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFE8F5E9),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: const Row(
//                       children: [
//                         Icon(Icons.check_circle_outline,
//                             size: 16, color: Color(0xFF4CAF50)),
//                         SizedBox(width: 8),
//                         Text(
//                           'App ordering is available 24/7',
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                             color: Color(0xFF2E7D32),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 30),
//           ],
//         ),
//       ),
//     );
//   }


//   Future<void> openEmail() async {
//   final Uri emailUri = Uri(
//     scheme: 'mailto',
//     path: 'groceryghar.team@gmail.com',
//     queryParameters: {
//       'subject': 'Support Request',
//       'body': 'Hello GroceryGhar Team,',
//     },
//   );

//   if (!await launchUrl(emailUri)) {
//     throw Exception('Could not launch email');
//   }
// }

// Future<void> openWhatsApp() async {
//   const phone = '923007034543'; // Country code without +
//   const message = 'Hello GroceryGhar Team';

//   final Uri whatsappUri = Uri.parse(
//     'https://wa.me/$phone?text=${Uri.encodeComponent(message)}',
//   );

//   if (!await launchUrl(
//     whatsappUri,
//     mode: LaunchMode.externalApplication,
//   )) {
//     throw Exception('Could not launch WhatsApp');
//   }
// }

//   // ── Section title ─────────────────────────────────────
//   Widget _sectionTitle(String title) => Text(
//         title,
//         style: const TextStyle(
//           fontSize: 16,
//           fontWeight: FontWeight.w800,
//           color: Color(0xFF1A1A2E),
//         ),
//       );

//   // ── Contact card ──────────────────────────────────────
//   Widget _contactCard({
//     required String emoji,
//     required String title,
//     required String subtitle,
//     required Color color,
//     required Color accentColor,
//     required VoidCallback onTap,
//   }) =>
//       GestureDetector(
//         onTap: onTap,
//         child: Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.04),
//                 blurRadius: 8,
//                 offset: const Offset(0, 3),
//               ),
//             ],
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 width: 42,
//                 height: 42,
//                 decoration: BoxDecoration(
//                   color: color,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Center(
//                   child: Text(emoji,
//                       style: const TextStyle(fontSize: 20)),
//                 ),
//               ),
//               const SizedBox(height: 10),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w800,
//                   color: Color(0xFF1A1A2E),
//                 ),
//               ),
//               const SizedBox(height: 2),
//               Text(
//                 subtitle,
//                 style: TextStyle(fontSize: 11, color: Colors.grey[500]),
//               ),
//             ],
//           ),
//         ),
//       );

//   // ── Quick help expandable tile ─────────────────────────
//   Widget _quickHelpTile({
//     required IconData icon,
//     required Color color,
//     required String title,
//     required String subtitle,
//     required List<String> topics,
//   }) =>
//       Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: _ExpandableTile(
//           icon: icon,
//           color: color,
//           title: title,
//           subtitle: subtitle,
//           topics: topics,
//         ),
//       );

//   // ── Navigation link tile ──────────────────────────────
//   Widget _linkTile({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required VoidCallback onTap,
//   }) =>
//       GestureDetector(
//         onTap: onTap,
//         child: Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.04),
//                 blurRadius: 8,
//                 offset: const Offset(0, 3),
//               ),
//             ],
//           ),
//           child: Row(
//             children: [
//               Container(
//                 width: 40,
//                 height: 40,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFE8F5E9),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(icon,
//                     size: 20, color: const Color(0xFF4CAF50)),
//               ),
//               const SizedBox(width: 14),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       title,
//                       style: const TextStyle(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w700,
//                         color: Color(0xFF1A1A2E),
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       subtitle,
//                       style: TextStyle(
//                           fontSize: 11, color: Colors.grey[500]),
//                     ),
//                   ],
//                 ),
//               ),
//               Icon(Icons.arrow_forward_ios_rounded,
//                   size: 14, color: Colors.grey[400]),
//             ],
//           ),
//         ),
//       );

//   // ── Hours row ─────────────────────────────────────────
//   Widget _hoursRow(String day, String hours) => Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             day,
//             style: TextStyle(
//               fontSize: 13,
//               color: Colors.grey[600],
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           Text(
//             hours,
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w700,
//               color: Color(0xFF1A1A2E),
//             ),
//           ),
//         ],
//       );
// }

// // ── Expandable tile widget ────────────────────────────────────
// class _ExpandableTile extends StatefulWidget {
//   final IconData icon;
//   final Color color;
//   final String title;
//   final String subtitle;
//   final List<String> topics;

//   const _ExpandableTile({
//     required this.icon,
//     required this.color,
//     required this.title,
//     required this.subtitle,
//     required this.topics,
//   });

//   @override
//   State<_ExpandableTile> createState() => _ExpandableTileState();
// }

// class _ExpandableTileState extends State<_ExpandableTile> {
//   bool _expanded = false;

//   @override
//   Widget build(BuildContext context) {
//     return ExpansionTile(
//       onExpansionChanged: (v) => setState(() => _expanded = v),
//       tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
//       childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       collapsedShape:
//           RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       leading: Container(
//         width: 40,
//         height: 40,
//         decoration: BoxDecoration(
//           color: _expanded
//               ? widget.color
//               : widget.color.withOpacity(0.12),
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Icon(
//           widget.icon,
//           size: 20,
//           color: _expanded ? Colors.white : widget.color,
//         ),
//       ),
//       title: Text(
//         widget.title,
//         style: const TextStyle(
//           fontSize: 13,
//           fontWeight: FontWeight.w700,
//           color: Color(0xFF1A1A2E),
//         ),
//       ),
//       subtitle: Text(
//         widget.subtitle,
//         style: TextStyle(fontSize: 11, color: Colors.grey[500]),
//       ),
//       iconColor: widget.color,
//       collapsedIconColor: Colors.grey[400],
//       children: [
//         Column(
//           children: widget.topics.map((topic) {
//             return Padding(
//               padding: const EdgeInsets.only(bottom: 10),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Container(
//                     margin: const EdgeInsets.only(top: 5),
//                     width: 6,
//                     height: 6,
//                     decoration: BoxDecoration(
//                       color: widget.color,
//                       shape: BoxShape.circle,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Text(
//                       topic,
//                       style: TextStyle(
//                         fontSize: 13,
//                         color: Colors.grey[600],
//                         height: 1.55,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }).toList(),
//         ),
//       ],
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/appBackButton.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpSupportView extends StatelessWidget {
  const HelpSupportView({super.key});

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
        leading: const AppBackButton(),
        title: AppText(
          'help_support_title'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── HERO BANNER ──────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.success, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          'help_hero_title'.tr,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.2,
                        ),
                        const SizedBox(height: 8),
                        AppText(
                          'help_hero_subtitle'.tr,
                          isBody: true,
                          color: Colors.white.withValues(alpha: 0.85),
                          height: 1.5,
                        ),
                      ],
                    ),
                  ),
                  const Text('🛵', style: TextStyle(fontSize: 52)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── CONTACT OPTIONS ───────────────────────────
            _sectionTitle(context, 'help_contact_us'.tr),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _contactCard(
                    context,
                    emoji: '📞',
                    title: 'help_call_us'.tr,
                    subtitle: '+92 3331727772',
                    color: const Color(0xFFE8F5E9),
                    accentColor: AppColors.primary,
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _contactCard(
                    context,
                    emoji: '💬',
                    title: 'help_whatsapp'.tr,
                    subtitle: 'help_chat_with_us'.tr,
                    color: const Color(0xFFE8F5E9),
                    accentColor: AppColors.primary,
                    onTap: openWhatsApp,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _contactCard(
                    context,
                    emoji: '📧',
                    title: 'help_email'.tr,
                    subtitle: 'groceryghar.team@gmail.com',
                    color: const Color(0xFFE3F2FD),
                    accentColor: const Color(0xFF1976D2),
                    onTap: openEmail,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // ── QUICK HELP TOPICS ─────────────────────────
            _sectionTitle(context, 'help_quick_help'.tr),
            const SizedBox(height: 12),
            _quickHelpTile(
              context,
              icon: Icons.shopping_bag_outlined,
              color: AppColors.primary,
              title: 'help_order_issues_title'.tr,
              subtitle: 'help_order_issues_subtitle'.tr,
              topics: [
                'help_order_topic_1'.tr,
                'help_order_topic_2'.tr,
                'help_order_topic_3'.tr,
              ],
            ),
            const SizedBox(height: 10),
            _quickHelpTile(
              context,
              icon: Icons.delivery_dining_outlined,
              color: const Color(0xFF00897B),
              title: 'help_delivery_title'.tr,
              subtitle: 'help_delivery_subtitle'.tr,
              topics: [
                'help_delivery_topic_1'.tr,
                'help_delivery_topic_2'.tr,
                'help_delivery_topic_3'.tr,
              ],
            ),
            const SizedBox(height: 10),
            _quickHelpTile(
              context,
              icon: Icons.payment_outlined,
              color: const Color(0xFF1976D2),
              title: 'help_payments_title'.tr,
              subtitle: 'help_payments_subtitle'.tr,
              topics: [
                'help_payments_topic_1'.tr,
                'help_payments_topic_2'.tr,
                'help_payments_topic_3'.tr,
              ],
            ),
            const SizedBox(height: 10),
            _quickHelpTile(
              context,
              icon: Icons.cancel_outlined,
              color: AppColors.error,
              title: 'help_cancellations_title'.tr,
              subtitle: 'help_cancellations_subtitle'.tr,
              topics: [
                'help_cancellations_topic_1'.tr,
                'help_cancellations_topic_2'.tr,
                'help_cancellations_topic_3'.tr,
              ],
            ),
            const SizedBox(height: 10),
            _quickHelpTile(
              context,
              icon: Icons.person_outline_rounded,
              color: const Color(0xFF7B1FA2),
              title: 'help_account_title'.tr,
              subtitle: 'help_account_subtitle'.tr,
              topics: [
                'help_account_topic_1'.tr,
                'help_account_topic_2'.tr,
                'help_account_topic_3'.tr,
              ],
            ),
            const SizedBox(height: 28),

            // ── WORKING HOURS ─────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    'help_support_hours'.tr,
                    isBody: true,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                  const SizedBox(height: 14),
                  _hoursRow(context, 'help_monday_saturday'.tr, 'help_monday_saturday_hours'.tr),
                  const SizedBox(height: 8),
                  _hoursRow(context, 'help_sunday'.tr, 'help_sunday_hours'.tr),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        AppText(
                          'help_app_ordering'.tr,
                          isCaption: true,
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Future<void> openEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'groceryghar.team@gmail.com',
      queryParameters: {
        'subject': 'help_email_subject'.tr,
        'body': 'help_email_body'.tr,
      },
    );

    if (!await launchUrl(emailUri)) {
      throw Exception('Could not launch email');
    }
  }

  Future<void> openWhatsApp() async {
    const phone = '923007034543';
    const message = 'Hello GroceryGhar Team';

    final Uri whatsappUri = Uri.parse(
      'https://wa.me/$phone?text=${Uri.encodeComponent(message)}',
    );

    if (!await launchUrl(
      whatsappUri,
      mode: LaunchMode.externalApplication,
    )) {
      throw Exception('Could not launch WhatsApp');
    }
  }

  // ── Section title ─────────────────────────────────────
  Widget _sectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return AppText(
      title,
      isBody: true,
      fontWeight: FontWeight.w800,
      color: theme.colorScheme.onSurface,
    );
  }

  // ── Contact card ──────────────────────────────────────
  Widget _contactCard(
    BuildContext context, {
    required String emoji,
    required String title,
    required String subtitle,
    required Color color,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(height: 10),
            AppText(
              title,
              isCaption: true,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
            const SizedBox(height: 2),
            AppText(
              subtitle,
              isCaption: true,
              color: Colors.grey.shade500,
            ),
          ],
        ),
      ),
    );
  }

  // ── Quick help expandable tile ─────────────────────────
  Widget _quickHelpTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required List<String> topics,
  }) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: _ExpandableTile(
        icon: icon,
        color: color,
        title: title,
        subtitle: subtitle,
        topics: topics,
      ),
    );
  }

  // ── Hours row ─────────────────────────────────────────
  Widget _hoursRow(BuildContext context, String day, String hours) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(
          day,
          isCaption: true,
          color: Colors.grey.shade600,
          fontWeight: FontWeight.w500,
        ),
        AppText(
          hours,
          isCaption: true,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurface,
        ),
      ],
    );
  }
}

// ── Expandable tile widget ────────────────────────────────────
class _ExpandableTile extends StatefulWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final List<String> topics;

  const _ExpandableTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.topics,
  });

  @override
  State<_ExpandableTile> createState() => _ExpandableTileState();
}

class _ExpandableTileState extends State<_ExpandableTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ExpansionTile(
      onExpansionChanged: (v) => setState(() => _expanded = v),
      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _expanded ? widget.color : widget.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          widget.icon,
          size: 20,
          color: _expanded ? Colors.white : widget.color,
        ),
      ),
      title: AppText(
        widget.title,
        isCaption: true,
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.onSurface,
      ),
      subtitle: AppText(
        widget.subtitle,
        isCaption: true,
        color: Colors.grey.shade500,
      ),
      iconColor: widget.color,
      collapsedIconColor: Colors.grey[400],
      children: [
        Column(
          children: widget.topics.map((topic) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: widget.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppText(
                      topic,
                      isBody: true,
                      color: Colors.grey.shade600,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}