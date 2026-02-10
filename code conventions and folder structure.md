# Code Conventions and Folder Structure

This document outlines the coding standards, architectural patterns, and folder structure conventions for the GracePad Flutter application. Following these guidelines ensures code consistency, maintainability, and team collaboration.

---

## Table of Contents

1. [Folder Structure and Architecture](#1-folder-structure-and-architecture)
2. [Dependency Injection](#2-dependency-injection)
3. [Asset Management with flutter_gen](#3-asset-management-with-flutter_gen)
4. [Theme and Styling](#4-theme-and-styling)
5. [Localization](#5-localization)
6. [Spacing and Layout](#6-spacing-and-layout)
7. [Widget Organization (DRY Principle)](#7-widget-organization-dry-principle)
8. [Modular Code Structure](#8-modular-code-structure)
9. [ValueNotifiers for localized state management](#9-valuenotifiers-for-localized-state-management)
10. [Code Documentation and Comments](#10-code-documentation-and-comments)
11. [Variable and Function Declaration](#11-variable-and-function-declaration)
12. [StatelessWidget Preference](#12-statelesswidget-preference)
13. [Resource Disposal](#13-resource-disposal)
14. [Controller and Notifier Management in Blocs/Cubits](#14-controller-and-notifier-management-in-blocscubits)
15. [File Organization Pattern](#15-file-organization-pattern)
16. [Function Declaration Best Practices](#16-function-declaration-best-practices)
17. [Private Variables](#17-private-variables)
18. [Self-Explanatory Naming](#18-self-explanatory-naming)
19. [Additional Best Practices](#19-additional-best-practices)
20. [Complete Example Implementation](#20-complete-example-implementation)

---

## 1. Folder Structure and Architecture

### Overview

The application follows a clean architecture pattern with clear separation of concerns. All source code resides in the `lib/` directory with the following structure:

```
lib/
├── core/                    # Core application configurations
│   ├── configs/            # App-wide configurations
│   ├── constants/          # Constants and environment variables
│   ├── navigation/         # Routing configuration
│   └── theme/              # Theme definitions
├── data/                    # Data layer
│   └── repositories/       # Repository implementations
├── di/                      # Dependency injection setup
├── gen/                     # Generated code (flutter_gen)
├── helpers/                 # Utility functions and extensions
│   ├── extensions/         # Dart extensions
│   └── utils/              # Utility functions
├── models/                  # Data models
│   ├── api/                # API response models
│   ├── isar/               # Local database models
│   └── local/              # Local-only models
├── presentation/            # Presentation layer
│   ├── blocs/              # Business logic (Cubits/Blocs)
│   ├── layouts/            # Layout widgets
│   ├── screens/            # Screen/page widgets
│   └── widgets/            # Reusable global widgets
└── services/                # Service layer
```

### Layer Responsibilities

#### **Data Layer (`data/repositories/`)**

Contains repository implementations that handle data operations. Repositories act as a single source of truth for data, abstracting data sources (API, local database, etc.).

**Example:**

```dart
@injectable
class AuthRepository {
  final Account account;
  final LocalStorageRepository localStorageRepository;

  AuthRepository(this.account, this.localStorageRepository);

  Future<AuthState> getUser() async {
    try {
      final futures = await Future.wait([
        account.get(),
        account.listMFAFactors()
      ]);

      final user = futures[0] as User;
      final factors = futures[1] as MfaFactors;

      return AuthState(
        user: user,
        usesAuthenticator2FA: factors.totp,
        authStatus: AuthStatus.authenticated
      );
    } on AppwriteException catch (e) {
      // Error handling
      return AuthState(authStatus: AuthStatus.unauthenticated);
    }
  }
}
```

#### **Service Layer (`services/`)**

Contains platform-specific services and modules that provide low-level functionality. These are typically configured as singletons through dependency injection.

**Example:**

```dart
@module
abstract class AppwriteModule {
  @singleton
  Client client() {
    return Client()
      ..setEndpoint(Env.ENDPOINT)
      ..setProject(Env.PROJECT_ID);
  }

  @singleton
  Account account(Client client) {
    return Account(client);
  }
}
```

#### **API Layer Guideline**

The API layer should contain only code that is **guaranteed to be reusable across multiple repositories** within the application. If a piece of functionality is specific to a single repository, it should remain within that repository.

- ✅ **Good:** Generic HTTP client configuration, common error handlers, shared API utilities
- ❌ **Bad:** Business-logic-specific transformations that only one repository uses

---

## 2. Dependency Injection

We use `injectable` and `get_it` for dependency injection, which promotes loose coupling and testability.

### When to Use Different Annotations

#### **`@injectable`**

Use for regular services and repositories that need a new instance each time they're requested (or scoped instances).

**Example:**

```dart
@injectable
class AuthRepository {
  final Account account;
  final LocalStorageRepository localStorageRepository;

  AuthRepository(this.account, this.localStorageRepository);
}
```

#### **`@singleton`**

Use for services that should have only one instance throughout the app's lifecycle (e.g., database connections, HTTP clients, global state managers).

**Example:**

```dart
@singleton
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;

  AuthCubit(this._authRepository) : super(const AuthState());
}
```

#### **`@lazySingleton`**

Use for singletons that should only be instantiated when first accessed, not at app startup. This is useful for heavy objects that may not be immediately needed.

**Example:**

```dart
@lazySingleton
class DatabaseService {
  late Isar _isar;

  Future<void> initialize() async {
    _isar = await Isar.open([/* schemas */]);
  }
}
```

### Dependency Injection Setup

The DI configuration is centralized in `lib/di/injection.dart`:

```dart
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'injection.config.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async {
  await getIt.init();
}
```

**Usage in main.dart:**

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(MyApp());
}
```

---

## 3. Asset Management with flutter_gen

We use `flutter_gen` for type-safe asset management. This eliminates hardcoded asset paths and provides compile-time safety.

### Asset Organization

Create dedicated folders for screen-specific assets:

```
assets/
└── images/
    ├── logo.png
    ├── onboarding/          # Onboarding screen assets
    │   ├── slide1.png
    │   ├── slide2.png
    │   └── bg/              # Background images
    │       └── gradient.png
    └── profile/             # Profile screen assets
        └── avatar_placeholder.png
```

### pubspec.yaml Configuration

Always add new asset directories to `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/images/
    - assets/images/onboarding/
    - assets/images/onboarding/bg/
    - assets/images/profile/
```

### Usage

After running `flutter pub run build_runner build`, assets are accessible via the generated `Assets` class:

**❌ Bad (Hardcoded):**

```dart
Image.asset('assets/images/logo.png')
```

**✅ Good (Type-safe):**

```dart
import 'package:gracepad/gen/assets.gen.dart';

Image.asset(Assets.images.logo.path)
// or for AssetGenImage
Assets.images.logo.image()
```

**Benefits:**

- Compile-time errors for missing assets
- Auto-completion in IDE
- Refactoring support
- No typos in asset paths

---

## 4. Theme and Styling

### Color Management

Never hardcode colors. All colors are defined in the theme and accessed through context extensions.

**❌ Bad:**

```dart
Container(
  color: Color(0xFF1E88E5),
  child: Text(
    'Hello',
    style: TextStyle(color: Colors.white),
  ),
)
```

**✅ Good:**

```dart
Container(
  color: context.colorScheme.primary,
  child: Text(
    'Hello',
    style: TextStyle(color: context.colorScheme.onPrimary),
  ),
)
```

### Text Styling

Don't hardcode text sizes. Use the theme's text styles accessed through the `context.textTheme` extension.

**❌ Bad:**

```dart
Text(
  'Welcome',
  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
)
```

**✅ Good:**

```dart
Text(
  'Welcome',
  style: context.textTheme.headlineMedium,
)
```

### Theme Extension Reference

Available through `lib/helpers/extensions/theme_ext.dart`:

```dart
extension ThemeExtension on BuildContext {
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  bool get isLightMode => Theme.of(this).brightness == Brightness.light;
}

extension TextThemeExt on BuildContext {
  TextTheme get textTheme => Theme.of(this).textTheme;
}
```

**Available TextTheme styles:**

- `displayLarge`, `displayMedium`, `displaySmall`
- `headlineLarge`, `headlineMedium`, `headlineSmall`
- `titleLarge`, `titleMedium`, `titleSmall`
- `bodyLarge`, `bodyMedium`, `bodySmall`
- `labelLarge`, `labelMedium`, `labelSmall`

---

## 5. Localization

We use `easy_localization` for internationalization. **Never hardcode user-facing text.**

### Setup

Translation files are in `assets/languages/`:

- `en-US.json`
- `es-ES.json`
- `fr-FR.json`
- etc.

### Usage

**❌ Bad:**

```dart
Text('Welcome to GracePad')
```

**✅ Good:**

```dart
import 'package:easy_localization/easy_localization.dart';

Text('welcome_message'.tr())
// or
Text('welcome_message').tr()
```

**With parameters:**

```dart
// In en-US.json: "greeting": "Hello, {name}!"
Text('greeting'.tr(namedArgs: {'name': userName}))
```

**Plural forms:**

```dart
// In en-US.json: "items": "{count, plural, =0{No items} =1{One item} other{{count} items}}"
Text('items'.plural(itemCount))
```

---

## 6. Spacing and Layout

Use consistent spacing in multiples of 4 using the size extension.

### Size Extension

From `lib/helpers/extensions/size_ext.dart`:

```dart
extension SizedBoxExt on num {
  Widget get heightBox => SizedBox(height: toDouble());
  Widget get widthBox => SizedBox(width: toDouble());
}

extension PaddingExt on num {
  EdgeInsets get hPadding => EdgeInsets.symmetric(horizontal: toDouble());
  EdgeInsets get vPadding => EdgeInsets.symmetric(vertical: toDouble());
  EdgeInsets get padding => EdgeInsets.all(toDouble());
}
```

**❌ Bad:**

```dart
Column(
  children: [
    Text('Title'),
    SizedBox(height: 13),
    Text('Subtitle'),
    SizedBox(height: 7),
  ],
)
```

**✅ Good:**

```dart
Column(
  children: [
    Text('Title'),
    12.heightBox,  // Multiples of 4
    Text('Subtitle'),
    8.heightBox,
  ],
)

// For padding
Padding(
  padding: 16.padding,
  child: child,
)

// Or horizontal/vertical
Padding(
  padding: 16.hPadding,
  child: child,
)
```

**Standard spacing scale:** 4, 8, 12, 16, 20, 24, 32, 40, 48, 64

---

## 7. Widget Organization (DRY Principle)

### Global Widgets

Widgets reusable across the entire application go in `lib/presentation/widgets/`:

```
lib/presentation/widgets/
├── app_card.dart
├── app_text_form_field.dart
├── app_modal.dart
├── loader.dart
└── buttons/
    ├── app_button.dart
    └── icon_button.dart
```

**Example:**

```dart
// lib/presentation/widgets/app_card.dart
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? 16.padding,
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: child,
    );
  }
}
```

### Screen-Specific Widgets

For screens with reusable components, create a `widgets/` folder within the screen directory:

```
lib/presentation/screens/
└── profile/
    ├── profile_screen.dart
    └── widgets/
        ├── profile_header.dart
        ├── profile_stats.dart
        └── edit_profile_button.dart
```

**❌ Bad:**

```dart
// Everything in one file
class ProfileScreen extends StatelessWidget {
  Widget _buildHeader() { ... }
  Widget _buildStats() { ... }
  Widget _buildEditButton() { ... }
}
```

**✅ Good:**

```dart
// profile_screen.dart
class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          ProfileHeader(),
          ProfileStats(),
          EditProfileButton(),
        ],
      ),
    );
  }
}

// widgets/profile_header.dart
class ProfileHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: // header content
    );
  }
}
```

---

## 8. Modular Code Structure

Screens should be plug-and-play, with business logic separated from UI.

### Benefits

- **Testability:** Business logic can be tested independently
- **Reusability:** Components can be reused in different contexts
- **Debugging:** Issues are easier to isolate
- **Maintainability:** Changes to one module don't affect others

**❌ Bad:**

```dart
class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    setState(() => _isLoading = true);
    // API call logic mixed with UI
    final response = await http.post(...);
    // More business logic
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    // 200+ lines of UI code
  }
}
```

**✅ Good:**

```dart
// Cubit handles business logic
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;

  AuthCubit(this._repository) : super(AuthState.initial());

  Future<void> login(String email, String password) async {
    emit(state.copyWith(isLoading: true));
    final result = await _repository.login(email, password);
    result.fold(
      (error) => emit(state.copyWith(error: error, isLoading: false)),
      (user) => emit(state.copyWith(user: user, isLoading: false)),
    );
  }
}

// Screen only handles UI
class LoginScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        return Scaffold(
          body: LoginForm(),
        );
      },
    );
  }
}
```

---

## 9. ValueNotifiers for localized state management

Use `ValueNotifier` + `ValueListenableBuilder` when local state doesn't warrant a Cubit/Bloc. This avoids `setState` repainting the entire widget subtree and keeps rebuilds scoped to listeners.

**❌ Bad (rebuilds full widget on every tap):**

```dart
class CounterWidget extends StatefulWidget {
  const CounterWidget({super.key});

  @override
  State<CounterWidget> createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<CounterWidget> {
  int _count = 0;

  void _increment() {
    setState(() => _count += 1);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('counter_title'.tr(), style: context.textTheme.titleMedium),
        8.heightBox,
        Text('counter_value'.tr(namedArgs: {'value': '$_count'})),
        12.heightBox,
        AppButton(
          onPressed: _increment,
          text: 'increment'.tr(),
        ),
      ],
    );
  }
}
```

**✅ Good (only the value listener rebuilds):**

```dart
class CounterWidget extends StatefulWidget {
  const CounterWidget({super.key});

