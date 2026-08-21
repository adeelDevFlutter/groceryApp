
// // lib/modules/splash/splash_screen.dart
// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/core/constants/app_colors.dart';
// import 'package:grocery_app/core/services/app_entry_service.dart';
// import 'package:grocery_app/core/theme/app_colors.dart';


// class SplashView extends StatefulWidget {
//   const SplashView({super.key});

//   @override
//   State<SplashView> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashView>
//     with TickerProviderStateMixin {

//   late final AnimationController _rotateCtrl;
//   late final Animation<double>   _rotateAnim;

//   late final AnimationController _dropCtrl;
//   late final Animation<double>   _dropY;
//   late final Animation<double>   _dropX;

//   late final AnimationController _rideCtrl;
//   late final Animation<double>   _rideX;

//   late final AnimationController _smokeCtrl;
//   late final Animation<double>   _smokeOpacity;
//   late final Animation<double>   _smokeScale;

//   late final AnimationController _textCtrl;
//   late final Animation<double>   _textX;
//   late final Animation<double>   _textOpacity;

//   late final AnimationController _taglineCtrl;
//   late final Animation<double>   _taglineOpacity;

//   bool _showBike  = true;
//   bool _showSmoke = false;
//   bool _showText  = false;

//   @override
//   void initState() {
//     super.initState();
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ));
//     _setupAnimations();
//     _startSequence();
//   }

//   void _setupAnimations() {
//     _rotateCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 1200));
//     _rotateAnim = Tween<double>(begin: 0, end: 1.5 * 2 * pi).animate(
//         CurvedAnimation(parent: _rotateCtrl, curve: Curves.easeInOut));

//     _dropCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 700));
//     _dropY = Tween<double>(begin: 0, end: 1).animate(
//         CurvedAnimation(parent: _dropCtrl, curve: Curves.bounceOut));
//     _dropX = Tween<double>(begin: 0, end: 1).animate(
//         CurvedAnimation(parent: _dropCtrl, curve: Curves.easeOut));

//     _rideCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 900));
//     _rideX = Tween<double>(begin: 0, end: 1).animate(
//         CurvedAnimation(parent: _rideCtrl, curve: Curves.easeIn));

//     _smokeCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 1000));
//     _smokeOpacity = TweenSequence([
//       TweenSequenceItem(tween: Tween<double>(begin: 0, end: 1), weight: 30),
//       TweenSequenceItem(tween: Tween<double>(begin: 1, end: 0), weight: 70),
//     ]).animate(_smokeCtrl);
//     _smokeScale = Tween<double>(begin: 0.4, end: 2.8).animate(
//         CurvedAnimation(parent: _smokeCtrl, curve: Curves.easeOut));

//     _textCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 900));
//     _textX = Tween<double>(begin: 1.5, end: 0).animate(
//         CurvedAnimation(parent: _textCtrl, curve: Curves.elasticOut));
//     _textOpacity = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
//         parent: _textCtrl,
//         curve: const Interval(0, 0.4, curve: Curves.easeIn)));

//     _taglineCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 600));
//     _taglineOpacity = Tween<double>(begin: 0, end: 1).animate(
//         CurvedAnimation(parent: _taglineCtrl, curve: Curves.easeIn));
//   }

//   Future<void> _startSequence() async {
//     await Future.delayed(const Duration(milliseconds: 300));

//     // Phase 1: spin at top-left
//     await _rotateCtrl.forward();
//     await Future.delayed(const Duration(milliseconds: 100));

//     // Phase 2: drop to center
//     await _dropCtrl.forward();
//     await Future.delayed(const Duration(milliseconds: 300));

//     // Phase 3: ride RIGHT off screen
//     _rideCtrl.forward();
//     await Future.delayed(const Duration(milliseconds: 250));

//     // Phase 4: smoke from left (behind bike)
//     if (mounted) setState(() => _showSmoke = true);
//     _smokeCtrl.forward();
//     await Future.delayed(const Duration(milliseconds: 150));

//     // Phase 5: text slides in from right
//     if (mounted) setState(() => _showText = true);
//     _textCtrl.forward();

//     await Future.delayed(const Duration(milliseconds: 700));
//     if (mounted) setState(() => _showBike = false);

//     await Future.delayed(const Duration(milliseconds: 200));
//     _taglineCtrl.forward();

//     await Future.delayed(const Duration(milliseconds: 1800));
//     final route = AppEntryService.getInitialRoute();
//     Get.offAllNamed(route);
//   }

//   @override
//   void dispose() {
//     _rotateCtrl.dispose();
//     _dropCtrl.dispose();
//     _rideCtrl.dispose();
//     _smokeCtrl.dispose();
//     _textCtrl.dispose();
//     _taglineCtrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;

//     // Rider: starts top-left, rides to right
//     final bikeStartX = size.width * 0.06;
//     final bikeStartY = size.height * 0.08;
//     final bikeCenterX = size.width / 2 - 50;
//     final bikeCenterY = size.height / 2 - 40;

//     return Scaffold(
//       backgroundColor: const Color(0xFFF0FBF1),
//       body: Stack(
//         children: [

