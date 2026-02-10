import 'package:flutter/material.dart';

/// Extension on num to create SizedBox widgets for spacing.
///
/// Provides a clean, readable way to add vertical and horizontal spacing
/// in widget trees following the DRY principle.
extension SizedBoxExtension on num {
  /// Creates a SizedBox with the specified height.
  ///
  /// Usage: `16.heightBox` instead of `SizedBox(height: 16)`
  Widget get heightBox => SizedBox(height: toDouble());

  /// Creates a SizedBox with the specified width.
  ///
  /// Usage: `16.widthBox` instead of `SizedBox(width: 16)`
  Widget get widthBox => SizedBox(width: toDouble());
}

/// Extension on num to create EdgeInsets for padding.
///
/// Provides convenient shortcuts for commonly used padding patterns.
extension PaddingExtension on num {
  /// Creates symmetric horizontal padding.
  ///
  /// Usage: `16.hPadding` instead of `EdgeInsets.symmetric(horizontal: 16)`
  EdgeInsets get hPadding => EdgeInsets.symmetric(horizontal: toDouble());

  /// Creates symmetric vertical padding.
  ///
  /// Usage: `16.vPadding` instead of `EdgeInsets.symmetric(vertical: 16)`
  EdgeInsets get vPadding => EdgeInsets.symmetric(vertical: toDouble());

  /// Creates padding on all sides.
  ///
  /// Usage: `16.padding` instead of `EdgeInsets.all(16)`
  EdgeInsets get padding => EdgeInsets.all(toDouble());

  /// Creates padding only on the left side.
  ///
  /// Usage: `16.leftPadding`
  EdgeInsets get leftPadding => EdgeInsets.only(left: toDouble());

  /// Creates padding only on the right side.
  ///
  /// Usage: `16.rightPadding`
  EdgeInsets get rightPadding => EdgeInsets.only(right: toDouble());

  /// Creates padding only on the top side.
  ///
  /// Usage: `16.topPadding`
  EdgeInsets get topPadding => EdgeInsets.only(top: toDouble());

  /// Creates padding only on the bottom side.
  ///
  /// Usage: `16.bottomPadding`
  EdgeInsets get bottomPadding => EdgeInsets.only(bottom: toDouble());
}

/// Extension on BuildContext to get screen dimensions.
///
/// Provides shortcuts to access MediaQuery size properties.
extension MediaQueryExtension on BuildContext {
  /// Returns the screen width.
  ///
  /// Usage: `context.width` instead of `MediaQuery.of(context).size.width`
  double get width => MediaQuery.of(this).size.width;

  /// Returns the screen height.
  ///
  /// Usage: `context.height` instead of `MediaQuery.of(context).size.height`
  double get height => MediaQuery.of(this).size.height;

  /// Returns the screen size.
  ///
  /// Usage: `context.screenSize`
  Size get screenSize => MediaQuery.of(this).size;

  /// Returns the device pixel ratio.
  ///
  /// Usage: `context.devicePixelRatio`
  double get devicePixelRatio => MediaQuery.of(this).devicePixelRatio;

  /// Returns the text scale factor.
  ///
  /// Usage: `context.textScaleFactor`
  double get textScaleFactor => MediaQuery.of(this).textScaler.scale(1.0);

  /// Returns the orientation (portrait or landscape).
  ///
  /// Usage: `context.orientation`
  Orientation get orientation => MediaQuery.of(this).orientation;

  /// Returns true if orientation is portrait.
  ///
  /// Usage: `if (context.isPortrait) { ... }`
  bool get isPortrait => orientation == Orientation.portrait;

  /// Returns true if orientation is landscape.
  ///
  /// Usage: `if (context.isLandscape) { ... }`
  bool get isLandscape => orientation == Orientation.landscape;
}
