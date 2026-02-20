# MUA Match - Project Development Guidelines

## 🚀 **Project Overview**

### **App Purpose**
MUA Match is a platform connecting makeup artists with clients for seamless beauty service bookings and management.

### **Tech Stack**
- **Framework**: Flutter 3.x
- **Language**: Dart
- **State Management**: Provider
- **Architecture**: Clean Architecture with MVVM pattern
- **Platforms**: iOS, Android, Web

## 📁 **Project Structure**

### **Directory Organization**
```
lib/
├── main.dart                 # App entry point
├── app/
│   ├── routes/              # Navigation routes
│   ├── themes/              # App themes and styling
│   └── constants/           # App constants
├── core/
│   ├── services/            # Core services (API, Auth, etc.)
│   ├── utils/               # Utility functions
│   ├── errors/              # Error handling
│   └── network/             # Network configuration
├── features/
│   ├── auth/                # Authentication feature
│   ├── onboarding/          # Onboarding screens
│   ├── home/                # Home feature
│   ├── profile/             # User profile
│   ├── bookings/            # Booking management
│   └── chat/                # Chat functionality
├── shared/
│   ├── widgets/             # Reusable widgets
│   ├── models/              # Data models
│   └── services/            # Shared services
└── providers/               # State management providers
```

### **Asset Organization**
```
assets/
├── images/
│   ├── mm-logo.svg          # Light theme logo
│   ├── mm-logo-dark.svg     # Dark theme logo
│   ├── mm-logo-square.svg   # Square logo (app icons)
│   └── icon.png             # App icon source
├── onboarding/
│   ├── boarding1.svg        # Onboarding screen 1
│   ├── boarding2.svg        # Onboarding screen 2
│   └── boarding3.svg        # Onboarding screen 3
└── animations/
    └── (Lottie animations)
```

## 🏗️ **Architecture Guidelines**

### **Clean Architecture Principles**
1. **Separation of Concerns**: Each layer has a single responsibility
2. **Dependency Inversion**: High-level modules don't depend on low-level modules
3. **Testability**: Each component should be easily testable
4. **Maintainability**: Code should be easy to modify and extend

### **Layer Structure**
```
Presentation Layer (UI)
    ↓
Business Logic Layer (Providers/Services)
    ↓
Data Layer (Repositories/APIs)
    ↓
External Dependencies (Network, Storage)
```

### **File Naming Conventions**
- **Screens**: `snake_case_screen.dart`
- **Widgets**: `snake_case_widget.dart`
- **Models**: `snake_case_model.dart`
- **Services**: `snake_case_service.dart`
- **Providers**: `snake_case_provider.dart`

## 🎯 **Development Standards**

### **Code Quality Rules**
1. **DRY Principle**: Don't Repeat Yourself
2. **SOLID Principles**: Single responsibility, Open/closed, etc.
3. **Consistent Formatting**: Use `dart format`
4. **Meaningful Names**: Variables and functions should be self-documenting
5. **Small Functions**: Keep functions under 20 lines when possible

### **Widget Guidelines**
```dart
// ✅ Good: Stateless widget for simple UI
class LoginButton extends StatelessWidget {
  const LoginButton({super.key});
  
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {},
      child: const Text('Login'),
    );
  }
}

// ✅ Good: Stateful widget with proper lifecycle
class LoginForm extends StatefulWidget {
  const LoginForm({super.key});
  
  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  
  @override
  void dispose() {
    // Clean up controllers
    super.dispose();
  }
}
```

### **Provider Usage**
```dart
// ✅ Good: Provider implementation
class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  User? _user;
  
  bool get isLoading => _isLoading;
  User? get user => _user;
  
  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      _user = await _authService.login(email, password);
      notifyListeners();
    } catch (e) {
      // Handle error
    } finally {
      _setLoading(false);
    }
  }
  
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
```

## 🎨 **UI/UX Guidelines**

### **Design System Compliance**
- Follow the **UI_RULES.md** document
- Use consistent spacing (24px horizontal, 20px/40px vertical)
- Maintain brand colors (`#F15E66` primary)
- Implement responsive design for tablet/mobile

### **Animation Standards**
- **Ultra Fast**: 50ms for user interactions
- **Normal**: 500ms for standard animations
- **Splash Exception**: 1500ms for splash screen only

