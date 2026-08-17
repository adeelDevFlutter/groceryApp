// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/widgets/appBackButton.dart';

// class TermsView extends StatelessWidget {
//   const TermsView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF2F5F0),
//       appBar: _appBar('Terms & Conditions'),
//       body: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _lastUpdated('July 1, 2026'),
//             const SizedBox(height: 20),
//             _section('1. Acceptance of Terms',
//                 'By downloading or using the GroceryGhar app, you agree to be '
//                 'bound by these Terms and Conditions. If you do not agree to these '
//                 'terms, please do not use our app.'),
//             _section('2. Use of the App',
//                 'You must be at least 13 years old to use this app. You agree to '
//                 'provide accurate, current and complete information during registration '
//                 'and to update such information to keep it accurate and complete. '
//                 'You are responsible for maintaining the confidentiality of your account.'),
//             _section('3. Orders & Delivery',
//                 'All orders are subject to product availability. We will notify you '
//                 'if a product is unavailable after you place your order. Delivery times '
//                 'are estimates and may vary based on your location and demand. We are '
//                 'not liable for delays caused by circumstances beyond our control.'),
//             _section('4. Pricing & Payments',
//                 'All prices are displayed in PKR and are subject to change without '
//                 'notice. We reserve the right to refuse or cancel orders if pricing '
//                 'errors occur. Payments are processed securely through our payment '
//                 'partners.'),
//             _section('5. Returns & Refunds',
//                 'If you receive a damaged or incorrect product, please contact us '
//                 'within 24 hours of delivery with photo evidence. Refunds are '
//                 'processed within 3–5 business days. Fresh produce returns are '
//                 'evaluated on a case-by-case basis.'),
//             _section('6. User Conduct',
//                 'You agree not to misuse the app, submit false orders, impersonate '
//                 'others, or engage in any activity that disrupts our service. We '
//                 'reserve the right to suspend or terminate accounts that violate '
//                 'these terms.'),
//             _section('7. Intellectual Property',
//                 'All content in this app including logos, text, graphics and software '
//                 'is the property of GroceryGhar and is protected by applicable '
//                 'intellectual property laws. You may not reproduce or distribute '
//                 'any content without our written permission.'),
//             _section('8. Limitation of Liability',
//                 'GroceryGhar shall not be liable for any indirect, incidental, '
//                 'or consequential damages arising from your use of the app. Our total '
//                 'liability shall not exceed the amount you paid for the order in question.'),
//             _section('9. Changes to Terms',
//                 'We reserve the right to modify these terms at any time. We will '
//                 'notify users of significant changes through the app. Continued use '
//                 'of the app after changes constitutes acceptance of the new terms.'),
//             _section('10. Contact',
//                 'For questions about these Terms, contact us at:\n'
//                 'groceryghar.team@gmail.com'),
//             const SizedBox(height: 30),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _lastUpdated(String date) => Container(
//         padding:
//             const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//         decoration: BoxDecoration(
//           color: const Color(0xFFE8F5E9),
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: Text(
//           'Last updated: $date',
//           style: const TextStyle(
//             fontSize: 12,
//             color: Color(0xFF2E7D32),
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       );

//   Widget _section(String title, String body) => Container(
//         margin: const EdgeInsets.only(bottom: 14),
//         padding: const EdgeInsets.all(16),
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
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(title,
//                 style: const TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w800,
//                   color: Color(0xFF1A1A2E),
//                 )),
//             const SizedBox(height: 8),
//             Text(body,
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: Colors.grey[600],
//                   height: 1.6,
//                 )),
//           ],
//         ),
//       );
// }

// AppBar _appBar(String title) => AppBar(
//       backgroundColor: Colors.transparent,
//       forceMaterialTransparency: true,
//       elevation: 0,
//       systemOverlayStyle: const SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: Brightness.dark,
//       ),
//       leading: AppBackButton(),
//       title: Text(
//         title,
//         style: const TextStyle(
//           fontSize: 18,
//           fontWeight: FontWeight.w800,
//           color: Color(0xFF1A1A2E),
//         ),
//       ),
//       centerTitle: true,
//     );




import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/appBackButton.dart';

class TermsView extends StatelessWidget {
  const TermsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: _appBar(context, 'terms_title'.tr),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _lastUpdated(context, 'last_updated_date'.tr),
            const SizedBox(height: 20),
            _section(
              context, 
              'terms_section_1_title'.tr,
              'terms_section_1_body'.tr,
            ),
            _section(
              context, 
              'terms_section_2_title'.tr,
              'terms_section_2_body'.tr,
            ),
            _section(
              context, 
              'terms_section_3_title'.tr,
              'terms_section_3_body'.tr,
            ),
            _section(
              context, 
              'terms_section_4_title'.tr,
              'terms_section_4_body'.tr,
            ),
            _section(
              context, 
              'terms_section_5_title'.tr,
              'terms_section_5_body'.tr,
            ),
            _section(
              context, 
              'terms_section_6_title'.tr,
              'terms_section_6_body'.tr,
            ),
            _section(
              context, 
              'terms_section_7_title'.tr,
              'terms_section_7_body'.tr,
            ),
            _section(
              context, 
              'terms_section_8_title'.tr,
              'terms_section_8_body'.tr,
            ),
            _section(
              context, 
              'terms_section_9_title'.tr,
              'terms_section_9_body'.tr,
            ),
            _section(
              context, 
              'terms_section_10_title'.tr,
              'terms_section_10_body'.tr,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _lastUpdated(BuildContext context, String date) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: AppText(
        'last_updated'.tr + date,
        isCaption: true,
        color: AppColors.success,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _section(BuildContext context, String title, String body) {
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
          AppText(
            title,
            isBody: true,
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurface,
          ),
          const SizedBox(height: 8),
          AppText(
            body,
            isBody: true,
            color: Colors.grey.shade600,
            height: 1.6,
          ),
        ],
      ),
    );
  }
}

AppBar _appBar(BuildContext context, String title) {
  final theme = Theme.of(context);
  
  return AppBar(
    backgroundColor: Colors.transparent,
    forceMaterialTransparency: true,
    elevation: 0,
    systemOverlayStyle: context.statusBarStyle,
    leading: const AppBackButton(),
    title: AppText(
      title,
      isTitle: true,
      color: theme.colorScheme.onSurface,
    ),
    centerTitle: true,
  );
}