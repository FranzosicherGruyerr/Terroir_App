# AGENTS.md - Terroir App Development Guidelines

This file contains development guidelines for agentic coding agents working on the Terroir Flutter application.

## Project Overview

- **Framework**: Flutter (Dart) with Clean Architecture
- **Backend**: Supabase
- **State Management**: Provider
- **Navigation**: Go Router
- **Payments**: Stripe (flutter_stripe)
- **Target Platforms**: Android, iOS, Linux, macOS, Web, Windows
- **Additional Services**: Firebase Messaging, Google Maps, Mobile Scanner

## Development Commands

### Essential Commands
```bash
# Install dependencies
flutter pub get

# Run app (web development)
flutter run -d chrome --web-port=8080

# Run app (Android emulator)
flutter run -d emulator-5554

# Build for different platforms
flutter build apk           # Android APK
flutter build appbundle     # Android App Bundle
flutter build ios           # iOS (requires macOS)
flutter build web           # Web
flutter build linux         # Linux
flutter build macos         # macOS
flutter build windows       # Windows

# Code quality
flutter analyze             # Linting and static analysis
flutter format .            # Format all Dart files
flutter analyze --suggestions  # Include suggestions

# Testing
flutter test                # Run all tests
flutter test test/widget_test.dart  # Run single test file
flutter test --coverage     # Run with coverage report
flutter test --tags=unit    # Run only unit tests
flutter test --tags=widget  # Run only widget tests

# Dependency management
flutter pub upgrade          # Upgrade dependencies
flutter pub outdated         # Check for outdated packages
flutter pub deps             # Show dependency tree
```

## Architecture Guidelines

### Clean Architecture Structure
```
lib/features/[feature]/
├── domain/
│   ├── entities/           # Business objects
│   └── repositories/       # Abstract interfaces
├── data/
│   ├── models/            # Data transfer objects
│   └── repositories/      # Repository implementations
└── presentation/
    ├── screens/           # Full-screen widgets
    ├── widgets/          # Reusable UI components
    └── providers/        # State management (Provider)
```

### Core Directories
- `lib/core/` - Shared application code (navigation, network, theme, utils, services)
- `lib/features/` - Feature modules following clean architecture
- `lib/core/services/` - Application services (Stripe, Supabase, etc.)

## Code Style Guidelines

### Naming Conventions
- **Files**: `snake_case.dart` (e.g., `auth_repository.dart`, `login_screen.dart`)
- **Classes**: `PascalCase` (e.g., `AuthProvider`, `LoginScreen`)
- **Variables**: `camelCase` (e.g., `_currentUser`, `_isLoading`)
- **Constants**: `UPPER_SNAKE_CASE` (e.g., `supabaseUrl`, `appName`)
- **Private members**: Prefix with `_` (e.g., `_isLoading`, `_currentUser`)

### Import Organization
```dart
// 1. Flutter/Dart core imports
import 'package:flutter/material.dart';

// 2. External package imports
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// 3. Internal imports (relative for feature, absolute for cross-feature)
import '../providers/auth_provider.dart';
import '../../../features/auth/domain/entities/user.dart';
```

### Class Structure
```dart
class AuthProvider with ChangeNotifier {
  final AuthRepository authRepository;

  AuthProvider(this.authRepository);

  // Private fields
  User? _currentUser;
  bool _isLoading = false;

  // Public getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  // Public methods
  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await authRepository.signIn(email, password);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Private methods (if needed)
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
```

### Service Classes
```dart
class StripePaymentService {
  static final StripePaymentService _instance = StripePaymentService._internal();
  factory StripePaymentService() => _instance;
  StripePaymentService._internal();

  /// Singleton pattern for services
  /// Initialize in main() before runApp()
  static void initialize(String publishableKey) {
    Stripe.publishableKey = publishableKey;
    Stripe.instance.applySettings();
  }

  /// Document all public methods
  Future<bool> presentPaymentSheet() async {
    try {
      await Stripe.instance.presentPaymentSheet();
      return true;
    } catch (e) {
      print('Payment failed: $e');
      return false;
    }
  }
}
```

## State Management (Provider)

### Provider Patterns
- Use `ChangeNotifier` for state management
- Call `notifyListeners()` after state changes
- Use private fields with public getters
- Implement loading states for async operations

### Provider Usage
```dart
// In widget tree
ChangeNotifierProvider(
  create: (_) => getIt<AuthProvider>(),
  child: Consumer<AuthProvider>(
    builder: (context, auth, child) {
      return Text(auth.currentUser?.name ?? 'Guest');
    },
  ),
);

// Accessing provider
final authProvider = Provider.of<AuthProvider>(context, listen: false);
```

