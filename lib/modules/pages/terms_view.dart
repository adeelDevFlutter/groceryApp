import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/widgets/appBackButton.dart';

class TermsView extends StatelessWidget {
  const TermsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F0),
      appBar: _appBar('Terms & Conditions'),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _lastUpdated('January 1, 2025'),
            const SizedBox(height: 20),
            _section('1. Acceptance of Terms',
                'By downloading or using the Fresh Groceries app, you agree to be '
                'bound by these Terms and Conditions. If you do not agree to these '
                'terms, please do not use our app.'),
            _section('2. Use of the App',
                'You must be at least 13 years old to use this app. You agree to '
                'provide accurate, current and complete information during registration '
                'and to update such information to keep it accurate and complete. '
                'You are responsible for maintaining the confidentiality of your account.'),
            _section('3. Orders & Delivery',
                'All orders are subject to product availability. We will notify you '
                'if a product is unavailable after you place your order. Delivery times '
                'are estimates and may vary based on your location and demand. We are '
                'not liable for delays caused by circumstances beyond our control.'),
            _section('4. Pricing & Payments',
                'All prices are displayed in PKR and are subject to change without '
                'notice. We reserve the right to refuse or cancel orders if pricing '
                'errors occur. Payments are processed securely through our payment '
                'partners.'),
            _section('5. Returns & Refunds',
                'If you receive a damaged or incorrect product, please contact us '
                'within 24 hours of delivery with photo evidence. Refunds are '
                'processed within 3–5 business days. Fresh produce returns are '
                'evaluated on a case-by-case basis.'),
            _section('6. User Conduct',
                'You agree not to misuse the app, submit false orders, impersonate '
                'others, or engage in any activity that disrupts our service. We '
                'reserve the right to suspend or terminate accounts that violate '
                'these terms.'),
            _section('7. Intellectual Property',
                'All content in this app including logos, text, graphics and software '
                'is the property of Fresh Groceries and is protected by applicable '
                'intellectual property laws. You may not reproduce or distribute '
                'any content without our written permission.'),
            _section('8. Limitation of Liability',
                'Fresh Groceries shall not be liable for any indirect, incidental, '
                'or consequential damages arising from your use of the app. Our total '
                'liability shall not exceed the amount you paid for the order in question.'),
            _section('9. Changes to Terms',
                'We reserve the right to modify these terms at any time. We will '
                'notify users of significant changes through the app. Continued use '
                'of the app after changes constitutes acceptance of the new terms.'),
            _section('10. Contact',
                'For questions about these Terms, contact us at:\n'
                'support@freshgroceries.app'),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _lastUpdated(String date) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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

AppBar _appBar(String title) => AppBar(
      backgroundColor: Colors.transparent,
      forceMaterialTransparency: true,
      elevation: 0,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      leading: AppBackButton(),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: Color(0xFF1A1A2E),
        ),
      ),
      centerTitle: true,
    );