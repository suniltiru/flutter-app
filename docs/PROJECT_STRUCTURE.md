# MUA Match - Project Structure

## 📁 Project Overview

This document provides a comprehensive overview of the MUA Match application's architecture and file organization. The project follows a **feature-based architecture** for better scalability and maintainability.

---

## 🏗️ Architecture Pattern

**Feature-First Architecture**: The codebase is organized by features/modules rather than technical layers. This approach:
- Makes it easier to locate code related to specific features
- Improves code reusability and maintainability
- Facilitates team collaboration by reducing conflicts
- Enables easier onboarding for new developers

---

## 📂 Directory Structure

```
lib/
├── main.dart                          # Application entry point
│
├── core/                              # Core functionality & infrastructure
│   ├── config/                        # App configuration files
│   ├── constants/                     # App-wide constants
│   ├── l10n/                          # Localization files
│   │   ├── app_en.arb                 # English translations
│   │   └── app_nl.arb                 # Dutch translations
│   ├── providers/                     # State management providers
│   │   ├── auth_provider.dart         # Authentication state
│   │   ├── booking_provider.dart      # Booking state
│   │   ├── chat_provider.dart         # Chat state
│   │   ├── language_provider.dart     # Language/locale state
│   │   ├── mua_provider.dart          # MUA data state
│   │   ├── navigation_provider.dart   # Navigation state
│   │   ├── notification_provider.dart # Notification state
│   │   ├── theme_provider.dart        # Theme/dark mode state
│   │   └── version_provider.dart      # App version state
│   ├── services/                      # Business logic & API services
│   │   ├── ai_service.dart            # AI/ML integration
│   │   ├── booking_service.dart       # Booking operations
│   │   ├── geodb_service.dart         # Location/geo services
│   │   ├── github_version_service.dart# Version checking
│   │   ├── logger_service.dart        # Logging utility
│   │   ├── simple_chat_service.dart   # Chat functionality
│   │   ├── socket_chat_service.dart   # Real-time chat
│   │   ├── storage_service.dart       # Local storage
│   │   └── user_data_service.dart     # User data management
│   └── utils/                         # Utility functions & helpers
│
├── features/                          # Feature modules
│   ├── auth/                          # Authentication feature
│   │   ├── screens/                   # Auth-related screens
│   │   │   ├── account_type_screen.dart
│   │   │   ├── account_type_selection_screen.dart
│   │   │   ├── auth_wrapper_screen.dart
│   │   │   ├── login_screen.dart
│   │   │   ├── new_password_screen.dart
│   │   │   ├── onboarding_screen.dart
│   │   │   ├── onboarding2_screen.dart
│   │   │   ├── onboarding3_screen.dart
│   │   │   ├── reset_password_screen.dart
│   │   │   ├── signup_screen.dart
│   │   │   ├── splash_screen.dart
│   │   │   ├── verify_email_screen.dart
│   │   │   └── welcome_screen.dart
│   │   └── widgets/                   # Auth-specific widgets
│   │
│   ├── chat/                          # Chat feature
│   │   ├── screens/
│   │   │   ├── chat_list_screen.dart  # Chat conversations list
│   │   │   ├── chat_screen.dart       # Individual chat view
│   │   │   └── simple_chat_list_screen.dart
│   │   └── widgets/                   # Chat-specific widgets
│   │
│   ├── client/                        # Client-side features
│   │   ├── screens/
│   │   │   ├── booking_screen.dart    # Create new booking
│   │   │   ├── bookings_history_screen.dart
│   │   │   ├── bookings_screen.dart   # View all bookings
│   │   │   ├── edit_profile_screen.dart
│   │   │   ├── explore_screen.dart    # Discover MUAs
│   │   │   ├── find_mua_screen.dart   # Search MUAs
│   │   │   ├── home_screen.dart       # Client dashboard
│   │   │   ├── main_screen.dart       # Main navigation wrapper
│   │   │   ├── profile_screen.dart    # Client profile
│   │   │   └── search_screen.dart     # Search functionality
│   │   └── widgets/
│   │       └── bottom_navigation.dart # Client bottom nav bar
│   │
│   └── mua/                           # MUA (Makeup Artist) features
│       ├── screens/
│       │   ├── mua_availability_screen.dart  # Manage availability
│       │   ├── mua_booking_screen.dart       # View/manage bookings
│       │   ├── mua_dashboard_screen.dart     # MUA main dashboard
│       │   ├── mua_earnings_screen.dart      # Revenue & stats
│       │   ├── mua_onboarding_screen.dart    # MUA registration
│       │   ├── mua_onboarding_wizard_screen.dart # Step-by-step setup
│       │   ├── mua_profile_edit_screen.dart  # Edit MUA profile
│       │   ├── mua_profile_screen.dart       # View MUA profile
│       │   └── mua_services_screen.dart      # Manage services
│       └── widgets/
│           └── mua_bottom_navigation.dart    # MUA bottom nav bar
│
└── shared/                            # Shared resources
    ├── models/                        # Data models
    │   ├── booking_model.dart         # Booking data structure
    │   ├── chat_model.dart            # Chat data structure
    │   ├── message_model.dart         # Message data structure
    │   └── mua_data.dart              # MUA data structure
    └── widgets/                       # Reusable UI components
        ├── ai_assistant_modal.dart    # AI booking assistant
        ├── city_search_dropdown.dart  # City selection widget
        ├── custom_logo.dart           # App logo component
        ├── notification_settings_screen.dart
        ├── notifications_screen.dart  # Notifications view
        ├── privacy_policy_screen.dart # Privacy policy display
        ├── settings_screen.dart       # App settings
        ├── studio_info_screen.dart    # Studio information
        └── success_animation.dart     # Success feedback animation
```

