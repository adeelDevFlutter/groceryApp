// // lib/modules/onboarding/onboarding_view.dart
// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:grocery_app/core/constants/app_colors.dart';
// import 'package:grocery_app/core/routes/app_routes.dart';
// import 'package:grocery_app/shared/widgets/app_text.dart';

// class OnboardingView extends StatefulWidget {
//   const OnboardingView({super.key});

//   @override
//   State<OnboardingView> createState() => _OnboardingViewState();
// }

// class _OnboardingViewState extends State<OnboardingView>
//     with TickerProviderStateMixin {
//   final PageController _pageController = PageController();
//   int _currentPage = 0;

//   late final AnimationController _fadeCtrl;
//   late final Animation<double> _fadeAnim;
//   late final AnimationController _floatCtrl;
//   late final Animation<double> _floatAnim;
//   late final AnimationController _pulseCtrl;
//   late final Animation<double> _pulseAnim;

//   final List<_OnboardPage> _pages = const [
//     _OnboardPage(
//       illustrationKey: 'doorstep',
//       tag: 'BAHAWALPUR\'S OWN',
//       title: 'Everything You\nNeed, Delivered',
//       subtitle:
//           'Skip the trip to the market. Order fresh groceries from the comfort of your home and get them delivered right to your doorstep — no matter the weather outside.',
//       accent: Color(0xFF2E7D32),
//       accentLight: Color(0xFF4CAF50),
//       bg: Color(0xFFF0FBF1),
//       iconBg: Color(0xFFE8F5E9),
//     ),
//     _OnboardPage(
//       illustrationKey: 'fresh',
//       tag: 'HAND-PICKED QUALITY',
//       title: 'Fresher Than the\nMarket. Really.',
//       subtitle:
//           'We source directly from Bahawalpur\'s local markets every day. Hand-picked vegetables, fruits & dairy — same market price, often better quality than you\'d find yourself.',
//       accent: Color(0xFF1B5E20),
//       accentLight: Color(0xFF43A047),
//       bg: Color(0xFFF1FBF2),
//       iconBg: Color(0xFFDCEDC8),
//     ),
//     _OnboardPage(
//       illustrationKey: 'anytime',
//       tag: 'ALWAYS READY',
//       title: 'One Tap Away,\nAnytime You Need',
//       subtitle:
//           'Nobody home? Unexpected guests? Busy day? Just open the app and order in seconds. We deliver at market rate — and even less on many items. Your kitchen, always stocked.',
//       accent: Color(0xFF004D40),
//       accentLight: Color(0xFF00897B),
//       bg: Color(0xFFEFFAF8),
//       iconBg: Color(0xFFE0F2F1),
//     ),
//   ];

//   @override
//   void initState() {
//     super.initState();
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ));

//     _fadeCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 500));
//     _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
//     _fadeCtrl.forward();

//     _floatCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 2600))
//       ..repeat(reverse: true);
//     _floatAnim = Tween<double>(begin: -9, end: 9).animate(
//         CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

//     _pulseCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 1400))
//       ..repeat(reverse: true);
//     _pulseAnim = Tween<double>(begin: 0.92, end: 1.08).animate(
//         CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
//   }

//   @override
//   void dispose() {
//     _pageController.dispose();
//     _fadeCtrl.dispose();
//     _floatCtrl.dispose();
//     _pulseCtrl.dispose();
//     super.dispose();
//   }

//   void _next() {
//     if (_currentPage < _pages.length - 1) {
//       _pageController.nextPage(
//           duration: const Duration(milliseconds: 520),
//           curve: Curves.easeInOutCubic);
//     } else {
//       _finish();
//     }
//   }

//   void _finish() {
//     GetStorage().write('onboardingSeen', true);
//     Get.offAllNamed(AppRoutes.login);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final size = MediaQuery.of(context).size;
//     final page = _pages[_currentPage];
//     final isDark = theme.brightness == Brightness.dark;

//     // Status bar style based on theme
//     SystemChrome.setSystemUIOverlayStyle(
//       isDark
//           ? const SystemUiOverlayStyle(
//               statusBarColor: Colors.transparent,
//               statusBarIconBrightness: Brightness.light,
//             )
//           : const SystemUiOverlayStyle(
//               statusBarColor: Colors.transparent,
//               statusBarIconBrightness: Brightness.dark,
//             ),
//     );

//     return AnnotatedRegion<SystemUiOverlayStyle>(
//       value: isDark
//           ? const SystemUiOverlayStyle(
//               statusBarColor: Colors.transparent,
//               statusBarIconBrightness: Brightness.light,
//             )
//           : const SystemUiOverlayStyle(
//               statusBarColor: Colors.transparent,
//               statusBarIconBrightness: Brightness.dark,
//             ),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 500),
//         color: isDark ? theme.scaffoldBackgroundColor : page.bg,
//         child: Scaffold(
//           backgroundColor: Colors.transparent,
//           body: Column(
//             children: [
//               // ── Top area with illustration ─────────────
//               Expanded(
//                 flex: 55,
//                 child: Stack(
//                   children: [
//                     // Large accent circle background
//                     Positioned(
//                       top: -size.width * 0.18,
//                       left: -size.width * 0.12,
//                       right: -size.width * 0.12,
//                       child: AnimatedContainer(
//                         duration: const Duration(milliseconds: 600),
//                         height: size.width * 1.12,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           gradient: RadialGradient(
//                             colors: [
//                               page.accentLight.withOpacity(
//                                   isDark ? 0.25 : 0.18),
//                               page.accentLight.withOpacity(
//                                   isDark ? 0.10 : 0.04),
//                               Colors.transparent,
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),

//                     // Top-right small blob
//                     Positioned(
//                       top: 20,
//                       right: -30,
//                       child: AnimatedContainer(
//                         duration: const Duration(milliseconds: 500),
//                         width: 120,
//                         height: 120,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           color: page.accentLight.withOpacity(
//                               isDark ? 0.15 : 0.10),
//                         ),
//                       ),
//                     ),

//                     // Skip button
//                     Positioned(
//                       top: MediaQuery.of(context).padding.top + 10,
//                       right: 20,
//                       child: TextButton(
//                         onPressed: _finish,
//                         style: TextButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 16, vertical: 8),
//                           backgroundColor:
//                               page.accentLight.withOpacity(
//                                   isDark ? 0.20 : 0.10),
//                           shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(20)),
//                         ),
//                         child: AppText(
//                           'Skip',
//                           isCaption: true,
//                           color: page.accent,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                     ),

//                     // Page number
//                     Positioned(
//                       top: MediaQuery.of(context).padding.top + 16,
//                       left: 28,
//                       child: AppText(
//                         '0${_currentPage + 1} / 03',
//                         isCaption: true,
//                         color: page.accent.withOpacity(
//                             isDark ? 0.60 : 0.45),
//                         fontWeight: FontWeight.w700,
//                         style: const TextStyle(letterSpacing: 1.2),
//                       ),
//                     ),

