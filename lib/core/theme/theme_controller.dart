import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/hive_service.dart';
import '../constants/app_constants.dart';

final themeProvider = StateNotifierProvider<ThemeController, ThemeMode>((ref) {
  return ThemeController();
});

class ThemeController extends StateNotifier<ThemeMode> {
  ThemeController() : super(_loadTheme());

  static ThemeMode _loadTheme() {
    final box = HiveService.themeBox;
    final stored = box.get(AppConstants.themeKey, defaultValue: 'light') as String;
    return stored == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  void toggleTheme() {
    if (state == ThemeMode.light) {
      state = ThemeMode.dark;
      HiveService.themeBox.put(AppConstants.themeKey, 'dark');
    } else {
      state = ThemeMode.light;
      HiveService.themeBox.put(AppConstants.themeKey, 'light');
    }
  }

  bool get isDark => state == ThemeMode.dark;
}
