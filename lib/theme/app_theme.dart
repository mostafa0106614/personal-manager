import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF6848CD);
  static const Color successColor = Color(0xFF21834D);
  static const Color warningColor = Color(0xFFB96B12);
  static const Color darkSuccessColor = Color(0xFF79D69D);
  static const Color darkWarningColor = Color(0xFFFFB866);

  static final ColorScheme lightColorScheme = ColorScheme.fromSeed(
    seedColor: primaryColor,
    brightness: Brightness.light,
  ).copyWith(primary: primaryColor, onPrimary: Colors.white);

  static final ColorScheme darkColorScheme = ColorScheme.fromSeed(
    seedColor: primaryColor,
    brightness: Brightness.dark,
  ).copyWith(primary: primaryColor, onPrimary: Colors.white);

  static final ThemeData lightTheme = _buildTheme(lightColorScheme);
  static final ThemeData darkTheme = _buildTheme(darkColorScheme);

  static ThemeData _buildTheme(ColorScheme colors) {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Alexandria',
      colorScheme: colors,
    );
    final dark = colors.brightness == Brightness.dark;
    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontSize: 28, fontWeight: FontWeight.w700,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontSize: 20, fontWeight: FontWeight.w700,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? colors.surface : colors.primary,
        foregroundColor: dark ? colors.onSurface : colors.onPrimary,
        centerTitle: true,
      ),
    );
  }
}