//                     // Floating illustration
//                     Center(
//                       child: Padding(
//                         padding: EdgeInsets.only(
//                             top: MediaQuery.of(context).padding.top + 44),
//                         child: AnimatedBuilder(
//                           animation:
//                               Listenable.merge([_floatAnim, _pulseAnim]),
//                           builder: (_, child) => Transform.translate(
//                             offset: Offset(0, _floatAnim.value),
//                             child: Transform.scale(
//                               scale: _currentPage == 2
//                                   ? _pulseAnim.value
//                                   : 1.0,
//                               child: child,
//                             ),
//                           ),
//                           child: FadeTransition(
//                             opacity: _fadeAnim,
//                             child: SizedBox(
//                               width: size.width * 0.80,
//                               height: size.height * 0.32,
//                               child: CustomPaint(
//                                 painter: _IllustrationPainter(
//                                   key: page.illustrationKey,
//                                   accent: page.accent,
//                                   accentLight: page.accentLight,
//                                   iconBg: page.iconBg,
//                                   isDark: isDark,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               // ── Bottom card ────────────────────────────
//               Expanded(
//                 flex: 45,
//                 child: AnimatedContainer(
//                   duration: const Duration(milliseconds: 500),
//                   decoration: BoxDecoration(
//                     color: isDark ? theme.cardColor : Colors.white,
//                     borderRadius: const BorderRadius.vertical(
//                         top: Radius.circular(36)),
//                     boxShadow: [
//                       BoxShadow(
//                         color: page.accent.withOpacity(
//                             isDark ? 0.15 : 0.08),
//                         blurRadius: 30,
//                         offset: const Offset(0, -8),
//                       ),
//                     ],
//                   ),
//                   child: PageView.builder(
//                     controller: _pageController,
//                     itemCount: _pages.length,
//                     onPageChanged: (i) {
//                       setState(() => _currentPage = i);
//                       _fadeCtrl.forward(from: 0);
//                     },
//                     itemBuilder: (_, i) =>
//                         _buildBottomContent(_pages[i], size, isDark),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildBottomContent(_OnboardPage page, Size size, bool isDark) {
//     final isLast = _currentPage == _pages.length - 1;
//     final theme = Theme.of(context);

//     return FadeTransition(
//       opacity: _fadeAnim,
//       child: Padding(
//         padding: EdgeInsets.fromLTRB(
//             28, 28, 28, MediaQuery.of(context).padding.bottom + 20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Tag
//             Container(
//               padding:
//                   const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
//               decoration: BoxDecoration(
//                 color: page.accentLight.withOpacity(
//                     isDark ? 0.20 : 0.12),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: AppText(
//                 page.tag,
//                 isCaption: true,
//                 fontWeight: FontWeight.w800,
//                 color: page.accent,
//                 style: const TextStyle(letterSpacing: 1.8),
//               ),
//             ),
//             const SizedBox(height: 14),

//             // Title
//             AppText(
//               page.title,
//               isHeading: true,
//               color: theme.colorScheme.onSurface,
//               height: 1.18,
//               style: const TextStyle(letterSpacing: -0.5),
//             ),
//             const SizedBox(height: 12),

//             // Subtitle
//             Expanded(
//               child: AppText(
//                 page.subtitle,
//                 isBody: true,
//                 color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
//                 height: 1.70,
//                 fontWeight: FontWeight.w400,
//               ),
//             ),

//             // Dots + button row
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 // Dots
//                 Row(
//                   children: List.generate(_pages.length, (i) {
//                     final active = i == _currentPage;
//                     return AnimatedContainer(
//                       duration: const Duration(milliseconds: 300),
//                       margin: const EdgeInsets.only(right: 7),
//                       width: active ? 24 : 8,
//                       height: 8,
//                       decoration: BoxDecoration(
//                         color: active
//                             ? page.accentLight
//                             : page.accentLight.withOpacity(
//                                 isDark ? 0.35 : 0.22),
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                     );
//                   }),
//                 ),

//                 // CTA button
//                 GestureDetector(
//                   onTap: _next,
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 400),
//                     height: 52,
//                     width: isLast ? 178 : 52,
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: [page.accent, page.accentLight],
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       ),
//                       borderRadius: BorderRadius.circular(26),
//                       boxShadow: [
//                         BoxShadow(
//                           color: page.accentLight.withOpacity(
//                               isDark ? 0.50 : 0.38),
//                           blurRadius: 16,
//                           offset: const Offset(0, 6),
//                         ),
//                       ],
//                     ),
//                     child: Center(
//                       child: isLast
//                           ? AppText(
//                               'Start Ordering  🛵',
//                               isButton: true,
//                               color: Colors.white,
//                               style: TextStyle(letterSpacing: 0.3),
//                             )
//                           : const Icon(
//                               Icons.arrow_forward_rounded,
//                               color: Colors.white,
//                               size: 22,
//                             ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────
// // ILLUSTRATION PAINTER
// // ─────────────────────────────────────────────────────────
// class _IllustrationPainter extends CustomPainter {
//   final String key;
//   final Color accent;
//   final Color accentLight;
//   final Color iconBg;
//   final bool isDark;

//   _IllustrationPainter({
//     required this.key,
//     required this.accent,
//     required this.accentLight,
//     required this.iconBg,
//     this.isDark = false,
//   });

//   @override
//   void paint(Canvas canvas, Size size) {
//     switch (key) {
//       case 'doorstep':
//         _drawDoorstep(canvas, size);
//         break;
//       case 'fresh':
//         _drawFresh(canvas, size);
//         break;
//       case 'anytime':
//         _drawAnytime(canvas, size);
//         break;
//     }
//   }

//   // ══════════════════════════════════════════════════════
//   // PAGE 1 — Doorstep delivery: house + rider + bag
//   // ══════════════════════════════════════════════════════
//   void _drawDoorstep(Canvas canvas, Size size) {
//     final w = size.width;
//     final h = size.height;
//     final cx = w / 2;
//     final cy = h / 2;

//     // Soft ground
//     canvas.drawOval(
//       Rect.fromCenter(
//           center: Offset(cx, h * 0.90), width: w * 0.80, height: h * 0.10),
//       Paint()..color = accentLight.withOpacity(isDark ? 0.15 : 0.10),
//     );

//     // ── House ──────────────────────────────────────────
//     // Wall
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx - w * 0.22, cy - h * 0.10, w * 0.44, h * 0.48),
//         const Radius.circular(6),
//       ),
//       Paint()..color = isDark ? const Color(0xFF2D2D2D) : const Color(0xFFFFF9C4),
//     );

//     // Roof
//     final roofPath = Path()
//       ..moveTo(cx - w * 0.26, cy - h * 0.10)
//       ..lineTo(cx, cy - h * 0.36)
//       ..lineTo(cx + w * 0.26, cy - h * 0.10)
//       ..close();
//     canvas.drawPath(roofPath, Paint()..color = accent);

//     // Roof ridge line
//     canvas.drawLine(
//       Offset(cx - w * 0.26, cy - h * 0.10),
//       Offset(cx + w * 0.26, cy - h * 0.10),
//       Paint()
//         ..color = accent.withOpacity(isDark ? 0.8 : 0.6)
//         ..strokeWidth = 2,
//     );

//     // Door
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx - w * 0.07, cy + h * 0.10, w * 0.14, h * 0.28),
//         const Radius.circular(5),
//       ),
//       Paint()..color = isDark ? const Color(0xFF424242) : const Color(0xFF6D4C41),
//     );
//     // Door panel
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx - w * 0.05, cy + h * 0.13, w * 0.10, h * 0.11),
//         const Radius.circular(3),
//       ),
//       Paint()..color = isDark ? const Color(0xFF555555) : const Color(0xFF5D4037).withOpacity(0.5),
//     );
//     // Knob
//     canvas.drawCircle(Offset(cx + w * 0.04, cy + h * 0.24),
//         w * 0.016, Paint()..color = const Color(0xFFFFB300));

//     // Windows
//     for (int side = -1; side <= 1; side += 2) {
//       canvas.drawRRect(
//         RRect.fromRectAndRadius(
//           Rect.fromLTWH(cx + side * w * 0.18 - w * 0.06,
//               cy - h * 0.02, w * 0.12, h * 0.12),
//           const Radius.circular(4),
//         ),
//         Paint()..color = accentLight.withOpacity(isDark ? 0.35 : 0.25),
//       );
//       // Cross pane
//       canvas.drawLine(
//         Offset(cx + side * w * 0.18, cy - h * 0.02),
//         Offset(cx + side * w * 0.18, cy + h * 0.10),
//         Paint()
//           ..color = accentLight.withOpacity(isDark ? 0.6 : 0.5)
//           ..strokeWidth = 1.2,
//       );
//       canvas.drawLine(
//         Offset(cx + side * w * 0.18 - w * 0.06, cy + h * 0.04),
//         Offset(cx + side * w * 0.18 + w * 0.06, cy + h * 0.04),
//         Paint()
//           ..color = accentLight.withOpacity(isDark ? 0.6 : 0.5)
//           ..strokeWidth = 1.2,
//       );
//     }

