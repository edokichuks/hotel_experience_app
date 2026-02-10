# Data Layer

The data layer is responsible for data management and provides a clean API for accessing data from various sources.

## Structure

- **repositories/**: Repository implementations that abstract data sources

## Repositories

Repositories act as a single source of truth for data, combining multiple data sources (API, local database, cache) and providing a unified interface to the presentation layer.

### Example Repository Pattern

```dart
@injectable
class UserRepository {
  final ApiService _apiService;
  final LocalStorageService _localStorage;

  UserRepository(this._apiService, this._localStorage);

  Future<User> getUser(String id) async {
    // Try cache first
    final cached = await _localStorage.getUser(id);
    if (cached != null) return cached;

    // Fetch from API
    final user = await _apiService.fetchUser(id);
    
    // Cache the result
    await _localStorage.saveUser(user);
    
    return user;
  }
}
```

## Best Practices

- Use `@injectable` for dependency injection
- Handle errors and return appropriate results
- Abstract implementation details from the presentation layer
- Combine multiple data sources when needed
