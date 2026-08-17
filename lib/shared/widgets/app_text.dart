// import 'package:flutter/material.dart';
// import 'package:grocery_app/shared/widgets/app_text_style.dart';

// class AppText extends StatelessWidget {
//   final String text;
//   final double? fontSize;
//   final FontWeight? fontWeight;
//   final Color? color;
//   final TextAlign? textAlign;
//   final int? maxLines;
//   final TextOverflow? overflow;
//   final double? height;
//   final TextDecoration? decoration;
//   final TextStyle? style;

//   const AppText(
//     this.text, {
//     super.key,
//     this.fontSize,
//     this.fontWeight,
//     this.color,
//     this.textAlign,
//     this.maxLines,
//     this.overflow,
//     this.height,
//     this.decoration,
//     this.style,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Text(
//       text,style: (style ?? AppTextStyles.body).copyWith(
//         color: color ??
//             Theme.of(context).colorScheme.onSurface,
//     ),
//       textAlign: textAlign,
//       maxLines: maxLines,
//       overflow: overflow,
//       // style: TextStyle(
//       //   fontSize: fontSize ?? 14,
//       //   fontWeight: fontWeight ?? FontWeight.w500,
//       //   color: color ?? Colors.black87,
//       //   height: height,
//       //   decoration: decoration,
//       // ),
//     );
//   }
// }




// shared/widgets/app_text.dart
import 'package:flutter/material.dart';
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

    return Text(
      text,
      style: mergedStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}