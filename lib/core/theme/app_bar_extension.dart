// core/extensions/theme_extensions.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

extension ThemeExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  
  // Get status bar style based on theme brightness
  SystemUiOverlayStyle get statusBarStyle {
    final isDark = theme.brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      // NAV BAR: neeche wali navigation keys ke peeche app ka
      // text na dikhe — bar ka rang screen jaisa, keys ka rang
      // theme ke hisab se.
      systemNavigationBarColor: theme.scaffoldBackgroundColor,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
    );
  }
}