//           // ── Background blobs ─────────────────────────
//           Positioned(
//             top: -80, right: -80,
//             child: Container(
//               width: 260, height: 260,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: const Color(0xFF4CAF50).withOpacity(0.07),
//               ),
//             ),
//           ),
//           Positioned(
//             bottom: -60, left: -60,
//             child: Container(
//               width: 200, height: 200,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: const Color(0xFF4CAF50).withOpacity(0.07),
//               ),
//             ),
//           ),

//           // ── Road dashes ──────────────────────────────
//           Positioned(
//             top: bikeCenterY + 130,
//             left: 0, right: 0,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: List.generate(8, (i) => Container(
//                 width: 24, height: 3,
//                 margin: const EdgeInsets.symmetric(horizontal: 6),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF4CAF50).withOpacity(0.20),
//                   borderRadius: BorderRadius.circular(2),
//                 ),
//               )),
//             ),
//           ),

//           // ── DELIVERY RIDER ───────────────────────────
//           if (_showBike)
//             AnimatedBuilder(
//               animation: Listenable.merge([_rotateCtrl, _dropCtrl, _rideCtrl]),
//               builder: (context, _) {
//                 double bx, by;

//                 if (_rideCtrl.isAnimating || _rideCtrl.isCompleted) {
//                   // Ride RIGHT off screen
//                   bx = bikeCenterX + _rideX.value * (size.width - bikeCenterX + 200);
//                   by = bikeCenterY;
//                 } else if (_dropCtrl.isAnimating || _dropCtrl.isCompleted) {
//                   // Drop from top-left to center
//                   bx = bikeStartX + _dropX.value * (bikeCenterX - bikeStartX);
//                   by = bikeStartY + _dropY.value * (bikeCenterY - bikeStartY);
//                 } else {
//                   // Phase 1: top-left spinning
//                   bx = bikeStartX;
//                   by = bikeStartY;
//                 }

//                 return Positioned(
//                   left: bx,
//                   top: by,
//                   child: Transform.rotate(
//                     angle: _rotateCtrl.isCompleted ? 0 : _rotateAnim.value,
//                     child: const DeliveryRiderWidget(
//                       width: 100,
//                       height: 80,
//                     ),
//                   ),
//                 );
//               },
//             ),

//           // ── SMOKE PUFFS ──────────────────────────────
//           if (_showSmoke)
//             AnimatedBuilder(
//               animation: _smokeCtrl,
//               builder: (context, _) {
//                 return Positioned(
//                   left: bikeCenterX - 10,
//                   top: bikeCenterY + 80,
//                   child: Opacity(
//                     opacity: _smokeOpacity.value,
//                     child: Transform.scale(
//                       scale: _smokeScale.value,
//                       alignment: Alignment.centerRight,
//                       child: Row(
//                         children: [
//                           _smokePuff(7),
//                           const SizedBox(width: 3),
//                           _smokePuff(10),
//                           const SizedBox(width: 4),
//                           _smokePuff(14),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),

//           // ── APP NAME ─────────────────────────────────
//           if (_showText)
//             AnimatedBuilder(
//               animation: _textCtrl,
//               builder: (context, _) {
//                 return Positioned(
//                   top: bikeCenterY + 10,
//                   left: 0,
//                   right: 0,
//                   child: Transform.translate(
//                     offset: Offset(size.width * _textX.value, 0),
//                     child: Opacity(
//                       opacity: _textOpacity.value,
//                       child: Column(
//                         children: [
//                           Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//   crossAxisAlignment: CrossAxisAlignment.center,
//                             children: [
//                                 Image.asset(
//       'assets/images/App_logo.png',
//       height: 45,
//       width: 45,
//     ),
//                               RichText(
//                                 textAlign: TextAlign.center,
//                                 text: const TextSpan(
//                                   children: [
//                                     TextSpan(
//                                       text: 'rocery',
//                                       style: TextStyle(
//                                         fontSize: 44,
//                                         fontWeight: FontWeight.w900,
//                                         color: AppColors.primary,
//                                         letterSpacing: -1,
//                                       ),
//                                     ),
//                                     TextSpan(
//                                       text: 'Ghar',
//                                       style: TextStyle(
//                                         fontSize: 44,
//                                         fontWeight: FontWeight.w900,
//                                         color: AppColors.secondary,
//                                         letterSpacing: -1,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 6),
//                           AnimatedBuilder(
//                             animation: _taglineCtrl,
//                             builder: (context, _) => Opacity(
//                               opacity: _taglineOpacity.value,
//                               child: Text(
//                                 'Fresh groceries, delivered fast 🛒',
//                                 style: TextStyle(
//                                   fontSize: 13,
//                                   color: Colors.grey[500],
//                                   fontWeight: FontWeight.w500,
//                                   letterSpacing: 0.3,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),

