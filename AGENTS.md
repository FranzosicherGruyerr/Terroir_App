# AGENTS.md - Terroir App Development Guidelines

This file contains development guidelines for agentic coding agents working on the Terroir Flutter application.

## Project Overview

- **Framework**: Flutter (Dart) with Clean Architecture
- **Backend**: Supabase
- **State Management**: Provider + GetIt dependency injection
- **Navigation**: Go Router
- **Payments**: Stripe (flutter_stripe)
- **Services**: Firebase Messaging, Google Maps, Mobile Scanner, Geolocator
- **UI Libraries**: Google Fonts, Flutter SVG
- **Target Platforms**: Android, iOS, Linux, macOS, Web, Windows
- **Dart SDK**: ^3.3.0

## Essential Development Commands

```bash
# Install dependencies
flutter pub get

# Run app (web development)
flutter run -d chrome --web-port=8080

# Run app (Android emulator)
flutter run -d emulator-5554

# Build commands
flutter build apk           # Android APK
flutter build appbundle     # Android App Bundle
flutter build ios           # iOS (requires macOS)
flutter build web           # Web
flutter build linux         # Linux

# Code quality & formatting
flutter analyze             # Linting and static analysis
flutter format .            # Format all Dart files

# Testing (CRITICAL: Always run tests after changes)
flutter test                # Run all tests
flutter test test/widget_test.dart  # Run specific test file
flutter test --coverage     # Run with coverage report
flutter test --tags=unit    # Run only unit tests
flutter test --tags=widget  # Run only widget tests
flutter test -r expanded    # Run tests with expanded output
flutter test --name="test pattern"  # Run tests matching pattern

# Dependency management
flutter pub upgrade         # Upgrade dependencies
flutter pub outdated        # Check for outdated packages
flutter pub add <package>   # Add new dependency
flutter pub remove <package> # Remove dependency
```

## Architecture Guidelines

### Clean Architecture Structure
```
lib/
├── core/                    # Shared code (theme, utils, services, navigation)
├── features/[feature]/      # Feature modules
│   ├── domain/             # Business logic (entities, repositories)
│   ├── data/               # Data layer (models, repository implementations)
│   └── presentation/       # UI layer (screens, widgets, providers)
└── main.dart               # App entry point
```

## Code Style Guidelines

### Naming Conventions
- **Files**: `snake_case.dart` (e.g., `auth_repository.dart`)
- **Classes**: `PascalCase` (e.g., `AuthProvider`, `UserModel`)
- **Variables**: `camelCase` (e.g., `_currentUser`, `isLoading`)
- **Constants**: `UPPER_SNAKE_CASE` (e.g., `SUPABASE_URL`)
- **Private members**: Prefix with `_` (e.g., `_isLoading`)

### Import Organization
```dart
// 1. Flutter/Dart core imports
import 'dart:async';
import 'package:flutter/material.dart';

// 2. External package imports (alphabetical)
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// 3. Internal imports (relative for same feature, absolute for cross-feature)
import '../../../core/network/supabase_client.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../../domain/entities/user.dart';
```

### Formatting & Types
- Use `const` constructors where possible for performance
- Always specify types for variables and function parameters
- Use trailing commas in multi-line structures
- Maximum line length: 120 characters
- Use single quotes for strings unless escaping is needed
- Follow `flutter_lints` rules as defined in `analysis_options.yaml`
- Use `super.key` in widget constructors for proper key handling

### Class Structure Example
```dart
class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository;
  User? _currentUser;
  bool _isLoading = false;

  AuthProvider(this._authRepository);

  // Public getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  // Public methods
  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await _authRepository.signIn(email, password);
    } catch (e) {
      rethrow; // Let UI handle error display
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

## Error Handling

### Exception Patterns
```dart
// Repository layer - throw specific exceptions
if (response == null) {
  throw Exception('Failed to fetch user data');
}

