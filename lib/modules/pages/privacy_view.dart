// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/widgets/appBackButton.dart';

// class PrivacyView extends StatelessWidget {
//   const PrivacyView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF2F5F0),
//       appBar: AppBar(
//          backgroundColor: Colors.transparent,
//         forceMaterialTransparency: true,
//         elevation: 0,
//         systemOverlayStyle: const SystemUiOverlayStyle(
//           statusBarColor: Colors.transparent,
//           statusBarIconBrightness: Brightness.dark,
//         ),
//         title: const Text('Privacy Policy'),
//         leading: AppBackButton()    ,
//       ),
//       body: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _lastUpdated('July 1, 2026'),
//             const SizedBox(height: 20),
//             _section('1. Information We Collect',
//                 'We collect information you provide directly:\n\n'
//                 '• Name, email address and phone number at registration\n'
//                 '• Delivery address when placing orders\n'
//                 '• Order history and preferences\n'
//                 '• Device information and app usage data\n\n'
//                 'We do not collect sensitive personal information such as financial '
//                 'details — payments are handled by secure third-party processors.'),
//             _section('2. How We Use Your Information',
//                 'We use your information to:\n\n'
//                 '• Process and deliver your orders\n'
//                 '• Send order confirmations and updates\n'
//                 '• Improve our app and services\n'
//                 '• Send promotional offers (only with your consent)\n'
//                 '• Comply with legal obligations'),
//             _section('3. Data Sharing',
//                 'We do not sell your personal data to third parties. We may share '
//                 'your information with:\n\n'
//                 '• Delivery partners (name and address only, for delivery)\n'
//                 '• Payment processors (for secure transactions)\n'
//                 '• Legal authorities (when required by law)'),
//             _section('4. Data Security',
//                 'We implement industry-standard security measures to protect your '
//                 'data including encryption in transit and at rest. However, no '
//                 'method of transmission over the internet is 100% secure. We '
//                 'encourage you to use a strong password and keep it confidential.'),
//             _section('5. Data Retention',
//                 'We retain your personal data as long as your account is active or '
//                 'as needed to provide services. You may request deletion of your '
//                 'account and associated data at any time by contacting us.'),
//             _section('6. Your Rights',
//                 'You have the right to:\n\n'
//                 '• Access the personal data we hold about you\n'
//                 '• Request correction of inaccurate data\n'
//                 '• Request deletion of your data\n'
//                 '• Opt out of marketing communications\n\n'
//                 'To exercise these rights, contact us at groceryghar.team@gmail.com'),
//             _section('7. Cookies & Analytics',
//                 'Our app may use analytics tools to understand usage patterns and '
//                 'improve performance. This data is aggregated and does not identify '
//                 'individual users. You can opt out through your device settings.'),
//             _section('8. Children\'s Privacy',
//                 'Our app is not intended for children under 13. We do not knowingly '
//                 'collect personal information from children. If you believe a child '
//                 'has provided us with their data, please contact us immediately.'),
//             _section('9. Changes to This Policy',
//                 'We may update this Privacy Policy from time to time. We will notify '
//                 'you of significant changes through the app. Your continued use after '
//                 'changes constitutes acceptance of the updated policy.'),
//             _section('10. Contact Us',
//                 'For privacy-related questions or requests:\n\n'
//                 'Email: groceryghar.team@gmail.com\n'
//                 'Phone: +92 3331727772'),
//             const SizedBox(height: 30),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _lastUpdated(String date) => Container(
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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



import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/appBackButton.dart';

class PrivacyView extends StatelessWidget {
  const PrivacyView({super.key});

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
          'privacy_policy_title'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        leading: const AppBackButton(),
        centerTitle: true,
      ),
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
              'privacy_section_1_title'.tr,
              'privacy_section_1_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_2_title'.tr,
              'privacy_section_2_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_3_title'.tr,
              'privacy_section_3_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_4_title'.tr,
              'privacy_section_4_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_5_title'.tr,
              'privacy_section_5_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_6_title'.tr,
              'privacy_section_6_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_7_title'.tr,
              'privacy_section_7_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_8_title'.tr,
              'privacy_section_8_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_9_title'.tr,
              'privacy_section_9_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_10_title'.tr,
              'privacy_section_10_body'.tr,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _lastUpdated(BuildContext context, String date) {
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