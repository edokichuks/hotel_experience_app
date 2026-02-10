import 'package:flutter/material.dart';

/// Extension on BuildContext to easily access theme-related properties.
///
/// Provides convenient shortcuts to access ColorScheme and brightness
/// without repeatedly calling Theme.of(context).
extension ThemeExtension on BuildContext {
  /// Returns the current ColorScheme from the theme.
  ///
  /// Usage: `context.colorScheme.primary`
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Returns true if the current theme brightness is light.
  ///
  /// Usage: `if (context.isLightMode) { ... }`
  bool get isLightMode => Theme.of(this).brightness == Brightness.light;

  /// Returns true if the current theme brightness is dark.
  ///
  /// Usage: `if (context.isDarkMode) { ... }`
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Returns the current theme's brightness.
  ///
  /// Usage: `context.brightness`
  Brightness get brightness => Theme.of(this).brightness;
}