### **Theme Implementation**
```dart
// ✅ Always use theme-aware colors
final isDark = themeProvider.themeMode == ThemeMode.dark;
backgroundColor: isDark ? Color(0xFF121212) : Colors.white

// ✅ Use theme-specific assets
isDark ? 'assets/images/mm-logo-dark.svg' : 'assets/images/mm-logo.svg'
```

## 🔧 **Technical Standards**

### **Dependencies Management**
- **Keep dependencies minimal**: Only add what's necessary
- **Version pinning**: Use specific versions, not ranges
- **Regular updates**: Keep dependencies updated monthly
- **Security**: Audit dependencies for vulnerabilities

### **Performance Guidelines**
1. **Lazy Loading**: Use `ListView.builder` for large lists
2. **Image Optimization**: Use appropriate image formats and sizes
3. **Memory Management**: Dispose controllers and streams
4. **Build Optimization**: Use `const` constructors where possible

### **Error Handling**
```dart
// ✅ Good: Comprehensive error handling
Future<void> fetchUserData() async {
  try {
    final userData = await _apiService.getUserData();
    _user = userData;
    notifyListeners();
  } on NetworkException catch (e) {
    _showErrorSnackBar('Network error: ${e.message}');
  } on ServerException catch (e) {
    _showErrorSnackBar('Server error: ${e.message}');
  } catch (e) {
    _showErrorSnackBar('Unexpected error occurred');
    debugPrint('Unexpected error: $e');
  }
}
```

### **State Management Best Practices**
```dart
// ✅ Good: Clear state management
class BookingProvider extends ChangeNotifier {
  final List<Booking> _bookings = [];
  bool _isLoading = false;
  String? _error;
  
  List<Booking> get bookings => List.unmodifiable(_bookings);
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  Future<void> loadBookings() async {
    _setLoading(true);
    _clearError();
    
    try {
      _bookings.clear();
      _bookings.addAll(await _bookingService.getBookings());
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
  
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  void _setError(String error) {
    _error = error;
    notifyListeners();
  }
  
  void _clearError() {
    _error = null;
    notifyListeners();
  }
}
```

## 🧪 **Testing Standards**

### **Test Structure**
```
test/
├── unit/                    # Unit tests
├── widget/                  # Widget tests
├── integration/             # Integration tests
└── mocks/                   # Test mocks
```

### **Testing Requirements**
- **Unit Tests**: All business logic must be tested
- **Widget Tests**: Critical UI components
- **Integration Tests**: User flows and API interactions
- **Coverage**: Minimum 80% code coverage

### **Test Examples**
```dart
// ✅ Good: Unit test
void main() {
  group('AuthProvider', () {
    late AuthProvider authProvider;
    late MockAuthService mockAuthService;
    
    setUp(() {
      mockAuthService = MockAuthService();
      authProvider = AuthProvider(mockAuthService);
    });
    
    test('should login successfully with valid credentials', () async {
      // Arrange
      when(mockAuthService.login('test@example.com', 'password'))
          .thenAnswer((_) async => User(id: '1', email: 'test@example.com'));
      
      // Act
      await authProvider.login('test@example.com', 'password');
      
      // Assert
      expect(authProvider.user?.email, equals('test@example.com'));
      expect(authProvider.isLoading, isFalse);
    });
  });
}
```

## 📱 **Platform-Specific Guidelines**

### **iOS Guidelines**
- **Human Interface Guidelines**: Follow Apple's design principles
- **Accessibility**: Support VoiceOver and Dynamic Type
- **Privacy**: Implement proper privacy permissions
- **Performance**: Optimize for iOS memory management

### **Android Guidelines**
- **Material Design**: Follow Google's design principles
- **Back Navigation**: Handle Android back button properly
- **Permissions**: Request permissions at runtime
- **Performance**: Optimize for various Android devices

### **Cross-Platform Considerations**
```dart
// ✅ Good: Platform-specific implementations
Widget build(BuildContext context) {
  return Platform.isIOS
      ? CupertinoButton(
          onPressed: onPressed,
          child: Text('iOS Button'),
        )
      : ElevatedButton(
          onPressed: onPressed,
          child: Text('Android Button'),
        );
}
```

## 🔒 **Security Guidelines**

### **Data Protection**
- **Sensitive Data**: Use `flutter_secure_storage` for tokens
- **API Keys**: Never commit API keys to version control
- **Input Validation**: Validate all user inputs
- **HTTPS Only**: Use secure connections for all API calls