//     // ── Rider on scooter (right side, approaching) ─────
//     // Scooter body
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx + w * 0.22, cy + h * 0.24, w * 0.26, h * 0.14),
//         const Radius.circular(10),
//       ),
//       Paint()..color = const Color(0xFFFFB300),
//     );
//     // Front fork
//     canvas.drawLine(
//       Offset(cx + w * 0.44, cy + h * 0.24),
//       Offset(cx + w * 0.46, cy + h * 0.38),
//       Paint()
//         ..color = const Color(0xFF757575)
//         ..strokeWidth = w * 0.022
//         ..strokeCap = StrokeCap.round,
//     );
//     // Handlebar
//     canvas.drawLine(
//       Offset(cx + w * 0.34, cy + h * 0.20),
//       Offset(cx + w * 0.44, cy + h * 0.20),
//       Paint()
//         ..color = const Color(0xFF424242)
//         ..strokeWidth = w * 0.020
//         ..strokeCap = StrokeCap.round,
//     );
//     // Wheels
//     for (final wx in [cx + w * 0.26, cx + w * 0.46]) {
//       canvas.drawCircle(Offset(wx, cy + h * 0.42), w * 0.072,
//           Paint()..color = const Color(0xFF424242));
//       canvas.drawCircle(Offset(wx, cy + h * 0.42), w * 0.044,
//           Paint()..color = const Color(0xFF90A4AE));
//       canvas.drawCircle(Offset(wx, cy + h * 0.42), w * 0.016,
//           Paint()..color = const Color(0xFF424242));
//     }
//     // Seat
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx + w * 0.28, cy + h * 0.18, w * 0.12, h * 0.04),
//         const Radius.circular(4),
//       ),
//       Paint()..color = accentLight,
//     );
//     // Rider torso
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx + w * 0.28, cy + h * 0.04, w * 0.10, h * 0.16),
//         const Radius.circular(6),
//       ),
//       Paint()..color = const Color(0xFFE53935),
//     );
//     // Head
//     canvas.drawCircle(Offset(cx + w * 0.34, cy + h * 0.00),
//         w * 0.062, Paint()..color = const Color(0xFFFFCC80));
//     // Helmet
//     final helmetPath = Path()
//       ..moveTo(cx + w * 0.28, cy - h * 0.01)
//       ..quadraticBezierTo(
//           cx + w * 0.34, cy - h * 0.10, cx + w * 0.40, cy - h * 0.01)
//       ..close();
//     canvas.drawPath(helmetPath, Paint()..color = const Color(0xFF212121));
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx + w * 0.26, cy - h * 0.02, w * 0.16, h * 0.02),
//         const Radius.circular(2),
//       ),
//       Paint()..color = const Color(0xFFE53935),
//     );
//     // Eye
//     canvas.drawCircle(Offset(cx + w * 0.38, cy + h * 0.00),
//         w * 0.013, Paint()..color = const Color(0xFF424242));

//     // ── Delivery bag at door ───────────────────────────
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx - w * 0.40, cy + h * 0.22, w * 0.16, h * 0.16),
//         const Radius.circular(6),
//       ),
//       Paint()..color = const Color(0xFFFFCA28),
//     );
//     // X on bag
//     final xp = Paint()
//       ..color = const Color(0xFFFF8F00)
//       ..strokeWidth = 1.5
//       ..style = PaintingStyle.stroke;
//     canvas.drawLine(Offset(cx - w * 0.40, cy + h * 0.22),
//         Offset(cx - w * 0.24, cy + h * 0.38), xp);
//     canvas.drawLine(Offset(cx - w * 0.24, cy + h * 0.22),
//         Offset(cx - w * 0.40, cy + h * 0.38), xp);

//     // Location pin above house
//     canvas.drawCircle(Offset(cx, cy - h * 0.44), w * 0.052,
//         Paint()..color = const Color(0xFFE53935));
//     canvas.drawCircle(Offset(cx, cy - h * 0.44), w * 0.028,
//         Paint()..color = Colors.white);
//     final pinPath = Path()
//       ..moveTo(cx - w * 0.052, cy - h * 0.44)
//       ..quadraticBezierTo(cx, cy - h * 0.30, cx + w * 0.052, cy - h * 0.44);
//     canvas.drawPath(pinPath, Paint()..color = const Color(0xFFE53935));

//     _sparkle(canvas, Offset(cx - w * 0.42, cy - h * 0.18),
//         w * 0.016, accentLight.withOpacity(isDark ? 0.7 : 0.5));
//     _sparkle(canvas, Offset(cx + w * 0.44, cy - h * 0.24),
//         w * 0.013, accentLight.withOpacity(isDark ? 0.6 : 0.4));
//   }

//   // ══════════════════════════════════════════════════════
//   // PAGE 2 — Fresh quality: market crate overflowing
//   // ══════════════════════════════════════════════════════
//   void _drawFresh(Canvas canvas, Size size) {
//     final w = size.width;
//     final h = size.height;
//     final cx = w / 2;
//     final cy = h / 2;

//     // Ground shadow
//     canvas.drawOval(
//       Rect.fromCenter(
//           center: Offset(cx, h * 0.90), width: w * 0.72, height: h * 0.08),
//       Paint()..color = accentLight.withOpacity(isDark ? 0.15 : 0.10),
//     );

//     // Crate body
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx - w * 0.28, cy + h * 0.08, w * 0.56, h * 0.26),
//         const Radius.circular(8),
//       ),
//       Paint()..color = isDark ? const Color(0xFFB8860B) : const Color(0xFFFFB300),
//     );
//     // Crate rim
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx - w * 0.30, cy + h * 0.06, w * 0.60, h * 0.06),
//         const Radius.circular(5),
//       ),
//       Paint()..color = isDark ? const Color(0xFFD4A017) : const Color(0xFFFF8F00),
//     );
//     // Crate slats
//     final slatP = Paint()
//       ..color = isDark ? const Color(0xFF8B6914) : const Color(0xFFFF6F00)
//       ..strokeWidth = 1.8;
//     for (int i = 1; i < 4; i++) {
//       canvas.drawLine(
//         Offset(cx - w * 0.28 + i * w * 0.14, cy + h * 0.12),
//         Offset(cx - w * 0.28 + i * w * 0.14, cy + h * 0.34),
//         slatP,
//       );
//     }
//     canvas.drawLine(
//       Offset(cx - w * 0.28, cy + h * 0.22),
//       Offset(cx + w * 0.28, cy + h * 0.22),
//       slatP,
//     );

//     // ── Produce overflowing from crate ─────────────────

//     // Tomato back-left
//     canvas.drawCircle(Offset(cx - w * 0.18, cy - h * 0.02),
//         w * 0.08, Paint()..color = const Color(0xFFE53935));
//     _stem(canvas, Offset(cx - w * 0.18, cy - h * 0.10), accentLight, w);

//     // Green pepper back-right
//     final pepperPath = Path()
//       ..moveTo(cx + w * 0.14, cy - h * 0.06)
//       ..quadraticBezierTo(cx + w * 0.24, cy - h * 0.12,
//           cx + w * 0.22, cy + h * 0.04)
//       ..quadraticBezierTo(cx + w * 0.18, cy + h * 0.10,
//           cx + w * 0.10, cy + h * 0.06)
//       ..quadraticBezierTo(cx + w * 0.06, cy - h * 0.02,
//           cx + w * 0.14, cy - h * 0.06)
//       ..close();
//     canvas.drawPath(pepperPath, Paint()..color = const Color(0xFF66BB6A));
//     _stem(canvas, Offset(cx + w * 0.16, cy - h * 0.12), accent, w);

