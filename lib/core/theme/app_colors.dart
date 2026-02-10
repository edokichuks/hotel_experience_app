import 'package:flutter/material.dart';

/// Application color scheme definitions for light and dark modes.
///
/// This class provides semantic color naming following Material Design 3
/// guidelines. Colors are organized by their purpose rather than their
/// visual characteristics.
class AppColors {
  AppColors._(); // Private constructor to prevent instantiation

  // Primary Colors
  static const Color primaryLight = Color(0xFF1E88E5);
  static const Color primaryDark = Color(0xFF90CAF9);
  static const Color onPrimaryLight = Color(0xFFFFFFFF);
  static const Color onPrimaryDark = Color(0xFF003258);

  // Secondary Colors
  static const Color secondaryLight = Color(0xFF26A69A);
  static const Color secondaryDark = Color(0xFF80CBC4);
  static const Color onSecondaryLight = Color(0xFFFFFFFF);
  static const Color onSecondaryDark = Color(0xFF003D36);

  // Background Colors
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color onBackgroundLight = Color(0xFF1A1A1A);
  static const Color onBackgroundDark = Color(0xFFE1E1E1);

  // Surface Colors
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color onSurfaceLight = Color(0xFF1A1A1A);
  static const Color onSurfaceDark = Color(0xFFE1E1E1);

  // Error Colors
  static const Color errorLight = Color(0xFFD32F2F);
  static const Color errorDark = Color(0xFFEF5350);
  static const Color onErrorLight = Color(0xFFFFFFFF);
  static const Color onErrorDark = Color(0xFF000000);

  // Additional Semantic Colors
  static const Color successLight = Color(0xFF388E3C);
  static const Color successDark = Color(0xFF66BB6A);
  static const Color warningLight = Color(0xFFF57C00);
  static const Color warningDark = Color(0xFFFFB74D);
  static const Color infoLight = Color(0xFF1976D2);
  static const Color infoDark = Color(0xFF64B5F6);

  // Neutral Colors
  static const Color dividerLight = Color(0xFFE0E0E0);
  static const Color dividerDark = Color(0xFF424242);
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowDark = Color(0x3D000000);

  /// Light color scheme
  static ColorScheme get lightColorScheme => const ColorScheme(
    brightness: Brightness.light,
    primary: primaryLight,
    onPrimary: onPrimaryLight,
    secondary: secondaryLight,
    onSecondary: onSecondaryLight,
    error: errorLight,
    onError: onErrorLight,
    surface: surfaceLight,
    onSurface: onSurfaceLight,
  );

  /// Dark color scheme
  static ColorScheme get darkColorScheme => const ColorScheme(
    brightness: Brightness.dark,
    primary: primaryDark,
    onPrimary: onPrimaryDark,
    secondary: secondaryDark,
    onSecondary: onSecondaryDark,
    error: errorDark,
    onError: onErrorDark,
    surface: surfaceDark,
    onSurface: onSurfaceDark,
  );
}
