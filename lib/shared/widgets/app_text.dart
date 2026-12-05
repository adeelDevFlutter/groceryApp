import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text_style.dart';

class AppText extends StatelessWidget {
  final String text;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final double? height;
  final TextDecoration? decoration;
  final TextStyle? style;
  final bool isHeading;
  final bool isTitle;
  final bool isBody;
  final bool isCaption;
  final bool isButton;

  const AppText(
    this.text, {
    super.key,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.height,
    this.decoration,
    this.style,
    this.isHeading = false,
    this.isTitle = false,
    this.isBody = false,
    this.isCaption = false,
    this.isButton = false,
  });

  // FIX 26: Urdu/Arabic script ki pehchan — in haroof par Noto
  // Nastaliq Urdu font lagta hai (neeche build mein).
  static final _arabicScript = RegExp(
    r'[\u0600-\u06FF\u0750-\u077F\uFB50-\uFDFF\uFE70-\uFEFF]',
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Get base style from theme or predefined styles
    TextStyle baseStyle;
    if (isHeading) {
      baseStyle = theme.textTheme.headlineSmall ?? AppTextStyles.heading;
    } else if (isTitle) {
      baseStyle = theme.textTheme.titleLarge ?? AppTextStyles.title;
    } else if (isBody) {
      baseStyle = theme.textTheme.bodyMedium ?? AppTextStyles.body;
    } else if (isCaption) {
      baseStyle = theme.textTheme.bodySmall ?? AppTextStyles.caption;
    } else if (isButton) {
      baseStyle = theme.textTheme.labelLarge ?? const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      );
    } else {
      baseStyle = style ?? AppTextStyles.body;
    }

    // Merge with custom style
    final mergedStyle = baseStyle.merge(TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? theme.colorScheme.onSurface,
      height: height,
      decoration: decoration,
    ));

    // FIX 26: Urdu text ho to Noto Nastaliq Urdu lagao (Google
    // Fonts — pehli dafa download hokar cache, phir offline).
    // Nastaliq ki line height zyada hoti hai (1.9), warna text
    // kat jata hai; caller ne height di ho to wahi rakho.
    // Roman Urdu / English par Poppins hi rehta hai.
    final displayStyle = _arabicScript.hasMatch(text)
        ? GoogleFonts.notoNastaliqUrdu(
            fontSize: mergedStyle.fontSize,
            fontWeight: mergedStyle.fontWeight,
            color: mergedStyle.color,
            height: height ?? 1.9,
            letterSpacing: mergedStyle.letterSpacing,
            decoration: mergedStyle.decoration,
          )
        : mergedStyle;

    return Text(
      text,
      style: displayStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}