  @override
  State<CounterWidget> createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<CounterWidget> {
  final ValueNotifier<int> _countNotifier = ValueNotifier<int>(0);

  void _increment() {
    _countNotifier.value += 1;
  }

  @override
  void dispose() {
    _countNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('counter_title'.tr(), style: context.textTheme.titleMedium),
        8.heightBox,
        ValueListenableBuilder<int>(
          valueListenable: _countNotifier,
          builder: (context, count, _) {
            final countLabel = 'counter_value'.tr(namedArgs: {'value': '$count'});
            return Text(countLabel, style: context.textTheme.bodyLarge);
          },
        ),
        12.heightBox,
        AppButton(
          onPressed: _increment,
          text: 'increment'.tr(),
        ),
      ],
    );
  }
}
```

---

## 10. Code Documentation and Comments

Comments should explain **why** code exists and **what** widgets/functions do, not **how** they work (code should be self-explanatory).

### Widget Comments

**✅ Good:**

```dart
class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // User profile header with avatar and basic info
          ProfileHeader(),

          12.heightBox,

          // Statistics showing notes count, Bible verses saved, etc.
          ProfileStats(),

          16.heightBox,

          // List of user's recent activities
          RecentActivitiesList(),
        ],
      ),
    );
  }
}
```

### Function Comments

**✅ Good:**

```dart
/// Validates and submits the user's registration form.
///
/// Returns true if registration is successful, false otherwise.
/// Displays appropriate error messages for validation failures.
Future<bool> _submitRegistration() async {
  if (!_formKey.currentState!.validate()) {
    return false;
  }

  // Show loading indicator while processing
  setState(() => _isLoading = true);

  final result = await context.read<AuthCubit>().register(
    email: _emailController.text,
    password: _passwordController.text,
  );

  setState(() => _isLoading = false);
  return result;
}
```

### Class Comments

**✅ Good:**

```dart
/// Repository responsible for managing user authentication state
/// and operations including login, logout, registration, and 2FA.
@injectable
class AuthRepository {
  final Account account;
  final LocalStorageRepository localStorageRepository;

