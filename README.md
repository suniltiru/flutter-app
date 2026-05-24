# MUA Match - Makeup Artist Marketplace

Een professionele Flutter applicatie die makeup artists (MUAs) verbindt met klanten voor naadloze beauty service boekingen en management.

---

## 📋 Inhoudsopgave

- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Project Structuur](#-project-structuur)
- [Installatie](#-installatie)
- [Backend Integratie](#-backend-integratie)
- [Architectuur](#-architectuur)
- [State Management](#-state-management)
- [Documentatie](#-documentatie)

---

## ✨ Features

### Voor Klanten (Clients)
- 🔍 **Zoek & Ontdek** - Vind makeup artists op locatie, specialiteit en prijs
- 📅 **Boekingen** - Eenvoudig boeken en beheren van afspraken
- 💬 **Real-time Chat** - Direct communiceren met MUAs
- ⭐ **Reviews** - Lees en schrijf reviews
- ❤️ **Favorieten** - Bewaar favoriete MUAs
- 🔔 **Notificaties** - Blijf op de hoogte van boekingen en berichten

### Voor Makeup Artists (MUAs)
- 📊 **Dashboard** - Overzicht van boekingen en verdiensten
- 📅 **Agenda Beheer** - Beheer beschikbaarheid en afspraken
- 💰 **Verdiensten Tracking** - Inzicht in inkomsten en statistieken
- 🎨 **Portfolio** - Toon je werk aan potentiële klanten
- 💬 **Chat** - Communiceer met klanten
- 📈 **Analytics** - Inzicht in boekingen en beoordelingen

### Algemeen
- 🔐 **Authenticatie** - Veilig inloggen en registreren
- 👤 **Profiel Beheer** - Volledig aanpasbaar gebruikersprofiel
- 🌙 **Dark/Light Mode** - Thema ondersteuning
- 🌍 **Meertalig** - Nederlands en Engels
- 📱 **Cross-platform** - iOS, Android, en Web ready
- 🔄 **Auto Update** - Automatische versie controle via GitHub Releases

---

## 🛠 Tech Stack

### Frontend
- **Framework**: Flutter 3.24.5
- **Language**: Dart 3.5.4
- **State Management**: Provider
- **Architecture**: Clean Architecture + MVVM
- **Lokalisatie**: flutter_localizations + intl

### Dependencies (Belangrijkste)
```yaml
# State Management
provider: ^6.1.2

# Backend Communication
http: ^1.2.2

# UI & Animations
lottie: ^3.1.2
flutter_animate: ^4.5.0
flutter_svg: ^2.0.10+1

# Local Storage
shared_preferences: ^2.3.2

# Media
cached_network_image: ^3.4.1
image_picker: ^1.1.2

# Utilities
url_launcher: ^6.3.1
fl_chart: ^0.69.0
table_calendar: ^3.1.2
```

---

## 📁 Project Structuur

```
MUA MATCH - V3/
│
├── android/                    # Android platform code
├── ios/                        # iOS platform code
├── assets/                     # Static assets
│   ├── images/                # App images
│   │   ├── mua_banners/      # MUA banner images
│   │   └── placeholders/     # Placeholder images
│   ├── nav-icons/            # Navigation icons
│   └── onboarding/           # Onboarding screens
│
├── lib/                       # Main application code
│   ├── main.dart             # App entry point
│   │
│   ├── core/                 # Core functionality
│   │   ├── config/          # App configuration
│   │   ├── l10n/            # Localization files
│   │   │   ├── app_en.arb   # English translations
│   │   │   └── app_nl.arb   # Dutch translations
│   │   │
│   │   ├── providers/       # State management
│   │   │   ├── auth_provider.dart
│   │   │   ├── booking_provider.dart
│   │   │   ├── chat_provider.dart
│   │   │   ├── language_provider.dart
│   │   │   ├── mua_provider.dart
│   │   │   ├── navigation_provider.dart
│   │   │   ├── notification_provider.dart
│   │   │   ├── theme_provider.dart
│   │   │   └── version_provider.dart
│   │   │
│   │   └── services/        # Business logic services
│   │       ├── ai_service.dart
│   │       ├── booking_service.dart
│   │       ├── geodb_service.dart
│   │       ├── github_version_service.dart
│   │       ├── logger_service.dart
│   │       ├── simple_chat_service.dart
│   │       ├── socket_chat_service.dart
│   │       ├── storage_service.dart
│   │       └── user_data_service.dart
│   │
│   ├── features/             # Feature modules
│   │   ├── auth/            # Authentication
│   │   │   └── screens/
│   │   │       ├── splash_screen.dart
│   │   │       ├── welcome_screen.dart
│   │   │       ├── login_screen.dart
│   │   │       ├── signup_screen.dart
│   │   │       ├── onboarding_screen.dart
│   │   │       └── ...
│   │   │
│   │   ├── client/          # Client-specific features
│   │   │   ├── screens/
│   │   │   │   ├── main_screen.dart
│   │   │   │   ├── home_screen.dart
│   │   │   │   ├── explore_screen.dart
│   │   │   │   ├── find_mua_screen.dart
│   │   │   │   ├── booking_screen.dart
│   │   │   │   ├── bookings_screen.dart
│   │   │   │   └── profile_screen.dart
│   │   │   └── widgets/
│   │   │       └── bottom_navigation.dart
│   │   │
│   │   ├── mua/             # MUA-specific features
│   │   │   ├── screens/
│   │   │   │   ├── mua_dashboard_screen.dart
│   │   │   │   ├── mua_booking_screen.dart
│   │   │   │   ├── mua_availability_screen.dart
│   │   │   │   ├── mua_earnings_screen.dart
│   │   │   │   ├── mua_profile_screen.dart
│   │   │   │   ├── mua_services_screen.dart
│   │   │   │   └── ...
│   │   │   └── widgets/
│   │   │       └── mua_bottom_navigation.dart
│   │   │
│   │   └── chat/            # Chat functionality
│   │       └── screens/
│   │           ├── chat_list_screen.dart
│   │           ├── chat_screen.dart
│   │           └── simple_chat_list_screen.dart
│   │
│   └── shared/              # Shared resources
│       ├── models/          # Data models
│       │   ├── booking_model.dart
│       │   ├── chat_model.dart
│       │   ├── message_model.dart
│       │   └── mua_data.dart
│       │
│       └── widgets/         # Shared widgets
│           ├── ai_assistant_modal.dart
│           ├── city_search_dropdown.dart
│           ├── custom_logo.dart
│           ├── notification_settings_screen.dart
│           ├── notifications_screen.dart
│           ├── privacy_policy_screen.dart
│           ├── settings_screen.dart
│           ├── studio_info_screen.dart
│           └── success_animation.dart
│
├── docs/                     # Documentation
│   ├── API_SPECIFICATION.md  # Complete API documentation
│   ├── DATA_MODELS.md        # Data models & database schema
│   ├── BACKEND_INTEGRATION.md
│   ├── PROJECT_STRUCTURE.md
│   ├── FLUTTER_DEVELOPMENT_RULES.md
│   └── ...
│
├── pubspec.yaml             # Dependencies & project config
├── analysis_options.yaml    # Linter configuration
└── l10n.yaml               # Localization configuration
```

---

## 🚀 Installatie

### Vereisten

- Flutter SDK (3.5.4 of hoger)
- Dart SDK (3.5.4 of hoger)
- iOS/Android development omgeving
- Git

### Stappen

1. **Clone het repository:**
```bash
git clone https://github.com/yourusername/mua-match.git
cd "MUA MATCH - V3"
```

2. **Installeer dependencies:**
```bash
flutter pub get
```

3. **Genereer localization files:**
```bash
flutter gen-l10n
```

4. **Run de app:**
```bash
# Voor development
flutter run

# Voor specifiek platform
flutter run -d chrome     # Web
flutter run -d ios         # iOS
flutter run -d android     # Android
```

5. **Build voor productie:**
```bash
# iOS
flutter build ios --release

# Android
flutter build apk --release
flutter build appbundle --release

# Web
flutter build web --release
```

---

## 🔌 Backend Integratie

### API Endpoints

De app verwacht de volgende backend endpoints. Zie `docs/API_SPECIFICATION.md` voor volledige documentatie.

**Base URL:**
```
Production: https://api.muamatch.com/v1
Development: http://localhost:3000/api
```

**Belangrijkste Endpoints:**

```
Authentication:
POST   /auth/register
POST   /auth/login
POST   /auth/reset-password

Users:
GET    /users/:userId
PUT    /users/:userId

MUAs:
GET    /muas/:muaId
GET    /muas/search
PUT    /muas/:muaId

Bookings:
POST   /bookings
GET    /bookings/user/:userId
GET    /bookings/mua/:muaId
PATCH  /bookings/:bookingId/status

Chat:
POST   /chats
GET    /chats/user/:userId
GET    /chats/:chatId/messages
POST   /chats/:chatId/messages

Reviews:
POST   /reviews
GET    /reviews/mua/:muaId

Notifications:
GET    /notifications/:userId
PATCH  /notifications/:notificationId/read

File Upload:
POST   /upload
```

### WebSocket Connectie

Voor real-time chat en notificaties:

```
ws://api.muamatch.com/ws?userId={userId}&token={accessToken}
```

**Events:**
- `message:new` - Nieuw bericht
- `booking:status_changed` - Booking status update
- `user:online` - User online status

### Configuratie

Update de base URL in de services:

```dart
// lib/core/services/socket_chat_service.dart
static const String baseUrl = 'YOUR_BACKEND_URL';

// lib/core/services/booking_service.dart  
static const String apiUrl = 'YOUR_BACKEND_URL';
```

---

## 🏗 Architectuur

### Clean Architecture

De app volgt Clean Architecture principes met drie lagen:

1. **Presentation Layer** (`features/*/screens` & `features/*/widgets`)
   - UI components
   - Screen logic
   - User interactions

2. **Domain Layer** (`core/providers`)
   - Business logic
   - State management
   - Use cases

3. **Data Layer** (`core/services` & `shared/models`)
   - API communicatie
   - Data persistence
   - Models

### MVVM Pattern

Elke feature volgt het MVVM pattern:

```
Screen (View)
    ↓
Provider (ViewModel)
    ↓
Service (Model)
```

**Voorbeeld:**
```dart
// View
class HomeScreen extends StatelessWidget {
  Widget build(BuildContext context) {
    return Consumer<MuaProvider>(
      builder: (context, provider, child) {
        return ListView(
          children: provider.muas.map((mua) => MUACard(mua)).toList(),
        );
      },
    );
  }
}

// ViewModel
class MuaProvider extends ChangeNotifier {
  List<MUA> _muas = [];
  
  Future<void> fetchMuas() async {
    _muas = await MuaService.searchMuas();
    notifyListeners();
  }
}

// Model/Service
class MuaService {
  static Future<List<MUA>> searchMuas() async {
    final response = await http.get('/muas/search');
    return response.data.map((json) => MUA.fromJson(json)).toList();
  }
}
```

---

## 🔄 State Management

De app gebruikt **Provider** voor state management.

### Providers Overzicht

| Provider | Verantwoordelijkheid |
|----------|---------------------|
| `AuthProvider` | Authenticatie & user sessie |
| `ThemeProvider` | Dark/Light mode |
| `LanguageProvider` | Taal switching (NL/EN) |
| `NavigationProvider` | Bottom navigation state |
| `MuaProvider` | MUA data & search |
| `BookingProvider` | Boekingen beheer |
| `ChatProvider` | Chat functionaliteit |
| `NotificationProvider` | Notificaties |
| `VersionProvider` | App versie controle |

### Provider Setup

```dart
// main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await UserDataService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => MuaProvider()),
        // ... andere providers
      ],
      child: MaterialApp(/* ... */),
    );
  }
}
```

### State Consumption

```dart
// Direct access
final authProvider = Provider.of<AuthProvider>(context, listen: false);
authProvider.login(email, password);

// With rebuild
final muas = context.watch<MuaProvider>().muas;

// Consumer widget
Consumer<BookingProvider>(
  builder: (context, bookingProvider, child) {
    return Text('${bookingProvider.bookings.length} bookings');
  },
)
```

---

## 📚 Documentatie

### Voor Developers

- **[API Specification](docs/API_SPECIFICATION.md)** - Complete API documentatie voor backend developers
- **[Data Models](docs/DATA_MODELS.md)** - Alle data models en database schema
- **[Backend Integration](docs/BACKEND_INTEGRATION.md)** - Backend integratie handleiding
- **[Project Structure](docs/PROJECT_STRUCTURE.md)** - Gedetailleerde project structuur
- **[Flutter Development Rules](docs/FLUTTER_DEVELOPMENT_RULES.md)** - Development guidelines

### Voor Business

- **[Privacy Policy](docs/PRIVACY_POLICY.md)** - Privacy beleid
- **[Terms of Service](docs/TERMS_OF_SERVICE.md)** - Gebruiksvoorwaarden
- **[App Store Compliance](docs/APP_STORE_COMPLIANCE.md)** - App Store richtlijnen

---

## 🧪 Testing

```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test

# Generate coverage
flutter test --coverage
```

---

## 🎨 Design System

### Kleuren

```dart
// Primary Colors
const primaryColor = Color(0xFFF15E66);     // MUA Match Red
const secondaryColor = Color(0xFF2D1B1B);   // Dark Brown

// Light Theme
const lightBackground = Colors.white;
const lightSurface = Color(0xFFFFF5F5);

// Dark Theme
const darkBackground = Color(0xFF121212);
const darkSurface = Color(0xFF1E1E1E);
```

### Typography

```dart
fontFamily: 'SF Pro Display'
```

---

## 📦 Build & Release

### Versie Management

1. Update versie in `pubspec.yaml`:
```yaml
version: 1.0.2+3  # version+buildNumber
```

2. Commit en push:
```bash
git add pubspec.yaml
git commit -m "Bump version to 1.0.2"
git push
```

3. Create tag:
```bash
git tag v1.0.2
git push origin v1.0.2
```

4. De app controleert automatisch op nieuwe versies via GitHub Releases

### Build Commands

```bash
# Android APK
flutter build apk --release

# Android App Bundle (voor Play Store)
flutter build appbundle --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

---

## 🔧 Ontwikkeling

### Code Style

Het project gebruikt `flutter_lints` voor code kwaliteit:

```bash
# Analyze code
flutter analyze

# Format code
dart format .
```

### Hot Reload

```bash
# Start met hot reload
flutter run

# Druk 'r' voor reload
# Druk 'R' voor restart
# Druk 'q' voor quit
```

### Debugging

```dart
// Logger service gebruiken
import 'package:mua_match/core/services/logger_service.dart';

LoggerService.debug('Debug message');
LoggerService.info('Info message');
LoggerService.warning('Warning message');
LoggerService.error('Error message', error: exception);
```

---

## 🤝 Contributing

1. Fork het project
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open een Pull Request

---

## 📄 License

Dit project is eigendom van MUA Match en is niet voor publiek gebruik.

---

## 📞 Contact & Support

Voor vragen of ondersteuning:
- **Email**: support@muamatch.com
- **Website**: https://muamatch.com
- **GitHub Issues**: Voor technische problemen

---

## 🗺 Roadmap

### Versie 1.1 (Q2 2024)
- [ ] Video call functionaliteit
- [ ] Geavanceerde zoekfilters
- [ ] Portfolio builder voor MUAs
- [ ] Payment integratie

### Versie 1.2 (Q3 2024)
- [ ] AI makeup style recommender
- [ ] Social media sharing
- [ ] Loyalty programma
- [ ] Multi-language support uitbreiding

---

## � Production Readiness Audit & Master TODO

A comprehensive, evidence‑mapped Production Readiness Audit and prioritized Master TODO have been added to `docs/PRODUCTION_READINESS_AUDIT_AND_MASTER_TODO.md` (created 20‑Feb‑2026).

- Contents: Executive summary, file‑level evidence, prioritized P0/P1/P2 TODOs, execution plan, issue templates.
- Action: Review and assign P0 tasks (auth, bookings, chat, upload, payments).

See: [Production Readiness Audit & Master TODO](docs/PRODUCTION_READINESS_AUDIT_AND_MASTER_TODO.md)

---

## �📊 Status

![Flutter](https://img.shields.io/badge/Flutter-3.24.5-blue)
![Dart](https://img.shields.io/badge/Dart-3.5.4-blue)
![License](https://img.shields.io/badge/License-Proprietary-red)
![Status](https://img.shields.io/badge/Status-Active-green)

---

**Made with ❤️ by the MUA Match Team**
