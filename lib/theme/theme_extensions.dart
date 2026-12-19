import 'package:flutter/material.dart';


extension AppThemeExtension on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
}