  AuthRepository(this.account, this.localStorageRepository);

  // ... methods
}
```

---

## 11. Variable and Function Declaration

### No Inline Interpolations

Declare variables at the top of the scope where they're needed, not inline.

**❌ Bad:**

```dart
@override
Widget build(BuildContext context) {
  return Column(
    children: [
      Text('Hello, ${user.firstName} ${user.lastName}!'),
      Text('You have ${notes.where((n) => !n.isRead).length} unread notes'),
    ],
  );
}
```

**✅ Good:**

```dart
@override
Widget build(BuildContext context) {
  final fullName = '${user.firstName} ${user.lastName}';
  final unreadCount = notes.where((n) => !n.isRead).length;

  return Column(
    children: [
      Text('Hello, $fullName!'),
      Text('You have $unreadCount unread notes'),
    ],
  );
}
```

### Complex Expressions

Extract complex expressions into named variables for clarity.

**❌ Bad:**

```dart
return Container(
  width: MediaQuery.of(context).size.width * 0.9,
  height: MediaQuery.of(context).size.width * 0.9 * 0.5625,
);
```

**✅ Good:**

```dart
final screenWidth = context.width;  // Using extension
final containerWidth = screenWidth * 0.9;
final containerHeight = containerWidth * 0.5625;  // 16:9 aspect ratio

