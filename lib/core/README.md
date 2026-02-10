# Core Layer

The core layer contains application-wide configurations and definitions that are used throughout the entire application.

## Structure

- **configs/**: General app configurations
- **constants/**: Application constants, environment variables, and API endpoints
- **navigation/**: Routing and navigation setup
- **theme/**: UI theming including colors, text styles, and component themes

## Usage

### Theme
Access theme properties using extensions:
```dart
// Color scheme
Container(color: context.colorScheme.primary)

// Text styles
Text('Hello', style: context.textTheme.headlineMedium)
```

### Constants
```dart
import 'package:hotel_experience_app/core/constants/app_constants.dart';

final timeout = AppConstants.connectionTimeout;
```

### Navigation
Routes are defined in `navigation/app_router.dart` and will be expanded as screens are implemented.