//           // ── Bottom loader ─────────────────────────────
//           Positioned(
//             bottom: 48, left: 0, right: 0,
//             child: AnimatedBuilder(
//               animation: _taglineCtrl,
//               builder: (context, _) => Opacity(
//                 opacity: _taglineOpacity.value,
//                 child: Column(
//                   children: [
//                     SizedBox(
//                       width: 28, height: 28,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2.5,
//                         valueColor: AlwaysStoppedAnimation<Color>(
//                           const Color(0xFF4CAF50).withOpacity(0.6),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       'Loading...',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: Colors.grey[400],
//                         letterSpacing: 0.5,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _smokePuff(double size) {
//     return Container(
//       width: size,
//       height: size,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         color: Colors.grey[400],
//       ),
//     );
//   }
// }




// // lib/shared/widgets/delivery_rider_painter.dart



// class DeliveryRiderPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final w = size.width;
//     final h = size.height;

//     // ── SCOOTER BODY (yellow) ────────────────────────────
//     final scooterPaint = Paint()..color = const Color(0xFFFFB300);

//     // Main scooter body — rear
//     final rearBody = Path()
//       ..moveTo(w * 0.18, h * 0.72)
//       ..quadraticBezierTo(w * 0.10, h * 0.60, w * 0.22, h * 0.52)
//       ..quadraticBezierTo(w * 0.34, h * 0.44, w * 0.44, h * 0.50)
//       ..quadraticBezierTo(w * 0.50, h * 0.56, w * 0.46, h * 0.68)
//       ..quadraticBezierTo(w * 0.36, h * 0.74, w * 0.18, h * 0.72)
//       ..close();
//     canvas.drawPath(rearBody, scooterPaint);

//     // Main scooter body — front
//     final frontBody = Path()
//       ..moveTo(w * 0.54, h * 0.52)
//       ..quadraticBezierTo(w * 0.68, h * 0.44, w * 0.76, h * 0.50)
//       ..quadraticBezierTo(w * 0.82, h * 0.56, w * 0.78, h * 0.66)
//       ..quadraticBezierTo(w * 0.70, h * 0.72, w * 0.56, h * 0.68)
//       ..quadraticBezierTo(w * 0.50, h * 0.62, w * 0.54, h * 0.52)
//       ..close();
//     canvas.drawPath(frontBody, scooterPaint);

//     // Scooter floor/base connecting rear to front
//     final base = Path()
//       ..moveTo(w * 0.42, h * 0.62)
//       ..lineTo(w * 0.58, h * 0.62)
//       ..lineTo(w * 0.58, h * 0.70)
//       ..lineTo(w * 0.42, h * 0.70)
//       ..close();
//     canvas.drawPath(base, scooterPaint);

//     // Front fork / neck
//     final neck = Paint()..color = const Color(0xFF757575);
//     final neckPath = Path()
//       ..moveTo(w * 0.66, h * 0.46)
//       ..lineTo(w * 0.72, h * 0.46)
//       ..lineTo(w * 0.76, h * 0.68)
//       ..lineTo(w * 0.70, h * 0.68)
//       ..close();
//     canvas.drawPath(neckPath, neck);

//     // Handlebar
//     final handlebarPaint = Paint()
//       ..color = const Color(0xFF424242)
//       ..strokeWidth = w * 0.025
//       ..strokeCap = StrokeCap.round
//       ..style = PaintingStyle.stroke;
//     canvas.drawLine(
//       Offset(w * 0.62, h * 0.42),
//       Offset(w * 0.72, h * 0.42),
//       handlebarPaint,
//     );

//     // Handlebar grip (red)
//     final gripPaint = Paint()..color = const Color(0xFFE53935);
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(w * 0.70, h * 0.38, w * 0.05, h * 0.07),
//         const Radius.circular(4),
//       ),
//       gripPaint,
//     );

//     // ── SEAT (green) ─────────────────────────────────────
//     final seatPaint = Paint()..color = const Color(0xFF43A047);
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(w * 0.28, h * 0.50, w * 0.22, h * 0.08),
//         const Radius.circular(6),
//       ),
//       seatPaint,
//     );

//     // ── REAR WHEEL ───────────────────────────────────────
//     final wheelOuterPaint = Paint()..color = const Color(0xFF424242);
//     final wheelInnerPaint = Paint()..color = const Color(0xFF90A4AE);

//     canvas.drawCircle(Offset(w * 0.24, h * 0.80), w * 0.14, wheelOuterPaint);
//     canvas.drawCircle(Offset(w * 0.24, h * 0.80), w * 0.09, wheelInnerPaint);
//     canvas.drawCircle(Offset(w * 0.24, h * 0.80), w * 0.03,
//         Paint()..color = const Color(0xFF424242));

//     // ── FRONT WHEEL ──────────────────────────────────────
//     canvas.drawCircle(Offset(w * 0.76, h * 0.80), w * 0.14, wheelOuterPaint);
//     canvas.drawCircle(Offset(w * 0.76, h * 0.80), w * 0.09, wheelInnerPaint);
//     canvas.drawCircle(Offset(w * 0.76, h * 0.80), w * 0.03,
//         Paint()..color = const Color(0xFF424242));

//     // ── DELIVERY BOX (yellow/orange) ────────────────────
//     final boxPaint = Paint()..color = const Color(0xFFFFCA28);
//     final boxDarkPaint = Paint()..color = const Color(0xFFFFB300);
//     final boxShadowPaint = Paint()..color = const Color(0xFFFF8F00);