return Container(
  width: containerWidth,
  height: containerHeight,
);
```

---

## 12. StatelessWidget Preference

Always use `StatelessWidget` unless state management is absolutely necessary.

### When to Use StatelessWidget

- Widget doesn't manage its own state
- State is managed by a Bloc/Cubit
- Widget only displays data passed via constructor

### When to Use StatefulWidget

- Managing local UI state (e.g., text field focus, animation controllers)
- Lifecycle methods are needed (initState, dispose)
- State is truly local and shouldn't be in a Bloc

**❌ Bad:**

```dart
class WelcomeMessage extends StatefulWidget {
  final String userName;

  const WelcomeMessage({super.key, required this.userName});

  @override
  State<WelcomeMessage> createState() => _WelcomeMessageState();
}

class _WelcomeMessageState extends State<WelcomeMessage> {
  @override
  Widget build(BuildContext context) {
    return Text('Welcome, ${widget.userName}');
  }
}
```

**✅ Good:**

```dart
class WelcomeMessage extends StatelessWidget {
  final String userName;

  const WelcomeMessage({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Text('Welcome, $userName');
  }
}
```

**✅ Acceptable StatefulWidget use case:**

```dart
class SearchBar extends StatefulWidget {
  final Function(String) onSearch;

  const SearchBar({super.key, required this.onSearch});

  @override
  State<SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<SearchBar> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      onChanged: widget.onSearch,
    );
  }
}
```

---

## 13. Resource Disposal

Always dispose of controllers, notifiers, listeners, and other disposable resources to prevent memory leaks.

**✅ Good:**

```dart
class NoteEditorScreen extends StatefulWidget {
  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        controller: _scrollController,
        children: [
          TextField(
            controller: _titleController,
            focusNode: _focusNode,
          ),
          // ...
        ],
      ),
    );
  }
}
```

### ValueNotifier Disposal

**✅ Good:**

```dart
class FilterScreen extends StatefulWidget {
  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  final _selectedCategoryNotifier = ValueNotifier<String?>('all');
  final _dateRangeNotifier = ValueNotifier<DateTimeRange?>(null);

  @override
  void dispose() {
    _selectedCategoryNotifier.dispose();
    _dateRangeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ValueListenableBuilder<String?>(
          valueListenable: _selectedCategoryNotifier,
          builder: (context, category, child) {
            return CategorySelector(
              selected: category,
              onChanged: (value) => _selectedCategoryNotifier.value = value,
            );
          },
        ),
      ],
    );
  }
}
```

---

## 14. Controller and Notifier Management in Blocs/Cubits

**Never** create TextEditingControllers, ValueNotifiers, or other disposable objects in Blocs or Cubits because they don't have a dispose method.

**❌ Bad:**

```dart
@singleton
class NoteCubit extends Cubit<NoteState> {
  // Controllers don't belong here - no way to dispose them!
  final titleController = TextEditingController();
  final contentController = TextEditingController();