// Provider layer - handle exceptions gracefully
try {
  _result = await repository.getData();
} catch (e) {
  _error = e.toString(); // Store for UI display
} finally {
  _isLoading = false;
  notifyListeners();
}
```

### Error Handling Rules
- Always implement loading states (`_isLoading`)
- Use try-catch-finally for async operations
- Provide user-friendly error messages
- Never expose sensitive error details to users
- Log errors for debugging but don't print to console in production
- Validate all user inputs on client and server
- Handle network failures gracefully with retry mechanisms

## State Management (Provider + GetIt)

### Provider Patterns
- Use `ChangeNotifier` for state management
- Call `notifyListeners()` after state changes
- Use private fields with public getters
- Implement loading and error states

### Provider Usage
```dart
// In widget tree
ChangeNotifierProvider(
  create: (_) => getIt<AuthProvider>(),
  child: Consumer<AuthProvider>(
    builder: (context, auth, child) => Text(auth.currentUser?.name ?? 'Guest'),
  ),
);

// Accessing provider
final authProvider = Provider.of<AuthProvider>(context, listen: false);
```

## Testing Guidelines

### Test Structure
```dart
void main() {
  late AuthProvider authProvider;
  late MockAuthRepository mockRepo;

  setUp(() {
    mockRepo = MockAuthRepository();
    authProvider = AuthProvider(mockRepo);
  });

  group('AuthProvider', () {
    test('should set loading state during sign in', () async {
      // Arrange
      when(() => mockRepo.signIn(any(), any()))
          .thenAnswer((_) async => User(id: '1', email: 'test@test.com'));

      // Act
      final future = authProvider.signIn('email', 'password');

      // Assert
      expect(authProvider.isLoading, true);
      await future;
      expect(authProvider.isLoading, false);
    });
  });
}
```

### Testing Best Practices
- Use mockito for mocking dependencies
- Test both success and failure scenarios
- Test loading states and error handling
- Use descriptive test names
- Group related tests together
- Run `flutter test --coverage` before commits
- Implement proper setup and teardown in test groups

## Security Guidelines

### Data Protection
- Never commit API keys, secrets, or sensitive data
- Use environment variables for configuration
- Implement proper authentication and authorization
- Validate all user inputs on client and server
- Use HTTPS for all network requests

### Supabase Security
- Enable Row Level Security (RLS) policies
- Implement proper user session management
- Validate all user inputs before database operations

### Input Validation
- Implement client-side validation for all user inputs
- Use regex patterns for email and phone number validation
- Validate form data before API calls
- Provide immediate feedback for validation errors
- Sanitize inputs to prevent injection attacks

## Git Workflow

### Commit Patterns
- Use conventional commits: `feat:`, `fix:`, `docs:`, `refactor:`, `test:`
- Keep commits focused and atomic
- Ensure `flutter analyze` passes before commits
- Examples: `feat: add user authentication`, `fix: resolve payment bug`

### Branch Strategy
- `main` - Production branch
- `develop` - Development branch
- `feature/[name]` - Feature branches
- `bugfix/[name]` - Bug fix branches

### Pre-commit Checklist
- [ ] `flutter analyze` passes
- [ ] All tests pass (`flutter test`)
- [ ] Code follows style guidelines
- [ ] No secrets committed
- [ ] Related documentation updated

## Performance Guidelines

- Use `const` constructors for widgets
- Implement proper disposal of resources
- Use `ListView.builder` for long lists
- Optimize image loading and caching
- Dispose controllers and streams
- Monitor memory usage in debug builds

## Development Tools

### Recommended VS Code Extensions
- Flutter extension pack
- Dart extension
- GitLens

### Debugging
- Use Flutter DevTools for performance profiling
- Implement proper logging with levels
- Use debug prints sparingly (remove before production)

## IDE Rules and Instructions

### Cursor Rules
- No specific Cursor rules found (.cursor/rules/ or .cursorrules)
- Follow general Flutter/Dart best practices

### Copilot Instructions
- No specific Copilot instructions found (.github/copilot-instructions.md)
- AI agents should follow the guidelines in this document

