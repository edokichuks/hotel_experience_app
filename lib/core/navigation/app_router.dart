import 'package:flutter/material.dart';

/// Application routing configuration.
///
/// This class manages all navigation routes in the application.
/// Routes will be added as screens are implemented.
class AppRouter {
  AppRouter._(); // Private constructor to prevent instantiation

  // Route names
  static const String splash = '/';
  static const String home = '/home';

  /// Generate routes based on route settings
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        // TODO: Replace with actual splash screen when implemented
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
        );

      case home:
        // TODO: Replace with actual home screen when implemented
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Home Screen'))),
        );

      default:
        // 404 page
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Page not found'))),
        );
    }
  }

  /// Handle unknown routes
  static Route<dynamic>? onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) =>
          const Scaffold(body: Center(child: Text('Page not found'))),
    );
  }
}