  NoteCubit() : super(NoteState.initial());
}
```

**✅ Good - Controllers in StatefulWidget:**

```dart
// Cubit only manages business logic
@singleton
class NoteCubit extends Cubit<NoteState> {
  final NoteRepository _repository;

  NoteCubit(this._repository) : super(NoteState.initial());

  Future<void> saveNote(String title, String content) async {
    emit(state.copyWith(isLoading: true));
    final result = await _repository.saveNote(title, content);
    // ... handle result
  }
}

// Controllers in the widget where they can be properly disposed
class NoteEditorScreen extends StatefulWidget {
  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveNote() {
    context.read<NoteCubit>().saveNote(
      _titleController.text,
      _contentController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(controller: _titleController),
        TextField(controller: _contentController),
        ElevatedButton(
          onPressed: _saveNote,
          child: Text('Save'),
        ),
      ],
    );
  }
}
```

---

## 15. File Organization Pattern

Follow this consistent pattern for organizing code within widget files:

1. **Class variables and properties**
2. **initState** (if StatefulWidget)
3. **dispose** (if StatefulWidget)
4. **Private helper methods**
5. **build method**
6. **Widget-returning methods** (discouraged - prefer separate widget classes)

**✅ Good:**

```dart
class ProfileScreen extends StatefulWidget {
  // 1. Class variables
  final String userId;

  const ProfileScreen({super.key, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // 1. State variables
  final _scrollController = ScrollController();
  bool _isEditMode = false;

  // 2. initState
  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  // 3. dispose
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // 4. Private helper methods
  Future<void> _loadUserProfile() async {
    await context.read<ProfileCubit>().loadProfile(widget.userId);
  }

  void _toggleEditMode() {
    setState(() => _isEditMode = !_isEditMode);
  }

  Future<void> _saveProfile() async {
    // Save logic
  }

  // 5. build method
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('profile_title'.tr()),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: _toggleEditMode,
          ),
        ],
      ),
      body: ListView(
        controller: _scrollController,
        children: [
          // Prefer separate widget classes
          ProfileHeader(isEditMode: _isEditMode),
          ProfileDetails(isEditMode: _isEditMode),
        ],
      ),
    );
  }

  // 6. Widget methods (highly discouraged - use separate classes instead)
  // Only use in very rare cases for extremely simple, one-off widgets
}
```

---

## 16. Function Declaration Best Practices

Declare functions above the build method, not inline within the widget tree.

**❌ Bad:**

```dart
@override
Widget build(BuildContext context) {
  return Column(
    children: [
      ElevatedButton(
        onPressed: () {
          // Long inline function
          if (_formKey.currentState!.validate()) {
            final email = _emailController.text;
            final password = _passwordController.text;
            context.read<AuthCubit>().login(email, password);
            Navigator.of(context).pop();
          }
        },
        child: Text('Login'),
      ),
      TextButton(
        onPressed: () {
          // Another inline function
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Forgot Password?'),
              // ...
            ),
          );
        },
        child: Text('Forgot Password'),
      ),
    ],
  );
}
```

**✅ Good:**

```dart
// Functions declared above build method
Future<void> _handleLogin() async {
  if (!_formKey.currentState!.validate()) {
    return;
  }

  final email = _emailController.text;
  final password = _passwordController.text;

  await context.read<AuthCubit>().login(email, password);

  if (mounted) {
    Navigator.of(context).pop();
  }
}

void _showForgotPasswordDialog() {
  showDialog(
    context: context,
    builder: (context) => ForgotPasswordDialog(),
  );
}

@override
Widget build(BuildContext context) {
  return Column(
    children: [
      ElevatedButton(
        onPressed: _handleLogin,
        child: Text('Login'),
      ),
      TextButton(
        onPressed: _showForgotPasswordDialog,
        child: Text('Forgot Password'),
      ),
    ],
  );
}
```

---

## 17. Private Variables

Always use private variable names (prefixed with `_`) for class members that aren't exposed publicly.

**❌ Bad:**

```dart
class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  bool isLoading = false;

  void handleLogin() {
    // ...
  }
}
```

**✅ Good:**

```dart
class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;

  Future<void> _handleLogin() async {
    // ...
  }
}
```

### Public API

Only make variables/methods public when they need to be accessed from outside the class:

```dart
class CustomSlider extends StatefulWidget {
  // Public - widget configuration
  final double min;
  final double max;
  final Function(double) onChanged;

