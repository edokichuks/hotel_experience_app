import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'injection.config.dart';

/// Global GetIt instance for dependency injection.
///
/// This is the service locator that will be used throughout the app
/// to retrieve registered dependencies.
final GetIt getIt = GetIt.instance;

/// Configures all dependencies using injectable code generation.
///
/// This function should be called in main() before runApp() to ensure
/// all dependencies are registered before the app starts.
///
/// Usage:
/// ```dart
/// void main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await configureDependencies();
///   runApp(MyApp());
/// }
/// ```
@InjectableInit()
Future<void> configureDependencies() async {
  getIt.init();
}
