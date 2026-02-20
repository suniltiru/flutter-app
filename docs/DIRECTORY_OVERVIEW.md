# 📁 MUA Match - Directory Overview

## Quick Reference Guide

This is a visual guide to help you quickly locate files in the project.

---

## 🎯 "Where do I find...?"

### Authentication & User Management
```
lib/features/auth/
├── screens/
│   ├── login_screen.dart              ← Login page
│   ├── signup_screen.dart             ← Registration page
│   ├── welcome_screen.dart            ← First screen users see
│   ├── splash_screen.dart             ← App loading screen
│   ├── verify_email_screen.dart       ← Email verification
│   ├── reset_password_screen.dart     ← Password reset
│   ├── auth_wrapper_screen.dart       ← Post-login routing logic
│   ├── account_type_selection_screen.dart ← Client vs MUA selection
│   └── onboarding*.dart               ← App introduction screens
```

### Client Features
```
lib/features/client/
├── screens/
│   ├── main_screen.dart               ← Main navigation wrapper
│   ├── home_screen.dart               ← Client dashboard
│   ├── explore_screen.dart            ← Instagram-style MUA discovery
│   ├── search_screen.dart             ← Search MUAs with filters
│   ├── booking_screen.dart            ← Create new booking
│   ├── bookings_screen.dart           ← View all bookings
│   ├── profile_screen.dart            ← Client profile (with bookings tab)
│   └── edit_profile_screen.dart       ← Edit client profile
└── widgets/
    └── bottom_navigation.dart         ← Bottom nav bar
```

### MUA (Makeup Artist) Features
```
lib/features/mua/
├── screens/
│   ├── mua_dashboard_screen.dart      ← MUA main dashboard
│   ├── mua_onboarding_wizard_screen.dart ← 6-step setup wizard
│   ├── mua_profile_screen.dart        ← View MUA profile
│   ├── mua_profile_edit_screen.dart   ← Edit MUA profile
│   ├── mua_availability_screen.dart   ← Manage availability
│   ├── mua_services_screen.dart       ← Manage services & pricing
│   ├── mua_earnings_screen.dart       ← Revenue & statistics
│   └── mua_booking_screen.dart        ← Manage client bookings
└── widgets/
    └── mua_bottom_navigation.dart     ← MUA bottom nav bar
```

### Chat Features
```
lib/features/chat/
└── screens/
    ├── chat_screen.dart               ← Individual chat conversation
    ├── chat_list_screen.dart          ← List of all chats
    └── simple_chat_list_screen.dart   ← Simplified chat list
```

### Shared Components
```
lib/shared/
├── models/                            ← Data structures
│   ├── booking_model.dart             ← Booking data
│   ├── chat_model.dart                ← Chat data
│   ├── message_model.dart             ← Message data
│   └── mua_data.dart                  ← MUA data
└── widgets/                           ← Reusable UI components
    ├── ai_assistant_modal.dart        ← AI booking wizard
    ├── settings_screen.dart           ← App settings
    ├── notifications_screen.dart      ← Notifications view
    ├── custom_logo.dart               ← App logo
    └── ...
```

### Core Infrastructure
```
lib/core/
├── config/                            ← App configuration
├── constants/                         ← App-wide constants
├── l10n/                              ← Translations (EN, NL)
│   ├── app_en.arb
│   └── app_nl.arb
├── providers/                         ← State management
│   ├── auth_provider.dart             ← Authentication state
│   ├── booking_provider.dart          ← Booking state
│   ├── chat_provider.dart             ← Chat state
│   ├── theme_provider.dart            ← Theme/dark mode
│   └── ...
└── services/                          ← Business logic & API
    ├── booking_service.dart           ← Booking operations
    ├── ai_service.dart                ← AI integration
    ├── storage_service.dart           ← Local storage
    ├── simple_chat_service.dart       ← Chat functionality
    └── ...
```

---

## 🎨 Screen Flow Diagram

### Client Journey
```
Splash → Welcome → Login/Signup → Email Verify → Account Type
                                                       ↓
                                                   Client Selected
                                                       ↓
                          ┌────────────────────────────┴────────────────────────────┐
                          │                                                         │
                     Home Screen                                              Profile Screen
                          ↓                                                         ↓
    ┌─────────────────────┼─────────────────────┐                      ┌───────────┴───────────┐
    │                     │                     │                      │                       │
Explore Screen      Search Screen         Booking Screen          Bookings Tab          Favorites Tab
    │                     │                     │
    └────────────> MUA Profile ────────────────┘
                          │
                    Chat Screen
```

