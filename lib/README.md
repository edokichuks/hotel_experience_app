# Hotel Experience App - lib/ Directory

This directory contains all the source code for the Hotel Experience App following clean architecture principles.

## Directory Structure

```
lib/
├── core/                    # Core application configurations
│   ├── configs/            # App-wide configurations
│   ├── constants/          # Constants and environment variables
│   ├── navigation/         # Routing configuration
│   └── theme/              # Theme definitions (colors, text styles)
├── data/                    # Data layer
│   └── repositories/       # Repository implementations
├── di/                      # Dependency injection setup
├── helpers/                 # Utility functions and extensions
│   ├── extensions/         # Dart extensions (theme, size, text)
│   └── utils/              # Utility functions
├── models/                  # Data models
│   ├── api/                # API response models
│   └── local/              # Local-only models
├── presentation/            # Presentation layer
│   ├── blocs/              # Business logic (Cubits/Blocs)
│   ├── layouts/            # Layout widgets
│   ├── screens/            # Screen/page widgets
│   └── widgets/            # Reusable global widgets
├── services/                # Service layer
└── main.dart                # Application entry point
```

## Architecture Layers

### Core Layer
Contains application-wide configurations including theme, navigation, and constants. These are foundational elements used throughout the app.

### Data Layer
Implements repositories that abstract data sources. Repositories provide a clean API for accessing data from various sources (API, local database, cache).

### Presentation Layer
Contains UI components organized by:
- **Blocs/Cubits**: State management and business logic
- **Screens**: Full-page views
- **Widgets**: Reusable UI components
- **Layouts**: Common layout patterns

### Services Layer
Platform-specific services and third-party integrations.

### Helpers
Utility functions and extensions that make development easier and code more readable.

## Code Conventions

Please refer to `code conventions and folder structure.md` in the project root for detailed coding standards and best practices.

## Getting Started

1. Ensure all dependencies are installed: `flutter pub get`
2. Generate code (when using code generation): `flutter pub run build_runner build`
3. Run the app: `flutter run`
