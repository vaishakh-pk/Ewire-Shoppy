import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

extension BuildContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;

  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;

  /// 0.0 = light theme, 1.0 = dark theme, interpolated during theme animation.
  double get themeBlendFactor {
    final lightBg = AppPalette.light.background;
    final darkBg = AppPalette.dark.background;
    final current = palette.background;
    final lightL = lightBg.computeLuminance();
    final darkL = darkBg.computeLuminance();
    final delta = darkL - lightL;
    if (delta.abs() < 0.001) return isDarkMode ? 1.0 : 0.0;
    return ((current.computeLuminance() - lightL) / delta).clamp(0.0, 1.0);
  }

  Color adaptiveColor(Color light, Color dark) =>
      Color.lerp(light, dark, themeBlendFactor)!;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  bool get isDark => themeBlendFactor > 0.5;

  Color get backgroundColor => palette.background;
  Color get cardColor => palette.card;
  Color get surfaceColor => palette.surface;
  Color get textPrimary => palette.textPrimary;
  Color get textSecondary => palette.textSecondary;
  Color get textHint => palette.textHint;
  Color get borderColor => palette.border;

  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;

  void showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).clearSnackBars();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? theme.colorScheme.error
            : const Color(0xFF10B981),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