### **Authentication**
```dart
// ✅ Good: Secure authentication
class AuthService {
  static const _storage = FlutterSecureStorage();
  
  Future<void> storeToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }
  
  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }
  
  Future<void> clearToken() async {
    await _storage.delete(key: 'auth_token');
  }
}
```

## 📊 **Performance Monitoring**

### **Key Metrics**
- **App Launch Time**: < 3 seconds
- **Screen Transition**: < 500ms
- **API Response**: < 2 seconds
- **Memory Usage**: Monitor for leaks
- **Battery Usage**: Optimize for efficiency

### **Monitoring Tools**
- **Flutter DevTools**: For development debugging
- **Firebase Performance**: For production monitoring
- **Crashlytics**: For crash reporting
- **Analytics**: For user behavior tracking

## 🚀 **Deployment Guidelines**

### **Build Configuration**
```yaml
# pubspec.yaml
version: 1.0.0+1  # Semantic versioning

# Build variants
flutter build apk --release --split-per-abi
flutter build ios --release
```

### **Release Process**
1. **Code Review**: All changes must be reviewed
2. **Testing**: Pass all automated tests
3. **Version Bump**: Update version numbers
4. **Build**: Create release builds
5. **Deploy**: Submit to app stores
6. **Monitor**: Track release metrics

### **Version Control**
- **Git Flow**: Use feature branches
- **Commit Messages**: Follow conventional commits
- **Pull Requests**: Required for all changes
- **Code Review**: Minimum 2 approvals

## 📋 **Code Review Checklist**

### **Before Submitting PR**
- [ ] Code follows project structure
- [ ] All tests pass
- [ ] UI follows design guidelines
- [ ] Performance optimized
- [ ] Error handling implemented
- [ ] Documentation updated
- [ ] No hardcoded values
- [ ] Theme support included
- [ ] Responsive design implemented
- [ ] Accessibility considered

### **Review Criteria**
- **Functionality**: Does it work as expected?
- **Code Quality**: Is the code clean and maintainable?
- **Performance**: Are there any performance issues?
- **Security**: Are there any security vulnerabilities?
- **Testing**: Are there adequate tests?
- **Documentation**: Is the code well documented?

## 🛠️ **Development Tools**

### **Required Tools**
- **Flutter SDK**: Latest stable version
- **Dart SDK**: Included with Flutter
- **VS Code**: With Flutter extension
- **Git**: Version control
- **Xcode**: For iOS development
- **Android Studio**: For Android development

### **Recommended Extensions**
- **Flutter**: Official Flutter extension
- **Dart**: Dart language support
- **Bracket Pair Colorizer**: Code readability
- **GitLens**: Git integration
- **Error Lens**: Inline error display

## 📚 **Documentation Standards**

### **Code Documentation**
```dart
/// A service that handles user authentication
/// 
/// This service provides methods for user login, logout,
/// and token management using secure storage.
class AuthService {
  /// Authenticates a user with email and password
  /// 
  /// Returns a [User] object if authentication is successful.
  /// Throws [AuthException] if credentials are invalid.
  Future<User> login(String email, String password) async {
    // Implementation
  }
}
```

### **API Documentation**
- **Endpoint Documentation**: All API endpoints documented
- **Request/Response Examples**: Include sample data
- **Error Codes**: Document all possible error responses
- **Authentication**: Document auth requirements

## 🎯 **Quality Assurance**

### **Code Quality Metrics**
- **Cyclomatic Complexity**: Keep functions simple
- **Code Duplication**: < 5% duplication
- **Test Coverage**: > 80% coverage
- **Performance**: Meet performance benchmarks
- **Security**: Pass security audits

### **Automated Checks**
- **Linting**: Run `flutter analyze`
- **Formatting**: Run `dart format`
- **Testing**: Run `flutter test`
- **Build**: Verify builds succeed

---

## 🚀 **Quick Start Commands**

### **Development**
```bash
# Install dependencies
flutter pub get

# Run app
flutter run

# Run tests
flutter test

# Analyze code
flutter analyze

# Format code
dart format .
```

### **Build**
```bash
# Android APK
flutter build apk --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

### **Code Quality**
```bash
# Full analysis
flutter analyze --no-fatal-infos

# Run all tests
flutter test --coverage

# Check dependencies
flutter pub deps
```

---

*These guidelines ensure consistent, maintainable, and high-quality code across the MUA Match project. Follow these standards for all development work.*