  const CustomSlider({
    super.key,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  State<CustomSlider> createState() => _CustomSliderState();
}

class _CustomSliderState extends State<CustomSlider> {
  // Private - internal state
  late double _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.min;
  }

  // Private - internal helper
  void _updateValue(double value) {
    setState(() => _currentValue = value);
    widget.onChanged(value);
  }
}
```

---

## 18. Self-Explanatory Naming

Use clear, descriptive names for variables, functions, and classes. Code should read like English.

### Variables

**❌ Bad:**

```dart
final d = DateTime.now();
final u = await repo.getUser();
final fl = notes.where((n) => n.isFav).toList();
```

**✅ Good:**

```dart
final currentDate = DateTime.now();
final currentUser = await repository.getUser();
final favoriteNotes = notes.where((note) => note.isFavorite).toList();
```

### Functions

**❌ Bad:**

```dart
void proc() { ... }
void upd(String s) { ... }
bool chk() { ... }
```

**✅ Good:**

```dart
void processPayment() { ... }
void updateUserSettings(String settingsJson) { ... }
bool validateEmailFormat() { ... }
```

### Classes

**❌ Bad:**

```dart
class DataMgr { ... }
class UsrRepo { ... }
class NoteScrn { ... }
```

**✅ Good:**

```dart
class DataManager { ... }
class UserRepository { ... }
class NoteEditorScreen { ... }
```

### Boolean Variables

Use question-like names for booleans:

**✅ Good:**

```dart
bool isLoading = false;
bool hasError = false;
bool canEdit = true;
bool shouldShowWelcome = false;
bool wasEmailSent = false;
```

### Collections

Make collection names plural and descriptive:

**✅ Good:**

```dart
final users = <User>[];
final recentNotes = <Note>[];
final availableCategories = <Category>[];
final selectedItems = <String>[];
```

---

## 19. Additional Best Practices

### Type Safety

Always specify types explicitly when they're not obvious:

**✅ Good:**

```dart
// Clear what type this is
final List<Note> notes = [];
final Map<String, dynamic> userData = {};
final Set<String> uniqueIds = {};

// Type is obvious from assignment
final user = await repository.getUser();
final count = notes.length;
```

### Const Constructors

Use `const` wherever possible for better performance:

**✅ Good:**

```dart
const SizedBox(height: 16)
const Text('Hello')
const EdgeInsets.all(8)
const Icon(Icons.home)
```

### Null Safety

Embrace null safety properly:

**❌ Bad:**

```dart
String? userName;
Text(userName!)  // Dangerous!
```

**✅ Good:**

```dart
String? userName;
Text(userName ?? 'Guest')

// Or
if (userName != null) {
  Text(userName);
}
```

### Async/Await

Always use async/await properly:

**✅ Good:**

```dart
Future<void> _loadData() async {
  try {
    final data = await repository.fetchData();
    setState(() => _data = data);
  } catch (e) {
    _handleError(e);
  }
}
```

### Error Handling

Handle errors gracefully:

**✅ Good:**

```dart
Future<void> _saveNote() async {
  try {
    await context.read<NoteCubit>().saveNote(_title, _content);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('note_saved_successfully'.tr())),
      );
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('error_saving_note'.tr())),
      );
    }
  }
}
```

### Separation of Concerns

Keep UI, business logic, and data separate:

- **UI:** Widgets (screens, components)
- **Business Logic:** Cubits/Blocs
- **Data:** Repositories, services

---

## 20. Complete Example Implementation

Here's a complete example that demonstrates all the coding conventions:

```dart
// lib/presentation/screens/note_editor/note_editor_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:gracepad/gen/assets.gen.dart';
import 'package:gracepad/helpers/extensions/theme_ext.dart';
import 'package:gracepad/helpers/extensions/text_theme_ext.dart';
import 'package:gracepad/helpers/extensions/size_ext.dart';
import 'package:gracepad/presentation/blocs/note/note_cubit.dart';
import 'package:gracepad/presentation/screens/note_editor/widgets/note_toolbar.dart';
import 'package:gracepad/presentation/screens/note_editor/widgets/save_status_indicator.dart';
import 'package:gracepad/presentation/widgets/app_text_form_field.dart';
import 'package:gracepad/presentation/widgets/buttons/app_button.dart';

/// Screen for creating and editing notes with rich text formatting.
///
/// Demonstrates all coding conventions:
/// - Proper folder structure with screen-specific widgets
/// - Theme usage (no hardcoded colors/text sizes)
/// - Localization (no hardcoded strings)
/// - Spacing in multiples of 4
/// - Private variables
/// - Self-explanatory naming
/// - Proper resource disposal
/// - Function declaration pattern
class NoteEditorScreen extends StatefulWidget {
  // Public properties for external configuration
  final String? noteId;
  final String? initialTitle;
  final String? initialContent;

  const NoteEditorScreen({
    super.key,
    this.noteId,
    this.initialTitle,
    this.initialContent,
  });

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  // ============================================
  // 1. STATE VARIABLES (all private)
  // ============================================

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _scrollController = ScrollController();
  final _titleFocusNode = FocusNode();
  final _contentFocusNode = FocusNode();

  bool _hasUnsavedChanges = false;
  bool _isAutoSaving = false;

