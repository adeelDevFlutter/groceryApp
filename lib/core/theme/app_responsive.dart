// lib/core/theme/app_responsive.dart
//
// FIX 25 (muse branch): responsive grid helper — EK jagah, har grid
// mein wahi logic, taaki har size par columns theek hon.
// - Chhota phone (< 600px): 2 columns (jaisa pehle tha)
// - Bara phone / chhota tablet (600–899px): 3 columns
// - Tablet (900px+): 4 columns
//
// Portrait-only lock ko chheda nahi gaya. Koi nayi dependency
// nahi — sirf MediaQuery. Koi exception nahi aani chahiye:
// width kabhi 0/negative nahi hoti, aur har method mein default
// value hai.

import 'package:flutter/material.dart';

class AppResponsive {
  AppResponsive._();

  /// Screen width ke hisab se product grid ke columns.
  static int gridColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  /// Product card ka aspect ratio — bari screen par card zyada
  /// chaura hota hai to ratio thora barhao taaki card zyada
  /// lamba na lage (phone par wahi 0.75 jo pehle tha).
  static double gridAspectRatio(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 900) return 0.85;
    if (width >= 600) return 0.8;
    return 0.75;
  }

  /// Category tiles ka aspect ratio (phone par 1.1, jaisa pehle).
  static double categoryAspectRatio(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 900) return 1.25;
    if (width >= 600) return 1.15;
    return 1.1;
  }

  /// Tablet ya bara phone hai ya nahi (layout faislon ke liye).
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 600;
}