//     // Orange (centre front big)
//     canvas.drawCircle(Offset(cx, cy - h * 0.04),
//         w * 0.10, Paint()..color = const Color(0xFFFF6D00));
//     // Orange texture lines
//     for (int i = 0; i < 4; i++) {
//       final a = i * pi / 4;
//       canvas.drawLine(
//         Offset(cx, cy - h * 0.04),
//         Offset(cx + cos(a) * w * 0.10, cy - h * 0.04 + sin(a) * w * 0.10),
//         Paint()
//           ..color = const Color(0xFFE65100).withOpacity(isDark ? 0.6 : 0.4)
//           ..strokeWidth = 1,
//       );
//     }
//     _stem(canvas, Offset(cx, cy - h * 0.14), const Color(0xFF388E3C), w);

//     // Purple eggplant right
//     final eggPath = Path()
//       ..moveTo(cx + w * 0.06, cy + h * 0.04)
//       ..quadraticBezierTo(cx + w * 0.16, cy - h * 0.04,
//           cx + w * 0.14, cy + h * 0.08)
//       ..quadraticBezierTo(cx + w * 0.08, cy + h * 0.14,
//           cx + w * 0.02, cy + h * 0.10)
//       ..quadraticBezierTo(cx - w * 0.02, cy + h * 0.04,
//           cx + w * 0.06, cy + h * 0.04)
//       ..close();
//     canvas.drawPath(eggPath, Paint()..color = const Color(0xFF7B1FA2));
//     _stem(canvas, Offset(cx + w * 0.09, cy - h * 0.02),
//         const Color(0xFF43A047), w);

//     // Carrot left
//     final carrotPath = Path()
//       ..moveTo(cx - w * 0.10, cy + h * 0.02)
//       ..lineTo(cx - w * 0.22, cy + h * 0.14)
//       ..lineTo(cx - w * 0.18, cy + h * 0.14)
//       ..close();
//     canvas.drawPath(carrotPath, Paint()..color = const Color(0xFFFF6D00));
//     for (int i = 0; i < 3; i++) {
//       canvas.drawLine(
//         Offset(cx - w * 0.10, cy + h * 0.02),
//         Offset(cx - w * 0.08 + i * w * 0.04, cy - h * 0.10),
//         Paint()
//           ..color = const Color(0xFF43A047)
//           ..strokeWidth = 2
//           ..strokeCap = StrokeCap.round,
//       );
//     }

//     // Quality badge
//     canvas.drawCircle(
//         Offset(cx + w * 0.34, cy - h * 0.22), w * 0.12, Paint()..color = accent);
//     canvas.drawCircle(
//         Offset(cx + w * 0.34, cy - h * 0.22), w * 0.10,
//         Paint()
//           ..color = Colors.white
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 1.5);
//     final tickP = Paint()
//       ..color = Colors.white
//       ..strokeWidth = 2.5
//       ..strokeCap = StrokeCap.round
//       ..style = PaintingStyle.stroke;
//     canvas.drawLine(
//       Offset(cx + w * 0.28, cy - h * 0.22),
//       Offset(cx + w * 0.32, cy - h * 0.18),
//       tickP,
//     );
//     canvas.drawLine(
//       Offset(cx + w * 0.32, cy - h * 0.18),
//       Offset(cx + w * 0.40, cy - h * 0.28),
//       tickP,
//     );

//     _sparkle(canvas, Offset(cx - w * 0.38, cy - h * 0.20),
//         w * 0.016, accentLight.withOpacity(isDark ? 0.7 : 0.5));
//     _sparkle(canvas, Offset(cx - w * 0.36, cy + h * 0.12),
//         w * 0.012, accentLight.withOpacity(isDark ? 0.5 : 0.35));
//     _sparkle(canvas, Offset(cx + w * 0.38, cy + h * 0.06),
//         w * 0.013, accentLight.withOpacity(isDark ? 0.5 : 0.30));
//   }

//   // ══════════════════════════════════════════════════════
//   // PAGE 3 — Anytime: phone + one tap + clock + always on
//   // ══════════════════════════════════════════════════════
//   void _drawAnytime(Canvas canvas, Size size) {
//     final w = size.width;
//     final h = size.height;
//     final cx = w / 2;
//     final cy = h / 2;

//     // Glow behind phone
//     canvas.drawCircle(
//       Offset(cx, cy),
//       w * 0.38,
//       Paint()
//         ..color = accentLight.withOpacity(isDark ? 0.20 : 0.12)
//         ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
//     );

//     // ── Phone ──────────────────────────────────────────
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx - w * 0.18, cy - h * 0.36, w * 0.36, h * 0.64),
//         const Radius.circular(22),
//       ),
//       Paint()..color = const Color(0xFF1A1A2E),
//     );
//     // Screen
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx - w * 0.15, cy - h * 0.32, w * 0.30, h * 0.56),
//         const Radius.circular(14),
//       ),
//       Paint()..color = isDark ? const Color(0xFF2D2D2D) : iconBg,
//     );
//     // Status bar
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx - w * 0.15, cy - h * 0.32, w * 0.30, h * 0.07),
//         const Radius.circular(14),
//       ),
//       Paint()..color = accent,
//     );
//     // App logo on header
//     canvas.drawCircle(Offset(cx, cy - h * 0.29), w * 0.025,
//         Paint()..color = Colors.white.withOpacity(0.9));

//     // ── Order card on screen ───────────────────────────
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx - w * 0.12, cy - h * 0.22, w * 0.24, h * 0.18),
//         const Radius.circular(10),
//       ),
//       Paint()..color = isDark ? const Color(0xFF3D3D3D) : Colors.white,
//     );
//     // Product image placeholder (green)
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx - w * 0.10, cy - h * 0.20, w * 0.08, h * 0.10),
//         const Radius.circular(6),
//       ),
//       Paint()..color = accentLight.withOpacity(isDark ? 0.35 : 0.25),
//     );
//     // Veg icon
//     canvas.drawCircle(Offset(cx - w * 0.06, cy - h * 0.15),
//         w * 0.025, Paint()..color = const Color(0xFF66BB6A));
//     // Text lines
//     for (int i = 0; i < 2; i++) {
//       canvas.drawRRect(
//         RRect.fromRectAndRadius(
//           Rect.fromLTWH(cx + w * 0.00, cy - h * 0.20 + i * h * 0.06,
//               w * 0.10, h * 0.022),
//           const Radius.circular(3),
//         ),
//         Paint()..color = (i == 0 
//             ? Colors.white.withOpacity(0.20) 
//             : Colors.white.withOpacity(0.10)),
//       );
//     }

//     // ── Big green ORDER button on screen ──────────────
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx - w * 0.12, cy, w * 0.24, h * 0.08),
//         const Radius.circular(10),
//       ),
//       Paint()
//         ..shader = LinearGradient(
//           colors: [accent, accentLight],
//         ).createShader(Rect.fromLTWH(cx - w * 0.12, cy, w * 0.24, h * 0.08)),
//     );
//     // Checkmark on button
//     final ckP = Paint()
//       ..color = Colors.white
//       ..strokeWidth = 2.5
//       ..strokeCap = StrokeCap.round
//       ..style = PaintingStyle.stroke;
//     canvas.drawLine(
//       Offset(cx - w * 0.04, cy + h * 0.04),
//       Offset(cx, cy + h * 0.07),
//       ckP,
//     );
//     canvas.drawLine(
//       Offset(cx, cy + h * 0.07),
//       Offset(cx + w * 0.06, cy + h * 0.01),
//       ckP,
//     );