  // ============================================
  // 2. INIT STATE
  // ============================================

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _setupAutoSave();
    _loadExistingNote();
  }

  // ============================================
  // 3. DISPOSE
  // ============================================

  @override
  void dispose() {
    // Dispose all controllers and notifiers to prevent memory leaks
    _titleController.dispose();
    _contentController.dispose();
    _scrollController.dispose();
    _titleFocusNode.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  // ============================================
  // 4. PRIVATE HELPER METHODS
  // ============================================

  /// Initializes controllers with existing content if editing an existing note.
  void _initializeControllers() {
    if (widget.initialTitle != null) {
      _titleController.text = widget.initialTitle!;
    }
    if (widget.initialContent != null) {
      _contentController.text = widget.initialContent!;
    }

    // Listen for changes to mark document as modified
    _titleController.addListener(_onContentChanged);
    _contentController.addListener(_onContentChanged);
  }

  /// Sets up automatic saving after user stops typing.
  void _setupAutoSave() {
    // Auto-save implementation would go here
    // Using debouncing to avoid excessive saves
  }

  /// Loads existing note data if editing an existing note.
  Future<void> _loadExistingNote() async {
    if (widget.noteId == null) return;

    await context.read<NoteCubit>().loadNote(widget.noteId!);
  }

  /// Called when note content changes to track unsaved changes.
  void _onContentChanged() {
    if (!_hasUnsavedChanges) {
      setState(() => _hasUnsavedChanges = true);
    }
  }

  /// Validates the note form before saving.
  ///
  /// Returns true if validation passes, false otherwise.
  bool _validateNote() {
    if (!_formKey.currentState!.validate()) {
      return false;
    }

    final titleText = _titleController.text.trim();
    if (titleText.isEmpty) {
      _showErrorMessage('error_empty_title'.tr());
      return false;
    }

    return true;
  }

  /// Saves the current note to the repository.
  Future<void> _saveNote() async {
    if (!_validateNote()) {
      return;
    }

    setState(() => _isAutoSaving = true);

    try {
      final noteTitle = _titleController.text.trim();
      final noteContent = _contentController.text.trim();

      await context.read<NoteCubit>().saveNote(
        id: widget.noteId,
        title: noteTitle,
        content: noteContent,
      );

      setState(() {
        _hasUnsavedChanges = false;
        _isAutoSaving = false;
      });

      _showSuccessMessage('note_saved_successfully'.tr());
    } catch (error) {
      setState(() => _isAutoSaving = false);
      _showErrorMessage('error_saving_note'.tr());
    }
  }

  /// Discards unsaved changes and navigates back.
  Future<void> _discardChanges() async {
    final shouldDiscard = await _showDiscardConfirmationDialog();

    if (shouldDiscard == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  /// Shows confirmation dialog before discarding changes.
  ///
  /// Returns true if user confirms discard, false or null otherwise.
  Future<bool?> _showDiscardConfirmationDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('discard_changes_title'.tr()),
        content: Text('discard_changes_message'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: context.colorScheme.error,
            ),
            child: Text('discard'.tr()),
          ),
        ],
      ),
    );
  }

  /// Displays a success message using a snackbar.
  void _showSuccessMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: context.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Displays an error message using a snackbar.
  void _showErrorMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: context.colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Handles the back button press, checking for unsaved changes.
  Future<bool> _onWillPop() async {
    if (!_hasUnsavedChanges) {
      return true;
    }

    final shouldDiscard = await _showDiscardConfirmationDialog();
    return shouldDiscard ?? false;
  }

  // ============================================
  // 5. BUILD METHOD
  // ============================================

  @override
  Widget build(BuildContext context) {
    // Calculate derived values at the top of build method
    final isCreatingNewNote = widget.noteId == null;
    final screenTitle = isCreatingNewNote
        ? 'create_note_title'.tr()
        : 'edit_note_title'.tr();

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: context.colorScheme.background,

        // App bar with save status and actions
        appBar: AppBar(
          title: Text(
            screenTitle,
            style: context.textTheme.titleLarge,
          ),
          backgroundColor: context.colorScheme.surface,
          elevation: 0,
          actions: [
            // Auto-save status indicator
            if (_isAutoSaving)
              Padding(
                padding: 12.hPadding,
                child: const SaveStatusIndicator(),
              ),

            // Save button
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _hasUnsavedChanges ? _saveNote : null,
              tooltip: 'save_note'.tr(),
            ),

            8.widthBox,
          ],
        ),

        // Main content area
        body: BlocBuilder<NoteCubit, NoteState>(
          builder: (context, state) {
            return Form(
              key: _formKey,
              child: ListView(
                controller: _scrollController,
                padding: 16.padding,
                children: [
                  // Title input field
                  AppTextFormField(
                    controller: _titleController,
                    focusNode: _titleFocusNode,
                    hintText: 'note_title_hint'.tr(),
                    style: context.textTheme.headlineSmall,
                    validator: (value) {
                      if (value?.trim().isEmpty ?? true) {
                        return 'error_empty_title'.tr();
                      }
                      return null;
                    },
                  ),

                  16.heightBox,

                  // Formatting toolbar (screen-specific widget)
                  NoteToolbar(
                    onBoldPressed: () {
                      // Formatting logic
                    },
                    onItalicPressed: () {
                      // Formatting logic
                    },
                    onBulletListPressed: () {
                      // Formatting logic
                    },
                  ),

                  12.heightBox,

                  // Content input field
                  AppTextFormField(
                    controller: _contentController,
                    focusNode: _contentFocusNode,
                    hintText: 'note_content_hint'.tr(),
                    maxLines: null,
                    minLines: 10,
                    style: context.textTheme.bodyLarge,
                  ),

                  24.heightBox,

                  // Action buttons
                  Row(
                    children: [
                      // Save button (primary action)
                      Expanded(
                        child: AppButton(
                          onPressed: _saveNote,
                          text: 'save'.tr(),
                          isLoading: _isAutoSaving,
                        ),
                      ),

                      16.widthBox,

                      // Discard button (secondary action)
                      Expanded(
                        child: AppButton(
                          onPressed: _discardChanges,
                          text: 'discard'.tr(),
                          variant: ButtonVariant.outlined,
                        ),
                      ),
                    ],
                  ),

                  // Bottom spacing for keyboard
                  48.heightBox,
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ============================================
  // 6. WIDGET METHODS (highly discouraged)
  // ============================================

  // Instead of widget methods here, we created separate widget files:
  // - widgets/note_toolbar.dart
  // - widgets/save_status_indicator.dart
}
```

**Supporting Widget Example:**

```dart
// lib/presentation/screens/note_editor/widgets/note_toolbar.dart

import 'package:flutter/material.dart';
import 'package:gracepad/helpers/extensions/theme_ext.dart';
import 'package:gracepad/helpers/extensions/size_ext.dart';

/// Toolbar providing text formatting options for the note editor.
class NoteToolbar extends StatelessWidget {
  final VoidCallback onBoldPressed;
  final VoidCallback onItalicPressed;
  final VoidCallback onBulletListPressed;

  const NoteToolbar({
    super.key,
    required this.onBoldPressed,
    required this.onItalicPressed,
    required this.onBulletListPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: 8.padding,
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          _ToolbarButton(
            icon: Icons.format_bold,
            onPressed: onBoldPressed,
            tooltip: 'Bold',
          ),

          8.widthBox,

          _ToolbarButton(
            icon: Icons.format_italic,
            onPressed: onItalicPressed,
            tooltip: 'Italic',
          ),

          8.widthBox,

          _ToolbarButton(
            icon: Icons.format_list_bulleted,
            onPressed: onBulletListPressed,
            tooltip: 'Bullet List',
          ),
        ],
      ),
    );
  }
}

/// Individual button in the note toolbar.
class _ToolbarButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;

  const _ToolbarButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: 20),
      onPressed: onPressed,
      tooltip: tooltip,
      color: context.colorScheme.onSurfaceVariant,
      constraints: const BoxConstraints(
        minWidth: 36,
        minHeight: 36,
      ),
      padding: EdgeInsets.zero,
    );
  }
}
```

**Cubit Example (No Controllers):**

```dart
// lib/presentation/blocs/note/note_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:gracepad/data/repositories/note_repository.dart';
import 'package:gracepad/models/local/note.dart';

