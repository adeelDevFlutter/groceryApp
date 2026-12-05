import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grocery_app/core/theme/app_colors.dart';

// FIX 26 (muse branch): Poppins asal mein lagao — pehle ye styles
// plain TextStyle the (koi fontFamily nahi), is liye screen par
// system font (Roboto) dikhta tha, jabke text_theme.dart mein
// Poppins define tha. Ab har style GoogleFonts.poppins se banti
// hai (Poppins only).
//
// FIX 29: yahan se `fontFamilyFallback` hata diya — is project ki
// Flutter / google_fonts version mein GoogleFonts.poppins par ye
// named parameter maujood nahi hai (`flutter analyze` error tha).
// Urdu font is liye yahan se NAHI gaya: AppText widget (Fix 26)
// Urdu/Arabic haroof dekh kar fontFamily ko Noto Nastaliq Urdu
// par switch karta hai — wo fallback parameter istemal nahi karta,
// is liye wo waisa hi kaam karta rahega. Yahan se guzarne wale
// Urdu text par system font fallback se Urdu glyphs dikhenge,
// jo Fix 26 se pehle bhi aisa hi tha.
//
// NOTE: ye `static get` hain (const nahi) kyunke GoogleFonts
// runtime par font load karta hai — ThemeData non-const hai, is
// liye ye wahan bhi theek chalte hain.

class AppTextStyles {
  const AppTextStyles._();

  static TextStyle get heading => GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
      );

  static TextStyle get title => GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      );

  static TextStyle get body => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.5,
      );

  static TextStyle get caption => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        // FIX 27: pehle Colors.grey (white par 2.68:1) — ab
        // captionLight 0xFF616161 (~5.9:1). Dark mode mein
        // AppText caption ko captionDark se override karta hai.
        color: AppColors.captionLight,
      );

  static TextStyle get button => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      );

  static TextStyle get small => GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get large => GoogleFonts.poppins(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      );
}