### MUA Journey
```
Splash → Welcome → Login/Signup → Email Verify → Account Type
                                                       ↓
                                                   MUA Selected
                                                       ↓
                                            MUA Onboarding Wizard
                                            (6 steps: Services, Profile,
                                             Prices, Hours, Portfolio, Publish)
                                                       ↓
                                                 MUA Dashboard
                          ┌────────────────────────────┴────────────────────────────┐
                          │                     │                     │             │
                     Bookings               Agenda            Statistics       Profile
                          │                     │                     │             │
                  (Accept/Reject)         (Calendar)          (Revenue)    (Edit Services)
```

---

## 🔍 Common Tasks

### Task: Add a new screen for clients
```
1. Create file: lib/features/client/screens/my_new_screen.dart
2. Import in navigation: lib/features/client/screens/main_screen.dart
3. Add route if needed
```

### Task: Add a new screen for MUAs
```
1. Create file: lib/features/mua/screens/my_new_screen.dart
2. Import in MUA dashboard: lib/features/mua/screens/mua_dashboard_screen.dart
3. Add navigation link
```

### Task: Create a reusable widget
```
1. Create file: lib/shared/widgets/my_widget.dart
2. Import where needed: import '../../../shared/widgets/my_widget.dart';
```

### Task: Add a new API service
```
1. Create file: lib/core/services/my_service.dart
2. Add methods with mock data initially
3. Import in relevant provider: import '../../core/services/my_service.dart';
```

### Task: Add a new data model
```
1. Create file: lib/shared/models/my_model.dart
2. Define class with fields, toJson(), fromJson()
3. Import where needed: import '../../../shared/models/my_model.dart';
```

### Task: Add a new state provider
```
1. Create file: lib/core/providers/my_provider.dart
2. Extend ChangeNotifier
3. Register in main.dart's MultiProvider
4. Import where needed: import '../../core/providers/my_provider.dart';
```

---

## 📏 Import Path Examples

### From a client screen to...
```dart
// Import a provider
import '../../../core/providers/auth_provider.dart';

// Import a service
import '../../../core/services/booking_service.dart';

// Import a model
import '../../../shared/models/booking_model.dart';

// Import a shared widget
import '../../../shared/widgets/custom_logo.dart';

// Import another client screen
import 'home_screen.dart';  // Same directory

// Import MUA screen
import '../../mua/screens/mua_profile_screen.dart';

// Import chat screen
import '../../chat/screens/chat_screen.dart';
```

### From a provider to...
```dart
// Import a service (same level, different folder)
import '../services/booking_service.dart';

// Import a model
import '../../shared/models/booking_model.dart';
```

### From main.dart to...
```dart
// Import a provider
import 'core/providers/auth_provider.dart';

// Import a service
import 'core/services/storage_service.dart';

// Import a screen
import 'features/auth/screens/splash_screen.dart';
```

---

## 🎯 File Naming Conventions

- **Screens**: `*_screen.dart` (e.g., `login_screen.dart`)
- **Widgets**: Descriptive names (e.g., `bottom_navigation.dart`)
- **Services**: `*_service.dart` (e.g., `booking_service.dart`)
- **Providers**: `*_provider.dart` (e.g., `auth_provider.dart`)
- **Models**: `*_model.dart` or descriptive (e.g., `booking_model.dart`, `mua_data.dart`)

---

## 📊 Project Statistics

- **Total Screens**: ~40
- **Total Widgets**: ~10
- **Total Providers**: 9
- **Total Services**: 9
- **Total Models**: 4
- **Features**: 4 (Auth, Client, MUA, Chat)

---

## 💡 Tips for Navigation

1. **Use VS Code's Quick Open**: Press `Cmd/Ctrl + P` and type the filename
2. **Follow imports**: Click on any import statement to jump to that file
3. **Use search**: Search for class names or function names across the project
4. **Check this guide**: When unsure, refer back to this overview

---

**Last Updated**: October 2025

