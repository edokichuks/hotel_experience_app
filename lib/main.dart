import 'package:flutter/material.dart';
import 'package:hotel_experience_app/core/navigation/app_router.dart';
import 'package:hotel_experience_app/core/theme/app_theme.dart';
import 'package:hotel_experience_app/di/injection.dart';

/// Application entry point.
///
/// Initializes dependency injection and runs the app.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize dependency injection
  await configureDependencies();

  runApp(const HotelExperienceApp());
}

/// Root application widget.
class HotelExperienceApp extends StatelessWidget {
  const HotelExperienceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Experience',
      debugShowCheckedModeBanner: false,

      // Theme configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      // Navigation configuration
      initialRoute: AppRouter.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
      onUnknownRoute: AppRouter.onUnknownRoute,
    );
  }
}
