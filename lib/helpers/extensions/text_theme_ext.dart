import 'package:flutter/material.dart';

/// Extension on BuildContext to easily access text theme styles.
///
/// Provides convenient shortcuts to access TextTheme without
/// repeatedly calling Theme.of(context).textTheme.
extension TextThemeExtension on BuildContext {
  /// Returns the current TextTheme from the theme.
  ///
  /// Usage:
  /// ```dart
  /// Text(
  ///   'Hello',
  ///   style: context.textTheme.headlineMedium,
  /// )
  /// ```
  TextTheme get textTheme => Theme.of(this).textTheme;

  // Convenience getters for commonly used text styles

  /// Display large text style (57sp)
  TextStyle? get displayLarge => textTheme.displayLarge;

  /// Display medium text style (45sp)
  TextStyle? get displayMedium => textTheme.displayMedium;

  /// Display small text style (36sp)
  TextStyle? get displaySmall => textTheme.displaySmall;

  /// Headline large text style (32sp)
  TextStyle? get headlineLarge => textTheme.headlineLarge;

  /// Headline medium text style (28sp)
  TextStyle? get headlineMedium => textTheme.headlineMedium;

  /// Headline small text style (24sp)
  TextStyle? get headlineSmall => textTheme.headlineSmall;

  /// Title large text style (22sp)
  TextStyle? get titleLarge => textTheme.titleLarge;

  /// Title medium text style (16sp)
  TextStyle? get titleMedium => textTheme.titleMedium;

  /// Title small text style (14sp)
  TextStyle? get titleSmall => textTheme.titleSmall;

  /// Body large text style (16sp)
  TextStyle? get bodyLarge => textTheme.bodyLarge;

  /// Body medium text style (14sp)
  TextStyle? get bodyMedium => textTheme.bodyMedium;

  /// Body small text style (12sp)
  TextStyle? get bodySmall => textTheme.bodySmall;

  /// Label large text style (14sp)
  TextStyle? get labelLarge => textTheme.labelLarge;

  /// Label medium text style (12sp)
  TextStyle? get labelMedium => textTheme.labelMedium;

  /// Label small text style (11sp)
  TextStyle? get labelSmall => textTheme.labelSmall;
}