//     // ── Clock (top-left of phone) ──────────────────────
//     canvas.drawCircle(Offset(cx - w * 0.32, cy - h * 0.18),
//         w * 0.10, Paint()..color = isDark ? const Color(0xFF2D2D2D) : Colors.white);
//     canvas.drawCircle(
//       Offset(cx - w * 0.32, cy - h * 0.18),
//       w * 0.10,
//       Paint()
//         ..color = accentLight.withOpacity(isDark ? 0.8 : 0.6)
//         ..strokeWidth = 1.5
//         ..style = PaintingStyle.stroke,
//     );
//     // Clock hands
//     canvas.drawLine(
//       Offset(cx - w * 0.32, cy - h * 0.18),
//       Offset(cx - w * 0.32, cy - h * 0.26),
//       Paint()
//         ..color = accent
//         ..strokeWidth = 2
//         ..strokeCap = StrokeCap.round,
//     );
//     canvas.drawLine(
//       Offset(cx - w * 0.32, cy - h * 0.18),
//       Offset(cx - w * 0.24, cy - h * 0.16),
//       Paint()
//         ..color = accentLight
//         ..strokeWidth = 2
//         ..strokeCap = StrokeCap.round,
//     );

//     // ── Bag (bottom-right) ─────────────────────────────
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(cx + w * 0.24, cy + h * 0.10, w * 0.18, h * 0.18),
//         const Radius.circular(8),
//       ),
//       Paint()..color = const Color(0xFFFFCA28),
//     );
//     final bxP = Paint()
//       ..color = const Color(0xFFFF8F00)
//       ..strokeWidth = 1.5
//       ..style = PaintingStyle.stroke;
//     canvas.drawLine(
//       Offset(cx + w * 0.24, cy + h * 0.10),
//       Offset(cx + w * 0.42, cy + h * 0.28),
//       bxP,
//     );
//     canvas.drawLine(
//       Offset(cx + w * 0.42, cy + h * 0.10),
//       Offset(cx + w * 0.24, cy + h * 0.28),
//       bxP,
//     );

//     // Finger tap ripple (bottom of phone)
//     for (int i = 1; i <= 3; i++) {
//       canvas.drawCircle(
//         Offset(cx, cy + h * 0.28),
//         w * 0.04 * i,
//         Paint()
//           ..color = accentLight.withOpacity(isDark ? 0.25 / i : 0.15 / i)
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 1.5,
//       );
//     }
//     canvas.drawCircle(Offset(cx, cy + h * 0.28), w * 0.030,
//         Paint()..color = accentLight.withOpacity(isDark ? 0.85 : 0.70));

//     _sparkle(canvas, Offset(cx - w * 0.42, cy + h * 0.06),
//         w * 0.016, accentLight.withOpacity(isDark ? 0.65 : 0.45));
//     _sparkle(canvas, Offset(cx + w * 0.40, cy - h * 0.26),
//         w * 0.014, accentLight.withOpacity(isDark ? 0.55 : 0.35));
//     _sparkle(canvas, Offset(cx - w * 0.20, cy + h * 0.34),
//         w * 0.012, accentLight.withOpacity(isDark ? 0.50 : 0.30));
//   }

//   void _stem(Canvas canvas, Offset pos, Color color, double w) {
//     canvas.drawLine(
//       pos,
//       Offset(pos.dx, pos.dy - w * 0.06),
//       Paint()
//         ..color = color
//         ..strokeWidth = 2.2
//         ..strokeCap = StrokeCap.round,
//     );
//   }

//   void _sparkle(Canvas canvas, Offset center, double r, Color color) {
//     final paint = Paint()..color = color;
//     final path = Path();
//     for (int i = 0; i < 4; i++) {
//       final outerAngle = i * pi / 2 - pi / 4;
//       final innerAngle = outerAngle + pi / 4;
//       final outer = Offset(center.dx + r * cos(outerAngle),
//           center.dy + r * sin(outerAngle));
//       final inner = Offset(center.dx + r * 0.35 * cos(innerAngle),
//           center.dy + r * 0.35 * sin(innerAngle));
//       if (i == 0) path.moveTo(outer.dx, outer.dy);
//       else path.lineTo(outer.dx, outer.dy);
//       path.lineTo(inner.dx, inner.dy);
//     }
//     path.close();
//     canvas.drawPath(path, paint);
//   }

//   @override
//   bool shouldRepaint(covariant _IllustrationPainter old) =>
//       old.key != key || old.accent != accent || old.isDark != isDark;
// }

// // ── Data model ────────────────────────────────────────────
// class _OnboardPage {
//   final String illustrationKey;
//   final String tag;
//   final String title;
//   final String subtitle;
//   final Color accent;
//   final Color accentLight;
//   final Color bg;
//   final Color iconBg;

//   const _OnboardPage({
//     required this.illustrationKey,
//     required this.tag,
//     required this.title,
//     required this.subtitle,
//     required this.accent,
//     required this.accentLight,
//     required this.bg,
//     required this.iconBg,
//   });
// }