part 'note_state.dart';

/// Manages note-related business logic.
///
/// Note: Controllers do NOT belong in Cubits - they're in the widgets
/// where they can be properly disposed.
@injectable
class NoteCubit extends Cubit<NoteState> {
  final NoteRepository _repository;

  NoteCubit(this._repository) : super(const NoteState());

  /// Loads a specific note by ID.
  Future<void> loadNote(String noteId) async {
    emit(state.copyWith(isLoading: true));

    try {
      final note = await _repository.getNoteById(noteId);
      emit(state.copyWith(
        note: note,
        isLoading: false,
      ));
    } catch (error) {
      emit(state.copyWith(
        error: error.toString(),
        isLoading: false,
      ));
    }
  }

  /// Saves a note with the given title and content.
  Future<void> saveNote({
    String? id,
    required String title,
    required String content,
  }) async {
    emit(state.copyWith(isSaving: true));

    try {
      final savedNote = await _repository.saveNote(
        id: id,
        title: title,
        content: content,
      );

      emit(state.copyWith(
        note: savedNote,
        isSaving: false,
      ));
    } catch (error) {
      emit(state.copyWith(
        error: error.toString(),
        isSaving: false,
      ));
    }
  }
}
```

---

## Summary

This document provides comprehensive coding conventions for the GracePad Flutter application. Key takeaways:

1. **Architecture:** Clean separation between data, business logic, and UI layers
2. **Dependency Injection:** Use `@injectable`, `@singleton`, and `@lazySingleton` appropriately
3. **Type Safety:** Use `flutter_gen` for assets, theme extensions for colors/text
4. **Consistency:** Follow spacing (multiples of 4), naming, and organization patterns
5. **Code Quality:** Write self-documenting code with clear comments
6. **Resource Management:** Always dispose controllers and notifiers
7. **Maintainability:** Keep code modular, testable, and DRY

By following these conventions, we ensure a consistent, maintainable, and high-quality codebase that all team members can work with efficiently.
