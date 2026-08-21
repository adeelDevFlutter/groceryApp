// import 'package:flutter/material.dart';
// import 'package:grocery_app/core/constants/app_colors.dart';


// class AppTheme {
//   ThemeData lightTheme = ThemeData(
//   brightness: Brightness.light,

//   scaffoldBackgroundColor: const Color(0xFFF2F5F0),

//   cardColor: Colors.white,

//   colorScheme: ColorScheme.light(
//     primary: AppColors.primary,
//     secondary: AppColors.secondary,
//   ),
// );

// ThemeData darkTheme = ThemeData(
//   brightness: Brightness.dark,

//   scaffoldBackgroundColor: const Color(0xFF121212),

//   cardColor: const Color(0xFF1E1E1E),

//   colorScheme: ColorScheme.dark(
//     primary: AppColors.primary,
//     secondary: AppColors.secondary,
//   ),
// );
// }



// core/theme/app_theme.dart
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:grocery_app/core/constants/app_colors.dart';
// import 'package:grocery_app/core/theme/app_colors.dart';
// import 'package:grocery_app/shared/widgets/app_text_style.dart';

// class AppTheme {
//   ThemeData lightTheme = ThemeData(
//     brightness: Brightness.light,
//     scaffoldBackgroundColor: const Color(0xFFF2F5F0),
//     cardColor: Colors.white,
    
//     colorScheme: const ColorScheme.light(
//       primary: AppColors.primary,
//       secondary: AppColors.secondary,
//       surface: Colors.white,
//       onSurface: Color(0xFF1A1A2E),
//       onPrimary: Colors.white,
//       onSecondary: Colors.white,
//     ),

//     // Text themes
//     textTheme:  TextTheme(
//       headlineSmall: AppTextStyles.heading,
//       titleLarge: AppTextStyles.title,
//       bodyMedium: AppTextStyles.body,
//       bodySmall: AppTextStyles.caption,
//       labelLarge: AppTextStyles.button,
//     ),

//     appBarTheme: const AppBarTheme(
//       backgroundColor: Colors.transparent,
//       elevation: 0,
//       centerTitle: true,
//       systemOverlayStyle: SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: Brightness.dark,
//       ),
//     ),

//     inputDecorationTheme: InputDecorationTheme(
//       filled: true,
//       fillColor: Colors.white,
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide.none,
//       ),
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//     ),
//   );

//   ThemeData darkTheme = ThemeData(
//     brightness: Brightness.dark,
//     scaffoldBackgroundColor: const Color(0xFF121212),
//     cardColor: const Color(0xFF1E1E1E),
    
//     colorScheme: const ColorScheme.dark(
//       primary: AppColors.primary,
//       secondary: AppColors.secondary,
//       surface: Color(0xFF1E1E1E),
//       onSurface: Colors.white,
//       onPrimary: Colors.white,
//       onSecondary: Colors.white,
//     ),

//     textTheme: TextTheme(
//       headlineSmall: AppTextStyles.heading,
//       titleLarge: AppTextStyles.title,
//       bodyMedium: AppTextStyles.body,
//       bodySmall: AppTextStyles.caption,
//       labelLarge: AppTextStyles.button,
//     ),

//     appBarTheme: const AppBarTheme(
//       backgroundColor: Colors.transparent,
//       elevation: 0,
//       centerTitle: true,
//       systemOverlayStyle: SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: Brightness.light,
//       ),
//     ),

//     inputDecorationTheme: InputDecorationTheme(
//       filled: true,
//       fillColor: const Color(0xFF2A2A2A),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide.none,
//       ),
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//     ),
//   );
// }



import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text_style.dart';

class AppTheme {
  final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF2F5F0),
    cardColor: Colors.white,

    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: Colors.white,
      onSurface: Color(0xFF1A1A2E),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
    ),

    textTheme: TextTheme(
      headlineSmall: AppTextStyles.heading,
      titleLarge: AppTextStyles.title,
      bodyMedium: AppTextStyles.body,
      bodySmall: AppTextStyles.caption,
      labelLarge: AppTextStyles.button,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(12),
        ),
        borderSide: BorderSide.none,
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
    ),
  );

  final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF121212),
    cardColor: const Color(0xFF1E1E1E),

    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: Color(0xFF1E1E1E),
      onSurface: Colors.white,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
    ),

    textTheme: TextTheme(
      headlineSmall: AppTextStyles.heading,
      titleLarge: AppTextStyles.title,
      bodyMedium: AppTextStyles.body,
      bodySmall: AppTextStyles.caption,
      labelLarge: AppTextStyles.button,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Color(0xFF2A2A2A),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(12),
        ),
        borderSide: BorderSide.none,
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
    ),
  );
}