//     // Box body
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(w * 0.04, h * 0.30, w * 0.26, h * 0.26),
//         const Radius.circular(4),
//       ),
//       boxPaint,
//     );

//     // Box cross lines
//     final crossPaint = Paint()
//       ..color = const Color(0xFFFF8F00)
//       ..strokeWidth = w * 0.012
//       ..style = PaintingStyle.stroke;
//     canvas.drawLine(
//       Offset(w * 0.04, h * 0.30),
//       Offset(w * 0.30, h * 0.56),
//       crossPaint,
//     );
//     canvas.drawLine(
//       Offset(w * 0.30, h * 0.30),
//       Offset(w * 0.04, h * 0.56),
//       crossPaint,
//     );

//     // Box top flap
//     final flapPath = Path()
//       ..moveTo(w * 0.04, h * 0.30)
//       ..lineTo(w * 0.17, h * 0.24)
//       ..lineTo(w * 0.30, h * 0.30)
//       ..lineTo(w * 0.17, h * 0.36)
//       ..close();
//     canvas.drawPath(flapPath, boxDarkPaint);

//     // ── RIDER BODY ───────────────────────────────────────

//     // Legs (blue jeans)
//     final legPaint = Paint()..color = const Color(0xFF1565C0);

//     // Upper leg
//     final upperLeg = Path()
//       ..moveTo(w * 0.38, h * 0.58)
//       ..quadraticBezierTo(w * 0.50, h * 0.56, w * 0.56, h * 0.62)
//       ..lineTo(w * 0.52, h * 0.66)
//       ..quadraticBezierTo(w * 0.46, h * 0.62, w * 0.36, h * 0.64)
//       ..close();
//     canvas.drawPath(upperLeg, legPaint);

//     // Lower leg
//     final lowerLeg = Path()
//       ..moveTo(w * 0.54, h * 0.62)
//       ..quadraticBezierTo(w * 0.60, h * 0.68, w * 0.58, h * 0.76)
//       ..lineTo(w * 0.52, h * 0.76)
//       ..quadraticBezierTo(w * 0.52, h * 0.68, w * 0.50, h * 0.64)
//       ..close();
//     canvas.drawPath(lowerLeg, legPaint);

//     // Shoe (red)
//     final shoePaint = Paint()..color = const Color(0xFFE53935);
//     final shoePath = Path()
//       ..moveTo(w * 0.50, h * 0.75)
//       ..quadraticBezierTo(w * 0.54, h * 0.74, w * 0.62, h * 0.76)
//       ..lineTo(w * 0.62, h * 0.80)
//       ..lineTo(w * 0.50, h * 0.80)
//       ..close();
//     canvas.drawPath(shoePath, shoePaint);

//     // Shoe sole (white)
//     final solePaint = Paint()..color = Colors.white;
//     canvas.drawRect(
//       Rect.fromLTWH(w * 0.50, h * 0.79, w * 0.12, h * 0.02),
//       solePaint,
//     );

//     // Torso (red shirt)
//     final shirtPaint = Paint()..color = const Color(0xFFE53935);
//     final torsoPath = Path()
//       ..moveTo(w * 0.36, h * 0.36)
//       ..quadraticBezierTo(w * 0.44, h * 0.32, w * 0.52, h * 0.34)
//       ..lineTo(w * 0.58, h * 0.56)
//       ..quadraticBezierTo(w * 0.50, h * 0.60, w * 0.38, h * 0.58)
//       ..close();
//     canvas.drawPath(torsoPath, shirtPaint);

//     // Arm (skin tone)
//     final skinPaint = Paint()..color = const Color(0xFFFFCC80);
//     final armPath = Path()
//       ..moveTo(w * 0.48, h * 0.40)
//       ..quadraticBezierTo(w * 0.58, h * 0.38, w * 0.66, h * 0.44)
//       ..lineTo(w * 0.64, h * 0.48)
//       ..quadraticBezierTo(w * 0.56, h * 0.44, w * 0.46, h * 0.46)
//       ..close();
//     canvas.drawPath(armPath, skinPaint);

//     // ── HEAD ─────────────────────────────────────────────

//     // Neck
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(w * 0.42, h * 0.22, w * 0.08, h * 0.10),
//         const Radius.circular(4),
//       ),
//       skinPaint,
//     );

//     // Face
//     canvas.drawCircle(Offset(w * 0.46, h * 0.18), w * 0.10, skinPaint);

//     // Helmet (dark)
//     final helmetDarkPaint = Paint()..color = const Color(0xFF212121);
//     final helmetPath = Path()
//       ..moveTo(w * 0.36, h * 0.17)
//       ..quadraticBezierTo(w * 0.36, h * 0.06, w * 0.46, h * 0.06)
//       ..quadraticBezierTo(w * 0.58, h * 0.06, w * 0.58, h * 0.17)
//       ..close();
//     canvas.drawPath(helmetPath, helmetDarkPaint);

