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
  late final AnimationController _rideCtrl;
  late final Animation<double> _rideX;

  late final AnimationController _smokeCtrl;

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
    // Bike seedha bayein se dahine bhagti hai — koi rotation
    // nahi (ghoomne se bike aadha waqt ulti dikhti thi).
    _rideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100));
    // easeInOut: bike foran nazar aaye, darmiyan mein raftaar,
    // aakhir mein nikal jaye. (easeIn se bike pehle aadha waqt
    // screen se bahir rehti thi, phir jhatke se guzar jati thi.)
    _rideX = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _rideCtrl, curve: Curves.easeInOut));

    _smokeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100));

    _textCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _textX = Tween<double>(begin: 1.5, end: 0).animate(
        CurvedAnimation(parent: _textCtrl, curve: Curves.elasticOut));
    _textOpacity = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _textCtrl,
        curve: const Interval(0, 0.4, curve: Curves.easeIn)));

    _taglineCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _taglineOpacity = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _taglineCtrl, curve: Curves.easeIn));
  }

  // FIX (muse branch): the old sequence awaited every animation
  // one after another (300 + 1200 + 100 + 700 + 300 + 250 + 150
  // + 700 + 200 ms) and then waited a fixed 1800 ms more —
  // about 5-6 s on the splash screen. Now all animations run in
  // parallel and the screen leaves after ~1.5 s total. No
  // 1800 ms wait anymore.
  Future<void> _startSequence() async {
    // Bike bhagti hai, peeche dhuwan, phir dhuwain mein se
    // app ka naam dahine se aa kar rukta hai.
    _rideCtrl.forward();
    if (mounted) setState(() => _showSmoke = true);
    _smokeCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;
    setState(() => _showText = true);
    _textCtrl.forward();
    _taglineCtrl.forward();

    // Total splash time ~1.5 s (550 ms upar + 950 ms yahan).
    await Future.delayed(const Duration(milliseconds: 950));
    if (!mounted) return;
    setState(() => _showBike = false);

    final language = Get.find<LanguageController>();

    if (!language.hasSelectedLanguage) {
      await LanguageDialog.show();
    }

    if (!mounted) return;
    final route = AppEntryService.getInitialRoute();

    Get.offAllNamed(route);
  }

  @override
  void dispose() {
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
      
            // ── DELIVERY RIDER ───────────────────────────
            // Seedha bayein se dahine, halka bounce — rotation
            // nahi, road nahi.
            if (_showBike)
              AnimatedBuilder(
                animation: _rideCtrl,
                builder: (context, _) {
                  final bx = -120 +
                      _rideX.value * (size.width + 240);
                  final bob = sin(_rideX.value * pi * 6) * 3;
                  return Positioned(
                    left: bx,
                    top: bikeCenterY + bob,
                    child: const DeliveryRiderWidget(
                      width: 100,
                      height: 80,
                    ),
                  );
                },
              ),

            // ── SMOKE TRAIL ──────────────────────────────
            // Bike ke peeche dhuwain ke gole, aik aik kar ke
            // bante aur ghulte hue — naam inhi mein se aata hai.
            if (_showSmoke)
              AnimatedBuilder(
                animation: _smokeCtrl,
                builder: (context, _) {
                  return Stack(
                    children: [
                      for (int i = 0; i < 5; i++)
                        _smokeTrailPuff(i, size, bikeCenterY, isDark),
                    ],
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

  Widget _smokeTrailPuff(
      int i, Size screen, double bikeY, bool isDark) {
    // Har gola apne waqt par banta hai (bike ke guzarne ke
    // baad), phir phail kar ghul jata hai.
    final start = 0.12 + i * 0.14;
    final t = ((_smokeCtrl.value - start) / 0.45).clamp(0.0, 1.0);
    if (t <= 0) return const SizedBox.shrink();
    final puffSize = 10 + t * 34;
    final opacity = (t < 0.3 ? t / 0.3 : 1 - (t - 0.3) / 0.7) * 0.55;
    return Positioned(
      left: screen.width * (0.14 + i * 0.16) - t * 22,
      top: bikeY + 58 - t * 14,
      child: Opacity(
        opacity: opacity,
        child: Container(
          width: puffSize,
          height: puffSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
          ),
        ),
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