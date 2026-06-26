import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/widgets/appBackButton.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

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
        leading: AppBackButton(),
        title: const Text(
          'About Us',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1A1A2E),
          ),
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
                  colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  const Text('🛒', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 12),
                  const Text(
                    'Fresh Groceries',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Delivered to your doorstep',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── WHO WE ARE ──
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardTitle('🌿 Who We Are'),
                  const SizedBox(height: 10),
                  _body(
                    'We are a passionate team dedicated to making grocery shopping '
                    'effortless and affordable. Our app connects you directly to fresh, '
                    'quality products delivered straight to your door — saving you time '
                    'and effort every day.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── OUR MISSION ──
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardTitle('🎯 Our Mission'),
                  const SizedBox(height: 10),
                  _body(
                    'To make fresh groceries accessible to everyone — with fair prices, '
                    'fast delivery, and a seamless shopping experience. We believe '
                    'convenience and quality should go hand in hand.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── WHY CHOOSE US ──
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardTitle('⭐ Why Choose Us'),
                  const SizedBox(height: 14),
                  _feature('🚀', 'Fast Delivery',
                      'Your order at your door in the shortest time possible'),
                  _feature('🥦', 'Fresh Products',
                      'Carefully selected fresh fruits, vegetables and more'),
                  _feature('💰', 'Best Prices',
                      'Competitive prices with regular deals and discounts'),
                  _feature('🔒', 'Secure Payments',
                      'Your payment and personal data is always safe with us'),
                  _feature('📱', 'Easy to Use',
                      'Simple, clean app experience for everyone'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── CONTACT ──
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardTitle('📬 Contact Us'),
                  const SizedBox(height: 14),
                  _contactRow(Icons.email_outlined, 'support@freshgroceries.app'),
                  const SizedBox(height: 10),
                  _contactRow(Icons.phone_outlined, '+92 300 0000000'),
                  const SizedBox(height: 10),
                  _contactRow(Icons.location_on_outlined, 'Pakistan'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── VERSION ──
            Center(
              child: Text(
                'Version 1.0.0 • © 2025 Fresh Groceries',
                style: TextStyle(fontSize: 12, color: Colors.grey[400]),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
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
        child: child,
      );

  Widget _cardTitle(String t) => Text(
        t,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: Color(0xFF1A1A2E),
        ),
      );

  Widget _body(String t) => Text(
        t,
        style: TextStyle(
          fontSize: 13,
          color: Colors.grey[600],
          height: 1.6,
        ),
      );

  Widget _feature(String emoji, String title, String subtitle) => Padding(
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
                  Text(title,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A2E))),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _contactRow(IconData icon, String text) => Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF4CAF50)),
          const SizedBox(width: 10),
          Text(text,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1A1A2E))),
        ],
      );
}