//     // Helmet cap (red)
//     final helmetRedPaint = Paint()..color = const Color(0xFFE53935);
//     final capPath = Path()
//       ..moveTo(w * 0.34, h * 0.16)
//       ..quadraticBezierTo(w * 0.34, h * 0.10, w * 0.46, h * 0.10)
//       ..quadraticBezierTo(w * 0.60, h * 0.10, w * 0.60, h * 0.16)
//       ..lineTo(w * 0.62, h * 0.20)
//       ..lineTo(w * 0.34, h * 0.20)
//       ..close();
//     canvas.drawPath(capPath, helmetRedPaint);

//     // Cap brim
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(w * 0.55, h * 0.19, w * 0.10, h * 0.03),
//         const Radius.circular(2),
//       ),
//       helmetRedPaint,
//     );

//     // Eye
//     final eyePaint = Paint()..color = const Color(0xFF424242);
//     canvas.drawCircle(Offset(w * 0.52, h * 0.18), w * 0.015, eyePaint);

//     // Smile
//     final smilePaint = Paint()
//       ..color = const Color(0xFF795548)
//       ..strokeWidth = w * 0.012
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round;
//     canvas.drawArc(
//       Rect.fromCenter(
//           center: Offset(w * 0.50, h * 0.20),
//           width: w * 0.06,
//           height: w * 0.04),
//       0,
//       pi,
//       false,
//       smilePaint,
//     );
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }

// // Widget wrapper
// class DeliveryRiderWidget extends StatelessWidget {
//   final double width;
//   final double height;

//   const DeliveryRiderWidget({
//     super.key,
//     this.width = 200,
//     this.height = 160,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return CustomPaint(
//       size: Size(width, height),
//       painter: DeliveryRiderPainter(),
//     );
//   }
// }






// lib/modules/splash/splash_screen.dart
// lib/modules/splash/splash_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/services/app_entry_service.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/shared/widgets/language_dialogue.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashView>
    with TickerProviderStateMixin {
  late final AnimationController _rotateCtrl;
  late final Animation<double> _rotateAnim;

  late final AnimationController _dropCtrl;
  late final Animation<double> _dropY;
  late final Animation<double> _dropX;

  late final AnimationController _rideCtrl;
  late final Animation<double> _rideX;

  late final AnimationController _smokeCtrl;
  late final Animation<double> _smokeOpacity;
  late final Animation<double> _smokeScale;

  late final AnimationController _textCtrl;
  late final Animation<double> _textX;
  late final Animation<double> _textOpacity;

  late final AnimationController _taglineCtrl;
  late final Animation<double> _taglineOpacity;

  bool _showBike = true;
  bool _showSmoke = false;
  bool _showText = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startSequence();
  }

  void _setupAnimations() {
    _rotateCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _rotateAnim = Tween<double>(begin: 0, end: 1.5 * 2 * pi).animate(
        CurvedAnimation(parent: _rotateCtrl, curve: Curves.easeInOut));

    _dropCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _dropY = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _dropCtrl, curve: Curves.bounceOut));
    _dropX = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _dropCtrl, curve: Curves.easeOut));

    _rideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _rideX = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _rideCtrl, curve: Curves.easeIn));

    _smokeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _smokeOpacity = TweenSequence([
      TweenSequenceItem(tween: Tween<double>(begin: 0, end: 1), weight: 30),
      TweenSequenceItem(tween: Tween<double>(begin: 1, end: 0), weight: 70),
    ]).animate(_smokeCtrl);
    _smokeScale = Tween<double>(begin: 0.4, end: 2.8).animate(
        CurvedAnimation(parent: _smokeCtrl, curve: Curves.easeOut));

    _textCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _textX = Tween<double>(begin: 1.5, end: 0).animate(
        CurvedAnimation(parent: _textCtrl, curve: Curves.elasticOut));
    _textOpacity = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _textCtrl,
        curve: const Interval(0, 0.4, curve: Curves.easeIn)));

    _taglineCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _taglineOpacity = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _taglineCtrl, curve: Curves.easeIn));
  }

  Future<void> _startSequence() async {
    await Future.delayed(const Duration(milliseconds: 300));

    await _rotateCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 100));

    await _dropCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 300));

    _rideCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 250));

    if (mounted) setState(() => _showSmoke = true);
    _smokeCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 150));

    if (mounted) setState(() => _showText = true);
    _textCtrl.forward();

    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted) setState(() => _showBike = false);

    await Future.delayed(const Duration(milliseconds: 200));
    _taglineCtrl.forward();

    // await Future.delayed(const Duration(milliseconds: 1800));
    // final route = AppEntryService.getInitialRoute();
    // Get.offAllNamed(route);


    await Future.delayed(const Duration(milliseconds: 1800));

final language = Get.find<LanguageController>();

if (!language.hasSelectedLanguage) {
  await LanguageDialog.show();
}

final route = AppEntryService.getInitialRoute();