---

## 🎯 Module Responsibilities

### **Core Module**
- **Purpose**: Houses all cross-cutting concerns and infrastructure
- **Contents**:
  - Configuration and constants
  - State management (Providers)
  - Services (business logic, API calls, external integrations)
  - Utilities and helper functions
  - Localization files

### **Features Module**

#### **Auth Feature**
- User authentication (login, signup, password reset)
- Email verification
- Onboarding flow for new users
- Account type selection (Client vs MUA)
- Session management wrapper

#### **Chat Feature**
- Real-time messaging
- Chat list/conversations
- Message history
- Socket-based communication

#### **Client Feature**
- Client dashboard and home screen
- MUA discovery and search
- Booking creation and management
- Profile management
- Main navigation structure

#### **MUA Feature**
- MUA dashboard with bookings, agenda, statistics
- MUA onboarding wizard (multi-step setup)
- Availability management
- Service and pricing management
- Portfolio and profile editing
- Earnings tracking

### **Shared Module**
- **Models**: Data structures used across multiple features
- **Widgets**: Reusable UI components (settings, notifications, etc.)

---

## 🔗 Import Guidelines

### Importing from Core
```dart
import '../core/providers/auth_provider.dart';
import '../core/services/booking_service.dart';
```

### Importing from Features
```dart
import '../features/auth/screens/login_screen.dart';
import '../features/client/widgets/bottom_navigation.dart';
```

### Importing from Shared
```dart
import '../shared/models/booking_model.dart';
import '../shared/widgets/custom_logo.dart';
```

---

## 🛠️ Technology Stack

- **Framework**: Flutter 3.x
- **State Management**: Provider
- **Local Storage**: SharedPreferences
- **Internationalization**: flutter_localizations (EN, NL)
- **UI Components**: Material Design 3
- **Animations**: flutter_animate

---

## 📱 App Flow

### Client Flow
```
Splash → Welcome → Login/Signup → Account Type Selection → Client Dashboard
                                                          ↓
                    Home → Explore → Bookings → Chat → Profile
```

### MUA Flow
```
Splash → Welcome → Login/Signup → Account Type Selection → MUA Onboarding Wizard
                                                          ↓
                    MUA Dashboard (Bookings, Agenda, Statistics, Profile)
```

---

## 🚀 Getting Started for Developers

### Prerequisites
- Flutter SDK 3.0+
- Dart 3.0+
- iOS/Android development environment

### Setup
1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Run `flutter run` to start the app

### Development Guidelines
1. **Feature Development**: Add new features in the `features/` directory
2. **Shared Components**: Place reusable widgets in `shared/widgets/`
3. **Business Logic**: Keep business logic in `core/services/`
4. **State Management**: Use providers in `core/providers/`

---

## 📝 Best Practices

1. **Separation of Concerns**: Keep UI, business logic, and data separate
2. **Naming Conventions**:
   - Screens: `*_screen.dart`
   - Widgets: `*_widget.dart` or descriptive names
   - Services: `*_service.dart`
   - Providers: `*_provider.dart`
   - Models: `*_model.dart`
3. **Feature Isolation**: Features should be as independent as possible
4. **Shared Resources**: Only move to `shared/` when used by 3+ features

---

## 🔄 Future Enhancements

- Add `core/utils/` for helper functions (date formatting, validators, etc.)
- Add `core/constants/` for app-wide constants (colors, strings, API endpoints)
- Consider adding tests in a `test/` directory mirroring the lib structure
- Add API integration layer in `core/services/api/`

---

## 👥 Team Collaboration

- **Frontend Team**: Focus on `features/` and `shared/widgets/`
- **Backend Team**: Interface through `core/services/`
- **Design Team**: UI components in `shared/widgets/`
- **DevOps**: Configuration in `core/config/`

---

## 📞 Contact

For questions about the project structure, reach out to the development team.

---

**Last Updated**: October 2025
**Version**: 3.0
**Maintained By**: MUA Match Development Team

