import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/widgets/appBackButton.dart';

class PrivacyView extends StatelessWidget {
  const PrivacyView({super.key});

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
        title: const Text('Privacy Policy'),
        leading: AppBackButton()    ,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _lastUpdated('January 1, 2025'),
            const SizedBox(height: 20),
            _section('1. Information We Collect',
                'We collect information you provide directly:\n\n'
                '• Name, email address and phone number at registration\n'
                '• Delivery address when placing orders\n'
                '• Order history and preferences\n'
                '• Device information and app usage data\n\n'
                'We do not collect sensitive personal information such as financial '
                'details — payments are handled by secure third-party processors.'),
            _section('2. How We Use Your Information',
                'We use your information to:\n\n'
                '• Process and deliver your orders\n'
                '• Send order confirmations and updates\n'
                '• Improve our app and services\n'
                '• Send promotional offers (only with your consent)\n'
                '• Comply with legal obligations'),
            _section('3. Data Sharing',
                'We do not sell your personal data to third parties. We may share '
                'your information with:\n\n'
                '• Delivery partners (name and address only, for delivery)\n'
                '• Payment processors (for secure transactions)\n'
                '• Legal authorities (when required by law)'),
            _section('4. Data Security',
                'We implement industry-standard security measures to protect your '
                'data including encryption in transit and at rest. However, no '
                'method of transmission over the internet is 100% secure. We '
                'encourage you to use a strong password and keep it confidential.'),
            _section('5. Data Retention',
                'We retain your personal data as long as your account is active or '
                'as needed to provide services. You may request deletion of your '
                'account and associated data at any time by contacting us.'),
            _section('6. Your Rights',
                'You have the right to:\n\n'
                '• Access the personal data we hold about you\n'
                '• Request correction of inaccurate data\n'
                '• Request deletion of your data\n'
                '• Opt out of marketing communications\n\n'
                'To exercise these rights, contact us at support@freshgroceries.app'),
            _section('7. Cookies & Analytics',
                'Our app may use analytics tools to understand usage patterns and '
                'improve performance. This data is aggregated and does not identify '
                'individual users. You can opt out through your device settings.'),
            _section('8. Children\'s Privacy',
                'Our app is not intended for children under 13. We do not knowingly '
                'collect personal information from children. If you believe a child '
                'has provided us with their data, please contact us immediately.'),
            _section('9. Changes to This Policy',
                'We may update this Privacy Policy from time to time. We will notify '
                'you of significant changes through the app. Your continued use after '
                'changes constitutes acceptance of the updated policy.'),
            _section('10. Contact Us',
                'For privacy-related questions or requests:\n\n'
                'Email: support@freshgroceries.app\n'
                'Phone: +92 300 0000000'),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _lastUpdated(String date) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          'Last updated: $date',
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF2E7D32),
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  Widget _section(String title, String body) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A2E),
                )),
            const SizedBox(height: 8),
            Text(body,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  height: 1.6,
                )),
          ],
        ),
      );
}