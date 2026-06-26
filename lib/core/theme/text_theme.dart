import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// All text styles reference the same font family (Poppins).
/// Use [AppText] everywhere instead of hardcoding TextStyle.
class AppText {
  AppText._();

  static TextStyle _base({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.poppins(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  // ── Display ─────────────────────────────────────────
  static TextStyle displayLarge({Color? color}) =>
      _base(size: 28, weight: FontWeight.w800, color: color, height: 1.2);

  static TextStyle displayMedium({Color? color}) =>
      _base(size: 24, weight: FontWeight.w800, color: color, height: 1.2);

  static TextStyle displaySmall({Color? color}) =>
      _base(size: 20, weight: FontWeight.w800, color: color, height: 1.3);

  // ── Headlines ────────────────────────────────────────
  static TextStyle headlineLarge({Color? color}) =>
      _base(size: 18, weight: FontWeight.w700, color: color);

  static TextStyle headlineMedium({Color? color}) =>
      _base(size: 16, weight: FontWeight.w700, color: color);

  static TextStyle headlineSmall({Color? color}) =>
      _base(size: 14, weight: FontWeight.w700, color: color);

  // ── Body ─────────────────────────────────────────────
  static TextStyle bodyLarge({Color? color}) =>
      _base(size: 16, weight: FontWeight.w400, color: color, height: 1.5);

  static TextStyle bodyMedium({Color? color}) =>
      _base(size: 14, weight: FontWeight.w400, color: color, height: 1.5);

  static TextStyle bodySmall({Color? color}) =>
      _base(size: 12, weight: FontWeight.w400, color: color, height: 1.5);

  // ── Label ────────────────────────────────────────────
  static TextStyle labelLarge({Color? color}) =>
      _base(size: 13, weight: FontWeight.w600, color: color);

  static TextStyle labelMedium({Color? color}) =>
      _base(size: 11, weight: FontWeight.w600, color: color,
            letterSpacing: 0.3);

  static TextStyle labelSmall({Color? color}) =>
      _base(size: 10, weight: FontWeight.w500, color: color,
            letterSpacing: 0.5);

  // ── Button ───────────────────────────────────────────
  static TextStyle button({Color? color}) =>
      _base(size: 15, weight: FontWeight.w700, color: color);

  static TextStyle buttonSmall({Color? color}) =>
      _base(size: 13, weight: FontWeight.w700, color: color);

  // ── Price ────────────────────────────────────────────
  static TextStyle price({Color? color}) =>
      _base(size: 16, weight: FontWeight.w800,
            color: color ?? AppColors.primary);

  static TextStyle priceSmall({Color? color}) =>
      _base(size: 13, weight: FontWeight.w700,
            color: color ?? AppColors.primary);
}