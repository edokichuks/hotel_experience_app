# Presentation Layer

The presentation layer contains all UI components and state management logic following the BLoC pattern with Cubits.

## Structure

- **blocs/**: State management using Cubits (business logic components)
- **layouts/**: Common layout patterns and structures
- **screens/**: Full-page views organized by feature
- **widgets/**: Reusable UI components used across the app

## Organization

### Screens
Each screen should have its own directory under `screens/`:
```
screens/
└── home/
    ├── home_screen.dart
    └── widgets/
        ├── home_header.dart
        └── home_content.dart
```

### Cubits
State management is handled by Cubits, which are lightweight alternatives to Blocs:
```dart
@singleton
class HomeCubit extends Cubit<HomeState> {
  final HomeRepository _repository;

  HomeCubit(this._repository) : super(HomeState.initial());

  Future<void> loadData() async {
    emit(state.copyWith(isLoading: true));
    final data = await _repository.getData();
    emit(state.copyWith(data: data, isLoading: false));
  }
}
```

### Widgets
Global reusable widgets go directly in `widgets/`:
```
widgets/
├── buttons/
│   └── app_button.dart
├── cards/
│   └── app_card.dart
└── inputs/
    └── app_text_field.dart
```

## Best Practices

- Use `StatelessWidget` whenever possible
- Separate business logic into Cubits
- Keep build methods clean and readable
- Extract complex widgets into separate files
- Use extensions for theme and spacing
- Never hardcode colors or text styles