Get.offAllNamed(route);
  }

  @override
  void dispose() {
    _rotateCtrl.dispose();
    _dropCtrl.dispose();
    _rideCtrl.dispose();
    _smokeCtrl.dispose();
    _textCtrl.dispose();
    _taglineCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isDark = theme.brightness == Brightness.dark;

    final bikeStartX = size.width * 0.06;
    final bikeStartY = size.height * 0.08;
    final bikeCenterX = size.width / 2 - 50;
    final bikeCenterY = size.height / 2 - 40;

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

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF0FBF1),
        body: Stack(
          children: [
            // ── Background blobs ─────────────────────────
            Positioned(
              top: -80,
              right: -80,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark 
                      ? AppColors.primary.withOpacity(0.12) 
                      : AppColors.primary.withOpacity(0.07),
                ),
              ),
            ),
            Positioned(
              bottom: -60,
              left: -60,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark 
                      ? AppColors.primary.withOpacity(0.12) 
                      : AppColors.primary.withOpacity(0.07),
                ),
              ),
            ),
      
            // ── Road dashes ──────────────────────────────
            Positioned(
              top: bikeCenterY + 130,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(8, (i) => Container(
                      width: 24,
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: isDark 
                            ? Colors.white.withOpacity(0.15) 
                            : AppColors.primary.withOpacity(0.20),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    )),
              ),
            ),
      
            // ── DELIVERY RIDER ───────────────────────────
            if (_showBike)
              AnimatedBuilder(
                animation: Listenable.merge([_rotateCtrl, _dropCtrl, _rideCtrl]),
                builder: (context, _) {
                  double bx, by;
      
                  if (_rideCtrl.isAnimating || _rideCtrl.isCompleted) {
                    bx = bikeCenterX + _rideX.value * (size.width - bikeCenterX + 200);
                    by = bikeCenterY;
                  } else if (_dropCtrl.isAnimating || _dropCtrl.isCompleted) {
                    bx = bikeStartX + _dropX.value * (bikeCenterX - bikeStartX);
                    by = bikeStartY + _dropY.value * (bikeCenterY - bikeStartY);
                  } else {
                    bx = bikeStartX;
                    by = bikeStartY;
                  }
      
                  return Positioned(
                    left: bx,
                    top: by,
                    child: Transform.rotate(
                      angle: _rotateCtrl.isCompleted ? 0 : _rotateAnim.value,
                      child: const DeliveryRiderWidget(
                        width: 100,
                        height: 80,
                      ),
                    ),
                  );
                },
              ),
      
            // ── SMOKE PUFFS ──────────────────────────────
            if (_showSmoke)
              AnimatedBuilder(
                animation: _smokeCtrl,
                builder: (context, _) {
                  return Positioned(
                    left: bikeCenterX - 10,
                    top: bikeCenterY + 80,
                    child: Opacity(
                      opacity: _smokeOpacity.value,
                      child: Transform.scale(
                        scale: _smokeScale.value,
                        alignment: Alignment.centerRight,
                        child: Row(
                          children: [
                            _smokePuff(7, isDark),
                            const SizedBox(width: 3),
                            _smokePuff(10, isDark),
                            const SizedBox(width: 4),
                            _smokePuff(14, isDark),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      
            // ── APP NAME ─────────────────────────────────
            if (_showText)
              AnimatedBuilder(
                animation: _textCtrl,
                builder: (context, _) {
                  return Positioned(
                    top: bikeCenterY + 10,
                    left: 0,
                    right: 0,
                    child: Transform.translate(
                      offset: Offset(size.width * _textX.value, 0),
                      child: Opacity(
                        opacity: _textOpacity.value,
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/App_logo.png',
                                  height: 45,
                                  width: 45,
                                ),
                                RichText(
                                  textAlign: TextAlign.center,
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'rocery',
                                        style: TextStyle(
                                          fontSize: 44,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.primary,
                                          letterSpacing: -1,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Ghar',
                                        style: TextStyle(
                                          fontSize: 44,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.secondary,
                                          letterSpacing: -1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            AnimatedBuilder(
                              animation: _taglineCtrl,
                              builder: (context, _) => Opacity(
                                opacity: _taglineOpacity.value,
                                child: AppText(
                                  'Fresh groceries, delivered fast 🛒',
                                  isCaption: true,
                                  color: isDark 
                                      ? Colors.grey.shade400 
                                      : Colors.grey.shade500,
                                  fontWeight: FontWeight.w500,
                                  style: const TextStyle(letterSpacing: 0.3),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      
            // ── Bottom loader ─────────────────────────────
            Positioned(
              bottom: 48,
              left: 0,
              right: 0,
              child: AnimatedBuilder(
                animation: _taglineCtrl,
                builder: (context, _) => Opacity(
                  opacity: _taglineOpacity.value,
                  child: Column(
                    children: [
                      SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isDark 
                                ? AppColors.primary.withOpacity(0.8) 
                                : AppColors.primary.withOpacity(0.6),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      AppText(
                        'Loading...',
                        isCaption: true,
                        color: isDark 
                            ? Colors.grey.shade500 
                            : Colors.grey.shade400,
                        style: const TextStyle(letterSpacing: 0.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _smokePuff(double size, bool isDark) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? Colors.grey.shade700 : Colors.grey.shade400,
      ),
    );
  }
}

// ── DELIVERY RIDER PAINTER ──────────────────────────────────────

class DeliveryRiderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ── SCOOTER BODY (yellow) ────────────────────────────
    final scooterPaint = Paint()..color = const Color(0xFFFFB300);

    // Main scooter body — rear
    final rearBody = Path()
      ..moveTo(w * 0.18, h * 0.72)
      ..quadraticBezierTo(w * 0.10, h * 0.60, w * 0.22, h * 0.52)
      ..quadraticBezierTo(w * 0.34, h * 0.44, w * 0.44, h * 0.50)
      ..quadraticBezierTo(w * 0.50, h * 0.56, w * 0.46, h * 0.68)
      ..quadraticBezierTo(w * 0.36, h * 0.74, w * 0.18, h * 0.72)
      ..close();
    canvas.drawPath(rearBody, scooterPaint);

    // Main scooter body — front
    final frontBody = Path()
      ..moveTo(w * 0.54, h * 0.52)
      ..quadraticBezierTo(w * 0.68, h * 0.44, w * 0.76, h * 0.50)
      ..quadraticBezierTo(w * 0.82, h * 0.56, w * 0.78, h * 0.66)
      ..quadraticBezierTo(w * 0.70, h * 0.72, w * 0.56, h * 0.68)
      ..quadraticBezierTo(w * 0.50, h * 0.62, w * 0.54, h * 0.52)
      ..close();
    canvas.drawPath(frontBody, scooterPaint);

    // Scooter floor/base connecting rear to front
    final base = Path()
      ..moveTo(w * 0.42, h * 0.62)
      ..lineTo(w * 0.58, h * 0.62)
      ..lineTo(w * 0.58, h * 0.70)
      ..lineTo(w * 0.42, h * 0.70)
      ..close();
    canvas.drawPath(base, scooterPaint);

    // Front fork / neck
    final neck = Paint()..color = const Color(0xFF757575);
    final neckPath = Path()
      ..moveTo(w * 0.66, h * 0.46)
      ..lineTo(w * 0.72, h * 0.46)
      ..lineTo(w * 0.76, h * 0.68)
      ..lineTo(w * 0.70, h * 0.68)
      ..close();
    canvas.drawPath(neckPath, neck);

    // Handlebar
    final handlebarPaint = Paint()
      ..color = const Color(0xFF424242)
      ..strokeWidth = w * 0.025
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(w * 0.62, h * 0.42),
      Offset(w * 0.72, h * 0.42),
      handlebarPaint,
    );

    // Handlebar grip (red)
    final gripPaint = Paint()..color = const Color(0xFFE53935);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.70, h * 0.38, w * 0.05, h * 0.07),
        const Radius.circular(4),
      ),
      gripPaint,
    );

    // ── SEAT (green) ─────────────────────────────────────
    final seatPaint = Paint()..color = const Color(0xFF43A047);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.28, h * 0.50, w * 0.22, h * 0.08),
        const Radius.circular(6),
      ),
      seatPaint,
    );

    // ── REAR WHEEL ───────────────────────────────────────
    final wheelOuterPaint = Paint()..color = const Color(0xFF424242);
    final wheelInnerPaint = Paint()..color = const Color(0xFF90A4AE);

    canvas.drawCircle(Offset(w * 0.24, h * 0.80), w * 0.14, wheelOuterPaint);
    canvas.drawCircle(Offset(w * 0.24, h * 0.80), w * 0.09, wheelInnerPaint);
    canvas.drawCircle(Offset(w * 0.24, h * 0.80), w * 0.03,
        Paint()..color = const Color(0xFF424242));

    // ── FRONT WHEEL ──────────────────────────────────────
    canvas.drawCircle(Offset(w * 0.76, h * 0.80), w * 0.14, wheelOuterPaint);
    canvas.drawCircle(Offset(w * 0.76, h * 0.80), w * 0.09, wheelInnerPaint);
    canvas.drawCircle(Offset(w * 0.76, h * 0.80), w * 0.03,
        Paint()..color = const Color(0xFF424242));

    // ── DELIVERY BOX (yellow/orange) ────────────────────
    final boxPaint = Paint()..color = const Color(0xFFFFCA28);
    final boxDarkPaint = Paint()..color = const Color(0xFFFFB300);
    final boxShadowPaint = Paint()..color = const Color(0xFFFF8F00);

    // Box body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.30, w * 0.26, h * 0.26),
        const Radius.circular(4),
      ),
      boxPaint,
    );

    // Box cross lines
    final crossPaint = Paint()
      ..color = const Color(0xFFFF8F00)
      ..strokeWidth = w * 0.012
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(w * 0.04, h * 0.30),
      Offset(w * 0.30, h * 0.56),
      crossPaint,
    );
    canvas.drawLine(
      Offset(w * 0.30, h * 0.30),
      Offset(w * 0.04, h * 0.56),
      crossPaint,
    );

    // Box top flap
    final flapPath = Path()
      ..moveTo(w * 0.04, h * 0.30)
      ..lineTo(w * 0.17, h * 0.24)
      ..lineTo(w * 0.30, h * 0.30)
      ..lineTo(w * 0.17, h * 0.36)
      ..close();
    canvas.drawPath(flapPath, boxDarkPaint);

    // ── RIDER BODY ───────────────────────────────────────

    // Legs (blue jeans)
    final legPaint = Paint()..color = const Color(0xFF1565C0);

    // Upper leg
    final upperLeg = Path()
      ..moveTo(w * 0.38, h * 0.58)
      ..quadraticBezierTo(w * 0.50, h * 0.56, w * 0.56, h * 0.62)
      ..lineTo(w * 0.52, h * 0.66)
      ..quadraticBezierTo(w * 0.46, h * 0.62, w * 0.36, h * 0.64)
      ..close();
    canvas.drawPath(upperLeg, legPaint);

    // Lower leg
    final lowerLeg = Path()
      ..moveTo(w * 0.54, h * 0.62)
      ..quadraticBezierTo(w * 0.60, h * 0.68, w * 0.58, h * 0.76)
      ..lineTo(w * 0.52, h * 0.76)
      ..quadraticBezierTo(w * 0.52, h * 0.68, w * 0.50, h * 0.64)
      ..close();
    canvas.drawPath(lowerLeg, legPaint);

    // Shoe (red)
    final shoePaint = Paint()..color = const Color(0xFFE53935);
    final shoePath = Path()
      ..moveTo(w * 0.50, h * 0.75)
      ..quadraticBezierTo(w * 0.54, h * 0.74, w * 0.62, h * 0.76)
      ..lineTo(w * 0.62, h * 0.80)
      ..lineTo(w * 0.50, h * 0.80)
      ..close();
    canvas.drawPath(shoePath, shoePaint);

    // Shoe sole (white)
    final solePaint = Paint()..color = Colors.white;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.50, h * 0.79, w * 0.12, h * 0.02),
      solePaint,
    );

    // Torso (red shirt)
    final shirtPaint = Paint()..color = const Color(0xFFE53935);
    final torsoPath = Path()
      ..moveTo(w * 0.36, h * 0.36)
      ..quadraticBezierTo(w * 0.44, h * 0.32, w * 0.52, h * 0.34)
      ..lineTo(w * 0.58, h * 0.56)
      ..quadraticBezierTo(w * 0.50, h * 0.60, w * 0.38, h * 0.58)
      ..close();
    canvas.drawPath(torsoPath, shirtPaint);

    // Arm (skin tone)
    final skinPaint = Paint()..color = const Color(0xFFFFCC80);
    final armPath = Path()
      ..moveTo(w * 0.48, h * 0.40)
      ..quadraticBezierTo(w * 0.58, h * 0.38, w * 0.66, h * 0.44)
      ..lineTo(w * 0.64, h * 0.48)
      ..quadraticBezierTo(w * 0.56, h * 0.44, w * 0.46, h * 0.46)
      ..close();
    canvas.drawPath(armPath, skinPaint);

    // ── HEAD ─────────────────────────────────────────────

    // Neck
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.42, h * 0.22, w * 0.08, h * 0.10),
        const Radius.circular(4),
      ),
      skinPaint,
    );

    // Face
    canvas.drawCircle(Offset(w * 0.46, h * 0.18), w * 0.10, skinPaint);

    // Helmet (dark)
    final helmetDarkPaint = Paint()..color = const Color(0xFF212121);
    final helmetPath = Path()
      ..moveTo(w * 0.36, h * 0.17)
      ..quadraticBezierTo(w * 0.36, h * 0.06, w * 0.46, h * 0.06)
      ..quadraticBezierTo(w * 0.58, h * 0.06, w * 0.58, h * 0.17)
      ..close();
    canvas.drawPath(helmetPath, helmetDarkPaint);

    // Helmet cap (red)
    final helmetRedPaint = Paint()..color = const Color(0xFFE53935);
    final capPath = Path()
      ..moveTo(w * 0.34, h * 0.16)
      ..quadraticBezierTo(w * 0.34, h * 0.10, w * 0.46, h * 0.10)
      ..quadraticBezierTo(w * 0.60, h * 0.10, w * 0.60, h * 0.16)
      ..lineTo(w * 0.62, h * 0.20)
      ..lineTo(w * 0.34, h * 0.20)
      ..close();
    canvas.drawPath(capPath, helmetRedPaint);

    // Cap brim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.55, h * 0.19, w * 0.10, h * 0.03),
        const Radius.circular(2),
      ),
      helmetRedPaint,
    );

    // Eye
    final eyePaint = Paint()..color = const Color(0xFF424242);
    canvas.drawCircle(Offset(w * 0.52, h * 0.18), w * 0.015, eyePaint);

    // Smile
    final smilePaint = Paint()
      ..color = const Color(0xFF795548)
      ..strokeWidth = w * 0.012
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.20),
          width: w * 0.06,
          height: w * 0.04),
      0,
      pi,
      false,
      smilePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── DELIVERY RIDER WIDGET ──────────────────────────────────────

class DeliveryRiderWidget extends StatelessWidget {
  final double width;
  final double height;

  const DeliveryRiderWidget({
    super.key,
    this.width = 200,
    this.height = 160,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: DeliveryRiderPainter(),
    );
  }
}