## Error Handling

### Exception Patterns
```dart
// Repository layer
if (response == null) {
  throw Exception('Failed to fetch data');
}

// Provider layer
try {
  _result = await repository.getData();
} catch (e) {
  _error = e.toString();
} finally {
  _isLoading = false;
  notifyListeners();
}
```

### Error States
- Always implement loading states (`_isLoading`)
- Handle errors gracefully with user-friendly messages
- Use try-catch-finally blocks for async operations

## Testing Guidelines

### Test Structure
```dart
void main() {
  group('Description', () {
    setUp(() {
      // Setup before each test
    });

    testWidgets('Test description', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(MyApp());

      // Act
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      // Assert
      expect(find.text('Expected text'), findsOneWidget);
    });
  });
}
```

### Testing Commands
```bash
flutter test                    # Run all tests
flutter test test/name.dart     # Run specific test file
flutter test --coverage         # Run with coverage report
flutter test --tags=unit        # Run only unit tests
flutter test --tags=widget      # Run only widget tests
flutter test --tags=integration # Run only integration tests
```

## Payments (Stripe)

### Stripe Integration
```dart
// Initialize in main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Stripe
  StripePaymentService.initialize('pk_test_...');

  // Initialize Supabase
  await Supabase.initialize(...);

  runApp(MyApp());
}

// Usage in payment screens
final paymentService = StripePaymentService();
await paymentService.initPaymentSheet(clientSecret);
final success = await paymentService.presentPaymentSheet();
```

### Security Notes
- Never commit Stripe secret keys to repository
- Create PaymentIntents on your backend server
- Use environment variables for API keys
- Validate all payment amounts and currencies

## Dependency Injection

### Get It Setup
```dart
// In main.dart or service locator
final getIt = GetIt.instance;

void setupDependencies() {
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl());
  getIt.registerFactory<AuthProvider>(() => AuthProvider(getIt()));
}
```

## Navigation (Go Router)

### Route Patterns
```dart
// Route configuration
GoRoute(
  path: '/login',
  builder: (context, state) => const LoginScreen(),
),

// Navigation
context.go('/login');
context.push('/profile');
```

## UI Guidelines

### Material Design
- Use Material Design components
- Follow Flutter theming patterns
- Implement responsive design for multiple screen sizes

### Widget Structure
- Prefer const constructors where possible
- Extract reusable widgets into separate files
- Use proper widget composition

## Git Workflow

### Commit Patterns
- Use conventional commit messages
- Keep commits focused and atomic
- Ensure `flutter analyze` passes before commits
- Examples:
  - `feat: add user authentication`
  - `fix: resolve payment processing bug`
  - `docs: update API documentation`
  - `refactor: simplify auth provider logic`

### Branch Strategy
- `main` - Production branch
- `develop` - Development branch
- `feature/[name]` - Feature branches
- `bugfix/[name]` - Bug fix branches
- `hotfix/[name]` - Critical hotfixes

### Code Review Checklist
- [ ] Code follows naming conventions
- [ ] Imports are organized correctly
- [ ] Error handling is implemented
- [ ] Tests are written for new features
- [ ] Documentation is updated
- [ ] Performance considerations addressed
- [ ] Security best practices followed
- [ ] `flutter analyze` passes without errors

## Performance Guidelines

### Best Practices
- Use const constructors for widgets
- Implement proper disposal of resources
- Use `ListView.builder` for long lists
- Optimize image loading and caching

### Memory Management
- Dispose controllers and streams
- Use `AutomaticKeepAliveClientMixin` judiciously
- Monitor memory usage in debug builds

## Security Guidelines

### Data Protection
- Never commit sensitive data (API keys, secrets)
- Use environment variables for configuration
- Implement proper authentication and authorization

### Supabase Security
- Use Row Level Security (RLS) policies
- Implement proper user session management
- Validate all user inputs

## Development Tools

### Recommended VS Code Extensions
- Flutter extension pack
- Dart extension
- GitLens
- Bracket Pair Colorizer

### Debugging
- Use Flutter DevTools
- Implement proper logging
- Use debug prints sparingly

## IDE Rules and Instructions

### Cursor Rules
- No specific Cursor rules found (.cursor/rules/ or .cursorrules)
- Follow general Flutter/Dart best practices

### Copilot Instructions
- No specific Copilot instructions found (.github/copilot-instructions.md)
- AI agents should follow the guidelines in this document

