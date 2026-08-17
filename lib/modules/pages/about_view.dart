// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/widgets/appBackButton.dart';

// class AboutView extends StatelessWidget {
//   const AboutView({super.key});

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
//           'About Us',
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
//             // ── HERO ──
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(28),
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 borderRadius: BorderRadius.circular(24),
//               ),
//               child: Column(
//                 children: [
//                   const Text('🛒', style: TextStyle(fontSize: 56)),
//                   const SizedBox(height: 12),
//                   const Text(
//                     'GroceryGhar',
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.w900,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const SizedBox(height: 6),
//                   Text(
//                     'Delivered to your doorstep',
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Colors.white.withOpacity(0.85),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 24),

//             // ── WHO WE ARE ──
//             _card(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _cardTitle('🌿 Who We Are'),
//                   const SizedBox(height: 10),
//                   _body(
//                     'We are a passionate team dedicated to making grocery shopping '
//                     'effortless and affordable. Our app connects you directly to fresh, '
//                     'quality products delivered straight to your door — saving you time '
//                     'and effort every day.',
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),

//             // ── OUR MISSION ──
//             _card(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _cardTitle('🎯 Our Mission'),
//                   const SizedBox(height: 10),
//                   _body(
//                     'To make fresh groceries accessible to everyone — with fair prices, '
//                     'fast delivery, and a seamless shopping experience. We believe '
//                     'convenience and quality should go hand in hand.',
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),

//             // ── WHY CHOOSE US ──
//             _card(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _cardTitle('⭐ Why Choose Us'),
//                   const SizedBox(height: 14),
//                   _feature('🚀', 'Fast Delivery',
//                       'Your order at your door in the shortest time possible'),
//                   _feature('🥦', 'Fresh Products',
//                       'Carefully selected fresh fruits, vegetables and more'),
//                   _feature('💰', 'Best Prices',
//                       'Competitive prices with regular deals and discounts'),
//                   _feature('🔒', 'Secure Payments',
//                       'Your payment and personal data is always safe with us'),
//                   _feature('📱', 'Easy to Use',
//                       'Simple, clean app experience for everyone'),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),

//             // ── CONTACT ──
//             _card(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _cardTitle('📬 Contact Us'),
//                   const SizedBox(height: 14),
//                   _contactRow(Icons.email_outlined, 'groceryghar.team@gmail.com'),
//                   const SizedBox(height: 10),
//                   _contactRow(Icons.phone_outlined, '+92 3331727772'),
//                   const SizedBox(height: 10),
//                   _contactRow(Icons.location_on_outlined, 'Pakistan'),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),

//             // ── VERSION ──
//             Center(
//               child: Text(
//                 'Version 1.0.0 • © 2025 GroceryGhar',
//                 style: TextStyle(fontSize: 12, color: Colors.grey[400]),
//               ),
//             ),
//             const SizedBox(height: 30),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _card({required Widget child}) => Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(18),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(18),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 10,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: child,
//       );

//   Widget _cardTitle(String t) => Text(
//         t,
//         style: const TextStyle(
//           fontSize: 16,
//           fontWeight: FontWeight.w800,
//           color: Color(0xFF1A1A2E),
//         ),
//       );

//   Widget _body(String t) => Text(
//         t,
//         style: TextStyle(
//           fontSize: 13,
//           color: Colors.grey[600],
//           height: 1.6,
//         ),
//       );

//   Widget _feature(String emoji, String title, String subtitle) => Padding(
//         padding: const EdgeInsets.only(bottom: 12),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(emoji, style: const TextStyle(fontSize: 22)),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(title,
//                       style: const TextStyle(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w700,
//                           color: Color(0xFF1A1A2E))),
//                   const SizedBox(height: 2),
//                   Text(subtitle,
//                       style: TextStyle(fontSize: 12, color: Colors.grey[500])),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       );

//   Widget _contactRow(IconData icon, String text) => Row(
//         children: [
//           Icon(icon, size: 18, color: const Color(0xFF4CAF50)),
//           const SizedBox(width: 10),
//           Text(text,
//               style: const TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w500,
//                   color: Color(0xFF1A1A2E))),
//         ],
//       );
// }




import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/appBackButton.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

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
        leading: AppBackButton(),
        title: AppText(
          'about_us'.tr,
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
            // ── HERO ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.success],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  const Text('🛒', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 12),
                  AppText(
                    'app_name'.tr,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 6),
                  AppText(
                    'app_tagline'.tr,
                    isBody: true,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── WHO WE ARE ──
            _card(
              context,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardTitle(context, 'who_we_are_title'.tr),
                  const SizedBox(height: 10),
                  _body(
                    context,
                    'who_we_are_body'.tr,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── OUR MISSION ──
            _card(
              context,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardTitle(context, 'our_mission_title'.tr),
                  const SizedBox(height: 10),
                  _body(
                    context,
                    'our_mission_body'.tr,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── WHY CHOOSE US ──
            _card(
              context,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardTitle(context, 'why_choose_us_title'.tr),
                  const SizedBox(height: 14),
                  _feature(
                    context,
                    '🚀',
                    'fast_delivery_title'.tr,
                    'fast_delivery_sub'.tr,
                  ),
                  _feature(
                    context,
                    '🥦',
                    'fresh_products_title'.tr,
                    'fresh_products_sub'.tr,
                  ),
                  _feature(
                    context,
                    '💰',
                    'best_prices_title'.tr,
                    'best_prices_sub'.tr,
                  ),
                  _feature(
                    context,
                    '🔒',
                    'secure_payments_title'.tr,
                    'secure_payments_sub'.tr,
                  ),
                  _feature(
                    context,
                    '📱',
                    'easy_to_use_title'.tr,
                    'easy_to_use_sub'.tr,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── CONTACT ──
            _card(
              context,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardTitle(context, 'contact_us_title'.tr),
                  const SizedBox(height: 14),
                  _contactRow(
                    context, 
                    Icons.email_outlined, 
                    'groceryghar.team@gmail.com',
                    'email_contact'.tr,
                  ),
                  const SizedBox(height: 10),
                  _contactRow(
                    context, 
                    Icons.phone_outlined, 
                    '+92 3331727772',
                    'phone_contact'.tr,
                  ),
                  const SizedBox(height: 10),
                  _contactRow(
                    context, 
                    Icons.location_on_outlined, 
                    'pakistan_location'.tr,
                    'location_contact'.tr,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── VERSION ──
            Center(
              child: AppText(
                'version_text'.tr,
                isCaption: true,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, {required Widget child}) {
    final theme = Theme.of(context);
    
    return Container(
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
      child: child,
    );
  }

  Widget _cardTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    
    return AppText(
      title,
      isBody: true,
      fontWeight: FontWeight.w800,
      color: theme.colorScheme.onSurface,
    );
  }

  Widget _body(BuildContext context, String text) {
    return AppText(
      text,
      isBody: true,
      color: Colors.grey.shade600,
      height: 1.6,
    );
  }

  Widget _feature(
    BuildContext context,
    String emoji,
    String title,
    String subtitle,
  ) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  title,
                  isCaption: true,
                  fontWeight: FontWeight.w700,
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
        ],
      ),
    );
  }

  Widget _contactRow(BuildContext context, IconData icon, String text, String label) {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: AppText(
            text,
            isBody: true,
            fontWeight: FontWeight.w500,
            color: theme.colorScheme.onSurface,
          ),
        ),
        // Show label as a small badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: AppText(
            label,
            isCaption: true,
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}