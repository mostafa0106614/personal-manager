import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF6848CD);
  static final ColorScheme lightColorScheme = ColorScheme.fromSeed(
    seedColor: primaryColor,
    brightness: Brightness.light,
  ).copyWith(primary: primaryColor);

  static final ColorScheme darkColorScheme = ColorScheme.fromSeed(
    seedColor: primaryColor,
    brightness: Brightness.dark,
  ).copyWith(primary: primaryColor);

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Alexandria',
    colorScheme: lightColorScheme,
    appBarTheme: AppBarTheme(
      backgroundColor: lightColorScheme.primary,
      foregroundColor: lightColorScheme.onPrimary,
      centerTitle: true,
    ),
  );
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Alexandria',
    colorScheme: darkColorScheme,
    appBarTheme: AppBarTheme(
      backgroundColor: darkColorScheme.surface,
      foregroundColor: darkColorScheme.onSurface,
      centerTitle: true,
    ),
  );
}
