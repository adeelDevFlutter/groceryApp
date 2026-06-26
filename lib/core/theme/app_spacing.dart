import 'package:flutter/material.dart';

/// Responsive spacing — adapts to screen size.
/// Access via [Spacing] anywhere (no context needed for fixed values).
/// For truly responsive sizes use [Spacing.responsive(context)].
class Spacing {
  Spacing._();

  // ── Base scale (4-pt grid) ───────────────────────────
  static const double xs   = 4;
  static const double sm   = 8;
  static const double md   = 12;
  static const double lg   = 16;
  static const double xl   = 20;
  static const double xxl  = 24;
  static const double xxxl = 32;
  static const double huge = 40;
  static const double giant = 48;

  // ── Common SizedBoxes (vertical) ────────────────────
  static const Widget v4   = SizedBox(height: xs);
  static const Widget v8   = SizedBox(height: sm);
  static const Widget v12  = SizedBox(height: md);
  static const Widget v16  = SizedBox(height: lg);
  static const Widget v20  = SizedBox(height: xl);
  static const Widget v24  = SizedBox(height: xxl);
  static const Widget v32  = SizedBox(height: xxxl);
  static const Widget v40  = SizedBox(height: huge);

  // ── Common SizedBoxes (horizontal) ──────────────────
  static const Widget h4   = SizedBox(width: xs);
  static const Widget h8   = SizedBox(width: sm);
  static const Widget h12  = SizedBox(width: md);
  static const Widget h16  = SizedBox(width: lg);
  static const Widget h20  = SizedBox(width: xl);
  static const Widget h24  = SizedBox(width: xxl);

  // ── Screen padding ───────────────────────────────────
  static const EdgeInsets screenPadding =
      EdgeInsets.symmetric(horizontal: xl);

  static const EdgeInsets screenPaddingAll =
      EdgeInsets.all(xl);

  static const EdgeInsets cardPadding =
      EdgeInsets.all(lg);

  static const EdgeInsets tilePadding =
      EdgeInsets.symmetric(horizontal: lg, vertical: md);

  // ── Responsive helper ────────────────────────────────
  /// Returns a fraction of screen width/height.
  /// e.g. Spacing.responsive(context).w(0.5) = 50% of width
  static _ResponsiveSpacing responsive(BuildContext context) =>
      _ResponsiveSpacing(context);
}

class _ResponsiveSpacing {
  final BuildContext context;
  late final double _width;
  late final double _height;

  _ResponsiveSpacing(this.context) {
    _width  = MediaQuery.sizeOf(context).width;
    _height = MediaQuery.sizeOf(context).height;
  }

  double w(double fraction) => _width * fraction;
  double h(double fraction) => _height * fraction;

  /// Card image height — 28% of screen height
  double get cardImageHeight => _height * 0.28;

  /// Promo banner height — 18% of screen height
  double get promoBannerHeight => _height * 0.18;

  /// Bottom sheet max height — 75%
  double get bottomSheetMax => _height * 0.75;

  /// Horizontal list height — 13%
  double get horizontalListHeight => _height * 0.13;
}