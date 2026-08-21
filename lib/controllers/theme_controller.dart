import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

enum AppThemeMode {
  system,
  light,
  dark,
}

class ThemeController extends GetxController {
  static const String _themeKey = 'app_theme_mode';

  final GetStorage _storage = GetStorage();

  final Rx<AppThemeMode> themeMode = AppThemeMode.system.obs;

  @override
  void onInit() {
    super.onInit();
    _loadTheme();
  }

  // ─────────────────────────────────────────────
  // LOAD SAVED THEME
  // ─────────────────────────────────────────────

  void _loadTheme() {
    final String? savedTheme = _storage.read<String>(_themeKey);

    switch (savedTheme) {
      case 'light':
        themeMode.value = AppThemeMode.light;
        break;

      case 'dark':
        themeMode.value = AppThemeMode.dark;
        break;

      case 'system':
      default:
        themeMode.value = AppThemeMode.system;
        break;
    }
  }

  // ─────────────────────────────────────────────
  // GET FLUTTER THEME MODE
  // ─────────────────────────────────────────────

  ThemeMode get flutterThemeMode {
    switch (themeMode.value) {
      case AppThemeMode.light:
        return ThemeMode.light;

      case AppThemeMode.dark:
        return ThemeMode.dark;

      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  // ─────────────────────────────────────────────
  // CHANGE THEME
  // ─────────────────────────────────────────────

  Future<void> setTheme(AppThemeMode mode) async {
    themeMode.value = mode;

    await _storage.write(
      _themeKey,
      mode.name,
    );

    update();
  }

  // ─────────────────────────────────────────────
  // SHORTCUTS
  // ─────────────────────────────────────────────

  Future<void> setSystemTheme() async {
    await setTheme(AppThemeMode.system);
  }

  Future<void> setLightTheme() async {
    await setTheme(AppThemeMode.light);
  }

  Future<void> setDarkTheme() async {
    await setTheme(AppThemeMode.dark);
  }

  // ─────────────────────────────────────────────
  // CURRENT STATE
  // ─────────────────────────────────────────────

  bool get isSystem {
    return themeMode.value == AppThemeMode.system;
  }

  bool get isLight {
    return themeMode.value == AppThemeMode.light;
  }

  bool get isDark {
    return themeMode.value == AppThemeMode.dark;
  }
}