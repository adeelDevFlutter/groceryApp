import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grocery_app/core/theme/app_colors.dart';

// FIX 26 (muse branch): Poppins asal mein lagao — pehle ye styles
// plain TextStyle the (koi fontFamily nahi), is liye screen par
// system font (Roboto) dikhta tha, jabke text_theme.dart mein
// Poppins define tha. Ab har style GoogleFonts.poppins se banti
// hai; Urdu ke liye fontFamilyFallback mein Noto Nastaliq Urdu /
// Noto Naskh Arabic hain (Google Fonts — pehli dafa istemal par
// download hokar cache hoti hain, phir offline bhi chalti hain).
//
// NOTE: ye `static get` hain (const nahi) kyunke GoogleFonts
// runtime par font load karta hai — ThemeData non-const hai, is
// liye ye wahan bhi theek chalte hain.

class AppTextStyles {
  const AppTextStyles._();

  /// Urdu script ke liye fallback fonts.
  static const List<String> urduFallback = [
    'Noto Nastaliq Urdu',
    'Noto Naskh Arabic',
  ];

  static TextStyle get heading => GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
        fontFamilyFallback: urduFallback,
      );

  static TextStyle get title => GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        fontFamilyFallback: urduFallback,
      );

  static TextStyle get body => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.5,
        fontFamilyFallback: urduFallback,
      );

  static TextStyle get caption => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        // FIX 27: pehle Colors.grey (white par 2.68:1) — ab
        // captionLight 0xFF616161 (~5.9:1). Dark mode mein
        // AppText caption ko captionDark se override karta hai.
        color: AppColors.captionLight,
        fontFamilyFallback: urduFallback,
      );

  static TextStyle get button => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        fontFamilyFallback: urduFallback,
      );

  static TextStyle get small => GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        fontFamilyFallback: urduFallback,
      );

  static TextStyle get large => GoogleFonts.poppins(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        fontFamilyFallback: urduFallback,
      );
}
