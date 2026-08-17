

// import 'package:flutter/material.dart';

// class AppTextStyles {
//   static const heading = TextStyle(
//     fontSize: 22,
//     fontWeight: FontWeight.bold,
//   );

//   static const title = TextStyle(
//     fontSize: 18,
//     fontWeight: FontWeight.w700,
//   );

//   static const body = TextStyle(
//     fontSize: 14,
//   );

//   static const caption = TextStyle(
//     fontSize: 12,
//   );
// }



// shared/widgets/app_text_style.dart
import 'package:flutter/material.dart';

class AppTextStyles {
  const AppTextStyles._();

  static TextStyle heading = const TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
  );

  static TextStyle title = const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );

  static TextStyle body = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );

  static TextStyle caption = const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: Colors.grey,
  );

  static TextStyle button = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  static TextStyle small = const TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
  );

  static TextStyle large = const TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
  );
}