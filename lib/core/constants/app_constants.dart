/// Application-wide constants and configuration values.
///
/// This file contains constants used throughout the application including
/// API endpoints, app metadata, default values, and environment configuration.
class AppConstants {
  AppConstants._(); // Private constructor to prevent instantiation

  // App Metadata
  static const String appName = 'Hotel Experience';
  static const String appVersion = '1.0.0';

  // API Configuration (placeholder - update with actual values)
  static const String baseUrl = 'https://api.example.com';
  static const String apiVersion = 'v1';

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // UI Constants
  static const double defaultBorderRadius = 12.0;
  static const double defaultPadding = 16.0;
  static const double defaultSpacing = 8.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
}
