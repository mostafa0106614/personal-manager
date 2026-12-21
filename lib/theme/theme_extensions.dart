import 'package:flutter/material.dart';
import 'package:test1/theme/app_theme.dart';

extension AppThemeExtension on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
  Color get successColor => colors.brightness == Brightness.dark
      ? AppTheme.darkSuccessColor : AppTheme.successColor;
  Color get warningColor => colors.brightness == Brightness.dark
      ? AppTheme.darkWarningColor : AppTheme.warningColor;
}
