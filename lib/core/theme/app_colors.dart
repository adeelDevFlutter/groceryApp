import 'package:flutter/material.dart';

class AppColors {
  AppColors._();


static const primary = Color(0xFF4CAF50);
static const secondary = Color(0xFFFF9800);

static const success = Color(0xFF43A047);
static const warning = Color(0xFFFFA000);
static const error = Color(0xFFE53935);

  // ── Brand ───────────────────────────────────────────
  static const primaryDark    = Color(0xFF2E7D32);
  static const primaryLight   = Color(0xFF81C784);
  static const primarySurface = Color(0xFFE8F5E9);

  // ── FIX 27 (muse branch): CONTRAST ────────────────────
  // Safed text on primary green (0xFF4CAF50) sirf 2.78:1 tha
  // (WCAG 4.5:1 chahiye) — buttons/snackbar par safed text
  // halka parta tha. Is liye safed text wali jagah par
  // primaryButton (primaryDark 0xFF2E7D32, ~5.2:1) use karo;
  // `primary` brand green icons/accents ke liye waisa hi hai.
  static const primaryButton = Color(0xFF2E7D32);

  // Offline banner (orange 0xFFFF9800) par safed text 2.16:1
  // tha — banner par gehra text use karo (~6.7:1).
  static const textOnOrange = Color(0xFF1A1A2E);

  // Caption grey (0xFF9E9E9E) white par 2.68:1 tha — halka,
  // parhna mushkil. Light mode mein 0xFF616161 (~5.9:1),
  // dark mode mein 0xFFBDBDBD (dark card par ~8.9:1).
  static const captionLight = Color(0xFF616161);
  static const captionDark = Color(0xFFBDBDBD);

  // ── Accent ──────────────────────────────────────────
  static const orange         = Color(0xFFFF7043);
  static const orangeSurface  = Color(0xFFFFF3E0);
  static const purple         = Color(0xFF7C4DFF);
  static const red            = Color(0xFFE53935);
  static const redSurface     = Color(0xFFFFEBEE);
  static const amber          = Color(0xFFFFB300);

  // ── Neutral — Light ─────────────────────────────────

  static const surfaceLight     = Color(0xFFFFFFFF);
  static const cardLight        = Color(0xFFFFFFFF);
  static const borderLight      = Color(0xFFE0E0E0);
  static const dividerLight     = Color(0xFFF0F0F0);

  // ── Neutral — Dark ──────────────────────────────────

  static const surfaceDark      = Color(0xFF1E1E1E);
  static const cardDark         = Color(0xFF252525);
  static const borderDark       = Color(0xFF2E2E2E);
  static const dividerDark      = Color(0xFF2A2A2A);

  // ── Text — Light ────────────────────────────────────
  static const textPrimaryLight   = Color(0xFF1A1A2E);
  static const textSecondaryLight = Color(0xFF6B7280);
  static const textHintLight      = Color(0xFFADB5BD);

  // ── Text — Dark ─────────────────────────────────────
  static const textPrimaryDark    = Color(0xFFF5F5F5);
  static const textSecondaryDark  = Color(0xFF9E9E9E);
  static const textHintDark       = Color(0xFF616161);

  // ── Shadows ─────────────────────────────────────────
  static const shadowLight = Color(0x0D000000); // black 5%
  static const shadowMedium = Color(0x1A000000); // black 10%


  // Text colors
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  // FIX 27: pehle 0xFF9CA3AF tha (white par ~2.5:1) — gehara karo.
  static const Color textLight = Color(0xFF6B7280);
  
  // Background colors
  static const Color backgroundLight = Color(0xFFF2F5F0);
  static const Color backgroundDark = Color(0xFF121212);
  
  // Star color
  static const Color star = Color(0xFFFFC107);
  
  // Discount/Favourite colors
  static const Color favRed = Color(0xFFEF5350);
  static const Color discountGreen = Color(0xFF2E7D32);

}