import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;
  late final AnimationController _floatCtrl;
  late final Animation<double> _floatAnim;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  // Get onboarding pages from translations
  List<_OnboardPage> get _pages => [
    _OnboardPage(
      illustrationKey: 'doorstep',
      tag: 'onboarding_tag_1'.tr,
      title: 'onboarding_title_1'.tr,
      subtitle: 'onboarding_subtitle_1'.tr,
      accent: const Color(0xFF2E7D32),
      accentLight: const Color(0xFF4CAF50),
      bg: const Color(0xFFF0FBF1),
      iconBg: const Color(0xFFE8F5E9),
    ),
    _OnboardPage(
      illustrationKey: 'fresh',
      tag: 'onboarding_tag_2'.tr,
      title: 'onboarding_title_2'.tr,
      subtitle: 'onboarding_subtitle_2'.tr,
      accent: const Color(0xFF1B5E20),
      accentLight: const Color(0xFF43A047),
      bg: const Color(0xFFF1FBF2),
      iconBg: const Color(0xFFDCEDC8),
    ),
    _OnboardPage(
      illustrationKey: 'anytime',
      tag: 'onboarding_tag_3'.tr,
      title: 'onboarding_title_3'.tr,
      subtitle: 'onboarding_subtitle_3'.tr,
      accent: const Color(0xFF004D40),
      accentLight: const Color(0xFF00897B),
      bg: const Color(0xFFEFFAF8),
      iconBg: const Color(0xFFE0F2F1),
    ),
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));

    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();

    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2600))
      ..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: -9, end: 9).animate(
        CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.92, end: 1.08).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeCtrl.dispose();
    _floatCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeInOutCubic);
    } else {
      _finish();
    }
  }

  void _finish() {
    GetStorage().write('onboardingSeen', true);
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final pages = _pages;
    final page = pages[_currentPage];
    final isDark = theme.brightness == Brightness.dark;

    // Status bar style based on theme
    SystemChrome.setSystemUIOverlayStyle(
      isDark
          ? const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
            )
          : const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark,
            ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark
          ? const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
            )
          : const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark,
            ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        color: isDark ? theme.scaffoldBackgroundColor : page.bg,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(
            children: [
              // ── Top area with illustration ─────────────
              Expanded(
                flex: 55,
                child: Stack(
                  children: [
                    // Large accent circle background
                    Positioned(
                      top: -size.width * 0.18,
                      left: -size.width * 0.12,
                      right: -size.width * 0.12,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        height: size.width * 1.12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              page.accentLight.withValues(
                                  alpha: isDark ? 0.25 : 0.18),
                              page.accentLight.withValues(
                                  alpha: isDark ? 0.10 : 0.04),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Top-right small blob
                    Positioned(
                      top: 20,
                      right: -30,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: page.accentLight.withValues(
                              alpha: isDark ? 0.15 : 0.10),
                        ),
                      ),
                    ),

                    // Skip button
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 10,
                      right: 20,
                      child: TextButton(
                        onPressed: _finish,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          backgroundColor:
                              page.accentLight.withValues(
                                  alpha: isDark ? 0.20 : 0.10),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                        ),
                        child: AppText(
                          'skip'.tr,
                          isCaption: true,
                          color: page.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    // Page number
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 16,
                      left: 28,
                      child: AppText(
                        '0${_currentPage + 1} / 03',
                        isCaption: true,
                        color: page.accent.withValues(
                            alpha: isDark ? 0.60 : 0.45),
                        fontWeight: FontWeight.w700,
                        style: const TextStyle(letterSpacing: 1.2),
                      ),
                    ),

                    // Floating illustration
                    Center(
                      child: Padding(
                        padding: EdgeInsets.only(
                            top: MediaQuery.of(context).padding.top + 44),
                        child: AnimatedBuilder(
                          animation:
                              Listenable.merge([_floatAnim, _pulseAnim]),
                          builder: (_, child) => Transform.translate(
                            offset: Offset(0, _floatAnim.value),
                            child: Transform.scale(
                              scale: _currentPage == 2
                                  ? _pulseAnim.value
                                  : 1.0,
                              child: child,
                            ),
                          ),
                          child: FadeTransition(
                            opacity: _fadeAnim,
                            child: SizedBox(
                              width: size.width * 0.80,
                              height: size.height * 0.32,
                              child: CustomPaint(
                                painter: _IllustrationPainter(
                                  key: page.illustrationKey,
                                  accent: page.accent,
                                  accentLight: page.accentLight,
                                  iconBg: page.iconBg,
                                  isDark: isDark,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Bottom card ────────────────────────────
              Expanded(
                flex: 45,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  decoration: BoxDecoration(
                    color: isDark ? theme.cardColor : Colors.white,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(36)),
                    boxShadow: [
                      BoxShadow(
                        color: page.accent.withValues(
                            alpha: isDark ? 0.15 : 0.08),
                        blurRadius: 30,
                        offset: const Offset(0, -8),
                      ),
                    ],
                  ),
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: pages.length,
                    onPageChanged: (i) {
                      setState(() => _currentPage = i);
                      _fadeCtrl.forward(from: 0);
                    },
                    itemBuilder: (_, i) =>
                        _buildBottomContent(pages[i], size, isDark),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomContent(_OnboardPage page, Size size, bool isDark) {
    final isLast = _currentPage == _pages.length - 1;
    final theme = Theme.of(context);

    return FadeTransition(
      opacity: _fadeAnim,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            28, 28, 28, MediaQuery.of(context).padding.bottom + 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tag
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: page.accentLight.withValues(
                    alpha: isDark ? 0.20 : 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: AppText(
                page.tag,
                isCaption: true,
                fontWeight: FontWeight.w800,
                color: page.accent,
                style: const TextStyle(letterSpacing: 1.8),
              ),
            ),
            const SizedBox(height: 14),

            // Title
            AppText(
              page.title,
              isHeading: true,
              color: theme.colorScheme.onSurface,
              height: 1.18,
              style: const TextStyle(letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),

            // Subtitle
            Expanded(
              child: AppText(
                page.subtitle,
                isBody: true,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                height: 1.70,
                fontWeight: FontWeight.w400,
              ),
            ),

            // Dots + button row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Dots
                Row(
                  children: List.generate(_pages.length, (i) {
                    final active = i == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 7),
                      width: active ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active
                            ? page.accentLight
                            : page.accentLight.withValues(
                                alpha: isDark ? 0.35 : 0.22),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),

                // CTA button
                GestureDetector(
                  onTap: _next,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    height: 52,
                    width: isLast ? 178 : 52,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [page.accent, page.accentLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: page.accentLight.withValues(
                              alpha: isDark ? 0.50 : 0.38),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Center(
                      child: isLast
                          ? AppText(
                              'start_ordering'.tr,
                              isButton: true,
                              color: Colors.white,
                              style: const TextStyle(letterSpacing: 0.3),
                            )
                          : const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// ILLUSTRATION PAINTER (unchanged - no text needed)
// ─────────────────────────────────────────────────────────
class _IllustrationPainter extends CustomPainter {
  final String key;
  final Color accent;
  final Color accentLight;
  final Color iconBg;
  final bool isDark;

  _IllustrationPainter({
    required this.key,
    required this.accent,
    required this.accentLight,
    required this.iconBg,
    this.isDark = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (key) {
      case 'doorstep':
        _drawDoorstep(canvas, size);
        break;
      case 'fresh':
        _drawFresh(canvas, size);
        break;
      case 'anytime':
        _drawAnytime(canvas, size);
        break;
    }
  }

  // ══════════════════════════════════════════════════════
  // PAGE 1 — Doorstep delivery: house + rider + bag
  // ══════════════════════════════════════════════════════
  void _drawDoorstep(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // Soft ground
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(cx, h * 0.90), width: w * 0.80, height: h * 0.10),
      Paint()..color = accentLight.withValues(alpha: isDark ? 0.15 : 0.10),
    );

    // ── House ──────────────────────────────────────────
    // Wall
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.22, cy - h * 0.10, w * 0.44, h * 0.48),
        const Radius.circular(6),
      ),
      Paint()..color = isDark ? const Color(0xFF2D2D2D) : const Color(0xFFFFF9C4),
    );

    // Roof
    final roofPath = Path()
      ..moveTo(cx - w * 0.26, cy - h * 0.10)
      ..lineTo(cx, cy - h * 0.36)
      ..lineTo(cx + w * 0.26, cy - h * 0.10)
      ..close();
    canvas.drawPath(roofPath, Paint()..color = accent);

    // Roof ridge line
    canvas.drawLine(
      Offset(cx - w * 0.26, cy - h * 0.10),
      Offset(cx + w * 0.26, cy - h * 0.10),
      Paint()
        ..color = accent.withValues(alpha: isDark ? 0.8 : 0.6)
        ..strokeWidth = 2,
    );

    // Door
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.07, cy + h * 0.10, w * 0.14, h * 0.28),
        const Radius.circular(5),
      ),
      Paint()..color = isDark ? const Color(0xFF424242) : const Color(0xFF6D4C41),
    );
    // Door panel
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.05, cy + h * 0.13, w * 0.10, h * 0.11),
        const Radius.circular(3),
      ),
      Paint()..color = isDark ? const Color(0xFF555555) : const Color(0xFF5D4037).withValues(alpha: 0.5),
    );
    // Knob
    canvas.drawCircle(Offset(cx + w * 0.04, cy + h * 0.24),
        w * 0.016, Paint()..color = const Color(0xFFFFB300));

    // Windows
    for (int side = -1; side <= 1; side += 2) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx + side * w * 0.18 - w * 0.06,
              cy - h * 0.02, w * 0.12, h * 0.12),
          const Radius.circular(4),
        ),
        Paint()..color = accentLight.withValues(alpha: isDark ? 0.35 : 0.25),
      );
      // Cross pane
      canvas.drawLine(
        Offset(cx + side * w * 0.18, cy - h * 0.02),
        Offset(cx + side * w * 0.18, cy + h * 0.10),
        Paint()
          ..color = accentLight.withValues(alpha: isDark ? 0.6 : 0.5)
          ..strokeWidth = 1.2,
      );
      canvas.drawLine(
        Offset(cx + side * w * 0.18 - w * 0.06, cy + h * 0.04),
        Offset(cx + side * w * 0.18 + w * 0.06, cy + h * 0.04),
        Paint()
          ..color = accentLight.withValues(alpha: isDark ? 0.6 : 0.5)
          ..strokeWidth = 1.2,
      );
    }

    // ── Rider on scooter (right side, approaching) ─────
    // Scooter body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + w * 0.22, cy + h * 0.24, w * 0.26, h * 0.14),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFFFFB300),
    );
    // Front fork
    canvas.drawLine(
      Offset(cx + w * 0.44, cy + h * 0.24),
      Offset(cx + w * 0.46, cy + h * 0.38),
      Paint()
        ..color = const Color(0xFF757575)
        ..strokeWidth = w * 0.022
        ..strokeCap = StrokeCap.round,
    );
    // Handlebar
    canvas.drawLine(
      Offset(cx + w * 0.34, cy + h * 0.20),
      Offset(cx + w * 0.44, cy + h * 0.20),
      Paint()
        ..color = const Color(0xFF424242)
        ..strokeWidth = w * 0.020
        ..strokeCap = StrokeCap.round,
    );
    // Wheels
    for (final wx in [cx + w * 0.26, cx + w * 0.46]) {
      canvas.drawCircle(Offset(wx, cy + h * 0.42), w * 0.072,
          Paint()..color = const Color(0xFF424242));
      canvas.drawCircle(Offset(wx, cy + h * 0.42), w * 0.044,
          Paint()..color = const Color(0xFF90A4AE));
      canvas.drawCircle(Offset(wx, cy + h * 0.42), w * 0.016,
          Paint()..color = const Color(0xFF424242));
    }
    // Seat
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + w * 0.28, cy + h * 0.18, w * 0.12, h * 0.04),
        const Radius.circular(4),
      ),
      Paint()..color = accentLight,
    );
    // Rider torso
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + w * 0.28, cy + h * 0.04, w * 0.10, h * 0.16),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFE53935),
    );
    // Head
    canvas.drawCircle(Offset(cx + w * 0.34, cy + h * 0.00),
        w * 0.062, Paint()..color = const Color(0xFFFFCC80));
    // Helmet
    final helmetPath = Path()
      ..moveTo(cx + w * 0.28, cy - h * 0.01)
      ..quadraticBezierTo(
          cx + w * 0.34, cy - h * 0.10, cx + w * 0.40, cy - h * 0.01)
      ..close();
    canvas.drawPath(helmetPath, Paint()..color = const Color(0xFF212121));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + w * 0.26, cy - h * 0.02, w * 0.16, h * 0.02),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFE53935),
    );
    // Eye
    canvas.drawCircle(Offset(cx + w * 0.38, cy + h * 0.00),
        w * 0.013, Paint()..color = const Color(0xFF424242));

    // ── Delivery bag at door ───────────────────────────
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.40, cy + h * 0.22, w * 0.16, h * 0.16),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFFFCA28),
    );
    // X on bag
    final xp = Paint()
      ..color = const Color(0xFFFF8F00)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx - w * 0.40, cy + h * 0.22),
        Offset(cx - w * 0.24, cy + h * 0.38), xp);
    canvas.drawLine(Offset(cx - w * 0.24, cy + h * 0.22),
        Offset(cx - w * 0.40, cy + h * 0.38), xp);

    // Location pin above house
    canvas.drawCircle(Offset(cx, cy - h * 0.44), w * 0.052,
        Paint()..color = const Color(0xFFE53935));
    canvas.drawCircle(Offset(cx, cy - h * 0.44), w * 0.028,
        Paint()..color = Colors.white);
    final pinPath = Path()
      ..moveTo(cx - w * 0.052, cy - h * 0.44)
      ..quadraticBezierTo(cx, cy - h * 0.30, cx + w * 0.052, cy - h * 0.44);
    canvas.drawPath(pinPath, Paint()..color = const Color(0xFFE53935));

    _sparkle(canvas, Offset(cx - w * 0.42, cy - h * 0.18),
        w * 0.016, accentLight.withValues(alpha: isDark ? 0.7 : 0.5));
    _sparkle(canvas, Offset(cx + w * 0.44, cy - h * 0.24),
        w * 0.013, accentLight.withValues(alpha: isDark ? 0.6 : 0.4));
  }

  // ══════════════════════════════════════════════════════
  // PAGE 2 — Fresh quality: market crate overflowing
  // ══════════════════════════════════════════════════════
  void _drawFresh(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(cx, h * 0.90), width: w * 0.72, height: h * 0.08),
      Paint()..color = accentLight.withValues(alpha: isDark ? 0.15 : 0.10),
    );

    // Crate body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.28, cy + h * 0.08, w * 0.56, h * 0.26),
        const Radius.circular(8),
      ),
      Paint()..color = isDark ? const Color(0xFFB8860B) : const Color(0xFFFFB300),
    );
    // Crate rim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.30, cy + h * 0.06, w * 0.60, h * 0.06),
        const Radius.circular(5),
      ),
      Paint()..color = isDark ? const Color(0xFFD4A017) : const Color(0xFFFF8F00),
    );
    // Crate slats
    final slatP = Paint()
      ..color = isDark ? const Color(0xFF8B6914) : const Color(0xFFFF6F00)
      ..strokeWidth = 1.8;
    for (int i = 1; i < 4; i++) {
      canvas.drawLine(
        Offset(cx - w * 0.28 + i * w * 0.14, cy + h * 0.12),
        Offset(cx - w * 0.28 + i * w * 0.14, cy + h * 0.34),
        slatP,
      );
    }
    canvas.drawLine(
      Offset(cx - w * 0.28, cy + h * 0.22),
      Offset(cx + w * 0.28, cy + h * 0.22),
      slatP,
    );

    // ── Produce overflowing from crate ─────────────────

    // Tomato back-left
    canvas.drawCircle(Offset(cx - w * 0.18, cy - h * 0.02),
        w * 0.08, Paint()..color = const Color(0xFFE53935));
    _stem(canvas, Offset(cx - w * 0.18, cy - h * 0.10), accentLight, w);

    // Green pepper back-right
    final pepperPath = Path()
      ..moveTo(cx + w * 0.14, cy - h * 0.06)
      ..quadraticBezierTo(cx + w * 0.24, cy - h * 0.12,
          cx + w * 0.22, cy + h * 0.04)
      ..quadraticBezierTo(cx + w * 0.18, cy + h * 0.10,
          cx + w * 0.10, cy + h * 0.06)
      ..quadraticBezierTo(cx + w * 0.06, cy - h * 0.02,
          cx + w * 0.14, cy - h * 0.06)
      ..close();
    canvas.drawPath(pepperPath, Paint()..color = const Color(0xFF66BB6A));
    _stem(canvas, Offset(cx + w * 0.16, cy - h * 0.12), accent, w);

    // Orange (centre front big)
    canvas.drawCircle(Offset(cx, cy - h * 0.04),
        w * 0.10, Paint()..color = const Color(0xFFFF6D00));
    // Orange texture lines
    for (int i = 0; i < 4; i++) {
      final a = i * pi / 4;
      canvas.drawLine(
        Offset(cx, cy - h * 0.04),
        Offset(cx + cos(a) * w * 0.10, cy - h * 0.04 + sin(a) * w * 0.10),
        Paint()
          ..color = const Color(0xFFE65100).withValues(alpha: isDark ? 0.6 : 0.4)
          ..strokeWidth = 1,
      );
    }
    _stem(canvas, Offset(cx, cy - h * 0.14), const Color(0xFF388E3C), w);

    // Purple eggplant right
    final eggPath = Path()
      ..moveTo(cx + w * 0.06, cy + h * 0.04)
      ..quadraticBezierTo(cx + w * 0.16, cy - h * 0.04,
          cx + w * 0.14, cy + h * 0.08)
      ..quadraticBezierTo(cx + w * 0.08, cy + h * 0.14,
          cx + w * 0.02, cy + h * 0.10)
      ..quadraticBezierTo(cx - w * 0.02, cy + h * 0.04,
          cx + w * 0.06, cy + h * 0.04)
      ..close();
    canvas.drawPath(eggPath, Paint()..color = const Color(0xFF7B1FA2));
    _stem(canvas, Offset(cx + w * 0.09, cy - h * 0.02),
        const Color(0xFF43A047), w);

    // Carrot left
    final carrotPath = Path()
      ..moveTo(cx - w * 0.10, cy + h * 0.02)
      ..lineTo(cx - w * 0.22, cy + h * 0.14)
      ..lineTo(cx - w * 0.18, cy + h * 0.14)
      ..close();
    canvas.drawPath(carrotPath, Paint()..color = const Color(0xFFFF6D00));
    for (int i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(cx - w * 0.10, cy + h * 0.02),
        Offset(cx - w * 0.08 + i * w * 0.04, cy - h * 0.10),
        Paint()
          ..color = const Color(0xFF43A047)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }

    // Quality badge
    canvas.drawCircle(
        Offset(cx + w * 0.34, cy - h * 0.22), w * 0.12, Paint()..color = accent);
    canvas.drawCircle(
        Offset(cx + w * 0.34, cy - h * 0.22), w * 0.10,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    final tickP = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(cx + w * 0.28, cy - h * 0.22),
      Offset(cx + w * 0.32, cy - h * 0.18),
      tickP,
    );
    canvas.drawLine(
      Offset(cx + w * 0.32, cy - h * 0.18),
      Offset(cx + w * 0.40, cy - h * 0.28),
      tickP,
    );

    _sparkle(canvas, Offset(cx - w * 0.38, cy - h * 0.20),
        w * 0.016, accentLight.withValues(alpha: isDark ? 0.7 : 0.5));
    _sparkle(canvas, Offset(cx - w * 0.36, cy + h * 0.12),
        w * 0.012, accentLight.withValues(alpha: isDark ? 0.5 : 0.35));
    _sparkle(canvas, Offset(cx + w * 0.38, cy + h * 0.06),
        w * 0.013, accentLight.withValues(alpha: isDark ? 0.5 : 0.30));
  }

  // ══════════════════════════════════════════════════════
  // PAGE 3 — Anytime: phone + one tap + clock + always on
  // ══════════════════════════════════════════════════════
  void _drawAnytime(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // Glow behind phone
    canvas.drawCircle(
      Offset(cx, cy),
      w * 0.38,
      Paint()
        ..color = accentLight.withValues(alpha: isDark ? 0.20 : 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );

    // ── Phone ──────────────────────────────────────────
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.18, cy - h * 0.36, w * 0.36, h * 0.64),
        const Radius.circular(22),
      ),
      Paint()..color = const Color(0xFF1A1A2E),
    );
    // Screen
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.15, cy - h * 0.32, w * 0.30, h * 0.56),
        const Radius.circular(14),
      ),
      Paint()..color = isDark ? const Color(0xFF2D2D2D) : iconBg,
    );
    // Status bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.15, cy - h * 0.32, w * 0.30, h * 0.07),
        const Radius.circular(14),
      ),
      Paint()..color = accent,
    );
    // App logo on header
    canvas.drawCircle(Offset(cx, cy - h * 0.29), w * 0.025,
        Paint()..color = Colors.white.withValues(alpha: 0.9));

    // ── Order card on screen ───────────────────────────
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.12, cy - h * 0.22, w * 0.24, h * 0.18),
        const Radius.circular(10),
      ),
      Paint()..color = isDark ? const Color(0xFF3D3D3D) : Colors.white,
    );
    // Product image placeholder (green)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.10, cy - h * 0.20, w * 0.08, h * 0.10),
        const Radius.circular(6),
      ),
      Paint()..color = accentLight.withValues(alpha: isDark ? 0.35 : 0.25),
    );
    // Veg icon
    canvas.drawCircle(Offset(cx - w * 0.06, cy - h * 0.15),
        w * 0.025, Paint()..color = const Color(0xFF66BB6A));
    // Text lines
    for (int i = 0; i < 2; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx + w * 0.00, cy - h * 0.20 + i * h * 0.06,
              w * 0.10, h * 0.022),
          const Radius.circular(3),
        ),
        Paint()..color = (i == 0 
            ? Colors.white.withValues(alpha: 0.20) 
            : Colors.white.withValues(alpha: 0.10)),
      );
    }

    // ── Big green ORDER button on screen ──────────────
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.12, cy, w * 0.24, h * 0.08),
        const Radius.circular(10),
      ),
      Paint()
        ..shader = LinearGradient(
          colors: [accent, accentLight],
        ).createShader(Rect.fromLTWH(cx - w * 0.12, cy, w * 0.24, h * 0.08)),
    );
    // Checkmark on button
    final ckP = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(cx - w * 0.04, cy + h * 0.04),
      Offset(cx, cy + h * 0.07),
      ckP,
    );
    canvas.drawLine(
      Offset(cx, cy + h * 0.07),
      Offset(cx + w * 0.06, cy + h * 0.01),
      ckP,
    );

    // ── Clock (top-left of phone) ──────────────────────
    canvas.drawCircle(Offset(cx - w * 0.32, cy - h * 0.18),
        w * 0.10, Paint()..color = isDark ? const Color(0xFF2D2D2D) : Colors.white);
    canvas.drawCircle(
      Offset(cx - w * 0.32, cy - h * 0.18),
      w * 0.10,
      Paint()
        ..color = accentLight.withValues(alpha: isDark ? 0.8 : 0.6)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
    // Clock hands
    canvas.drawLine(
      Offset(cx - w * 0.32, cy - h * 0.18),
      Offset(cx - w * 0.32, cy - h * 0.26),
      Paint()
        ..color = accent
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(cx - w * 0.32, cy - h * 0.18),
      Offset(cx - w * 0.24, cy - h * 0.16),
      Paint()
        ..color = accentLight
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    // ── Bag (bottom-right) ─────────────────────────────
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + w * 0.24, cy + h * 0.10, w * 0.18, h * 0.18),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFFFFCA28),
    );
    final bxP = Paint()
      ..color = const Color(0xFFFF8F00)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(cx + w * 0.24, cy + h * 0.10),
      Offset(cx + w * 0.42, cy + h * 0.28),
      bxP,
    );
    canvas.drawLine(
      Offset(cx + w * 0.42, cy + h * 0.10),
      Offset(cx + w * 0.24, cy + h * 0.28),
      bxP,
    );

    // Finger tap ripple (bottom of phone)
    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(
        Offset(cx, cy + h * 0.28),
        w * 0.04 * i,
        Paint()
          ..color = accentLight.withValues(alpha: isDark ? 0.25 / i : 0.15 / i)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    canvas.drawCircle(Offset(cx, cy + h * 0.28), w * 0.030,
        Paint()..color = accentLight.withValues(alpha: isDark ? 0.85 : 0.70));

    _sparkle(canvas, Offset(cx - w * 0.42, cy + h * 0.06),
        w * 0.016, accentLight.withValues(alpha: isDark ? 0.65 : 0.45));
    _sparkle(canvas, Offset(cx + w * 0.40, cy - h * 0.26),
        w * 0.014, accentLight.withValues(alpha: isDark ? 0.55 : 0.35));
    _sparkle(canvas, Offset(cx - w * 0.20, cy + h * 0.34),
        w * 0.012, accentLight.withValues(alpha: isDark ? 0.50 : 0.30));
  }

  void _stem(Canvas canvas, Offset pos, Color color, double w) {
    canvas.drawLine(
      pos,
      Offset(pos.dx, pos.dy - w * 0.06),
      Paint()
        ..color = color
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _sparkle(Canvas canvas, Offset center, double r, Color color) {
    final paint = Paint()..color = color;
    final path = Path();
    for (int i = 0; i < 4; i++) {
      final outerAngle = i * pi / 2 - pi / 4;
      final innerAngle = outerAngle + pi / 4;
      final outer = Offset(center.dx + r * cos(outerAngle),
          center.dy + r * sin(outerAngle));
      final inner = Offset(center.dx + r * 0.35 * cos(innerAngle),
          center.dy + r * 0.35 * sin(innerAngle));
      if (i == 0) path.moveTo(outer.dx, outer.dy);
      else path.lineTo(outer.dx, outer.dy);
      path.lineTo(inner.dx, inner.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _IllustrationPainter old) =>
      old.key != key || old.accent != accent || old.isDark != isDark;
}

// ── Data model ────────────────────────────────────────────
class _OnboardPage {
  final String illustrationKey;
  final String tag;
  final String title;
  final String subtitle;
  final Color accent;
  final Color accentLight;
  final Color bg;
  final Color iconBg;

  const _OnboardPage({
    required this.illustrationKey,
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.accentLight,
    required this.bg,
    required this.iconBg,
  });
}