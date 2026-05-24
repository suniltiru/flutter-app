# Secondary Production-Readiness Audit & Clean Master TODO
**Auditor:** GitHub Copilot  
**Date:** 20 February 2026  
**Subject:** MUA Match — Flutter Frontend  
**Methodology:** Independent codebase inspection. All findings cite exact file + line evidence. Raptor audit treated as unverified hypothesis. Mock / simulated data = NOT IMPLEMENTED.

---

## Table of Contents
1. [Raptor Audit Validation](#1-raptor-audit-validation)
2. [Missed Issue Detection](#2-missed-issue-detection)
3. [Flow Completeness Re-Audit](#3-flow-completeness-re-audit)
4. [Backend Contract Requirements](#4-backend-contract-requirements)
5. [Frontend Architecture Re-Audit](#5-frontend-architecture-re-audit)
6. [State Management Gap Analysis](#6-state-management-gap-analysis)
7. [Production Blocker Identification](#7-production-blocker-identification)
8. [Clean Master TODO List](#8-clean-master-todo-list)
9. [Flow Completion TODO](#9-flow-completion-todo)
10. [Execution Order Plan](#10-execution-order-plan)
11. [Final App Readiness Score](#11-final-app-readiness-score)

---

## 1. Raptor Audit Validation

Format: **Finding | Validation | Evidence | Notes**

---

### R-01 — Authentication is mocked locally
**Validation: VALIDATED**  
`lib/core/providers/auth_provider.dart:86-96`
```dart
_isLoggedIn = true;
_userEmail = email;
_userName = email.split('@')[0];
_userId = DateTime.now().millisecondsSinceEpoch.toString();
```
No HTTP call, no token, no session. `signInWithGoogle()` hardcodes `'google.user@gmail.com'` (line 123); `signInWithApple()` hardcodes `'apple.user@icloud.com'` (line 139). Raptor correctly identified this.

---

### R-02 — Bookings use hardcoded / static responses
**Validation: VALIDATED**  
`lib/core/services/booking_service.dart:3-168` — entire `getBookings()` returns 9 hardcoded `BookingModel` entries. `createBooking()` (line 150) delays 1 second and returns `true`. `cancelBooking()` (line 155) returns `true`. No HTTP call anywhere in the file.

---

### R-03 — Chat is in-memory / mocked
**Validation: VALIDATED**  
`lib/core/services/simple_chat_service.dart:3-30` — static `_chats` and `_messages` arrays declared at class level.  
`lib/core/services/socket_chat_service.dart:155-237` — `_getMockMessages()` and `_getMockChats()` return hardcoded data. Actual HTTP POST at line 74 targets `http://localhost:3000` with no auth header; falls back to in-memory cache silently.  
`lib/core/providers/chat_provider.dart:57-100` — `loadMessages()` returns hardcoded per-chat scripted messages, not from any service.

---

### R-04 — No centralized ApiClient
**Validation: VALIDATED**  
`lib/core/services/api_client.dart` — file does not exist (confirmed via `find`).  
`pubspec.yaml` — no `dio` or similar HTTP abstraction dependency.  
Services use raw `http` package with individual base URLs: `socket_chat_service.dart:8 = 'http://localhost:3000'`, `ai_service.dart:4 = 'http://localhost:5000/api'`. No shared auth header injection, timeout config, or error mapping.

---

### R-05 — MessageModel serialization bug
**Validation: VALIDATED (and worse than reported)**  
`lib/shared/models/message_model.dart:39`:
```dart
timestamp: DateTime.fromMillisecondsSinceEpoch(
    map['timestamp']?.millisecondsSinceEpoch ?? 0),
```
`map['timestamp']` when decoded from server JSON will be an `int`. Calling `.millisecondsSinceEpoch` on an `int` crashes at runtime (int has no such getter). `toMap()` (line 56) stores `timestamp` as a raw `DateTime` object, not an int — so round-tripping through JSON/Firestore will break.  
**Same bug in `lib/shared/models/chat_model.dart:29,32,34`:** `map['lastMessageTime']?.millisecondsSinceEpoch`, `map['createdAt']?.millisecondsSinceEpoch`, `map['updatedAt']?.millisecondsSinceEpoch` — all three fields have the identical crash-on-real-data bug.

---

### R-06 — Static MUA dataset
**Validation: VALIDATED**  
`lib/shared/models/mua_data.dart:2` — `getMockMUAs()` returns hardcoded list.  
Called from at least 6 screens:
- `lib/features/client/screens/featured_muas_screen.dart:33,48`
- `lib/features/client/screens/booking_results_screen.dart:54`
- `lib/features/client/screens/booking_search_screen.dart:73`
- `lib/features/client/screens/favorites_screen.dart:26`
- `lib/features/mua/screens/mua_booking_screen.dart:54,189,198,272`

`lib/core/providers/mua_provider.dart:48-160` — `searchMuas()` also returns a separate, independent hardcoded list without calling `MUAData`. **Two unrelated static MUA datasets exist simultaneously.**

---

### R-07 — File upload not implemented
**Validation: VALIDATED**  
`lib/core/services/upload_service.dart` — file does not exist.  
`lib/features/mua/screens/mua_onboarding_wizard_screen.dart:784` — `// Simulate API call` then `print('MUA Onboarding data: $onboardingData')` — portfolio images counted but never uploaded.  
`lib/core/services/socket_chat_service.dart:118` — `imageUrl: imagePath` stores local file path directly in message, not a CDN URL.

---

### R-08 — Payment not implemented
**Validation: VALIDATED**  
`lib/features/mua/screens/payment_screen.dart:121` — `// Simulate payment processing` followed by `await Future.delayed(const Duration(seconds: 2))` then immediate `Navigator.pushReplacement` to confirmation screen. No gateway call.  
`lib/features/client/screens/client_booking_detail_screen.dart:1647` — `// Simulate payment processing (2 seconds)` — second independent simulated payment flow.

---

### R-09 — Missing secure token storage and refresh logic
**Validation: VALIDATED**  
`pubspec.yaml` — `flutter_secure_storage` is NOT listed as a dependency.  
`lib/core/services/storage_service.dart` — uses only `SharedPreferences`. All auth data (including userId, email, account type) stored in plaintext SharedPreferences. No tokens exist at all to refresh.

---

### R-10 — Architecture mismatch: docs recommend BLoC/GetIt, code uses Provider
**Validation: VALIDATED**  
`pubspec.yaml` — only `provider: ^6.1.2` for state management. No `flutter_bloc`, `bloc`, `get_it`, `freezed`, or `injectable` present.  
All providers in `lib/core/providers/` extend `ChangeNotifier`. Docs (`FLUTTER_DEVELOPMENT_RULES.md`) specify GetIt + Bloc + Freezed.

---

### R-11 — Missing UploadService and error handling around uploads
**Validation: VALIDATED** — see R-07 above.

---

### R-12 — Notifications are mocked
**Validation: VALIDATED**  
`lib/core/providers/notification_provider.dart:37-200` — `loadNotifications()` builds a hardcoded list of fake notifications after a 1-second delay. No HTTP call. No Firebase Messaging integration.  
`pubspec.yaml` — no `firebase_messaging` or `firebase_core` dependency.

---

### R-13 — BookingProvider uses localized (Dutch) status strings inconsistent with BookingModel
**Validation: VALIDATED (MISSED ROOT CAUSE by Raptor)**  
`lib/core/providers/booking_provider.dart:44,53` — status values `'Geaccepteerd'`, `'In behandeling'`.  
`lib/shared/models/booking_model.dart:11` — BookingModel comment says `'confirmed', 'pending', 'cancelled'`.  
`lib/core/services/booking_service.dart:21,37,54` — uses `'upcoming'`, `'confirmed'`, `'pending'`, `'completed'`, `'refused'`, `'cancelled'`.  
**Three inconsistent status vocabularies exist across the same domain concept.**  
Raptor noted this but missed the third vocabulary in `booking_service.dart`.

---

### R-14 — User model missing despite docs
**Validation: VALIDATED**  
`lib/shared/models/user_model.dart` — file does not exist.  
`lib/core/providers/auth_provider.dart` — user data stored as individual string fields, not a typed model. No `User` DTO.

---

### R-15 — Race condition in AuthProvider constructor
**Validation: VALIDATED**  
`lib/core/providers/auth_provider.dart:38-43`:
```dart
AuthProvider() {
  _initializeAuth();
}
void _initializeAuth() {
  _loadPersistentState(); // async, not awaited
}
```
`_loadPersistentState()` is async and not awaited. Any consumer reading `isLoggedIn` immediately after construction may see `false` before SharedPreferences loads. No loading guard during initialization; `notifyListeners()` is called inside the async method but the initial state is stale.

---

### R-16 — MUA onboarding wizard is a placeholder
**Validation: VALIDATED**  
`lib/features/mua/screens/mua_onboarding_wizard_screen.dart:784-800`:
```dart
// Simulate API call
await Future.delayed(const Duration(seconds: 1));
print('MUA Onboarding data: $onboardingData');
```
Data is assembled correctly but only printed to console. No server call. Navigates to dashboard indicating success.

---

### R-17 — AI assistant uses localhost fallback
**Validation: PARTIALLY VALID — Raptor overstated severity**  
`lib/core/services/ai_service.dart:7-22` — does make a real HTTP POST to `'http://localhost:5000/api/chat'`. It is a real network call, not a fake call — but the URL is `localhost:5000` which will always fail in production, triggering the fallback. At runtime on device/store this falls back to `_getFallbackResponse()` 100% of the time.  
**Classification: Broken URL (not intentional mock) — effectively non-functional in production.**

---

### R-18 — Finding: "fake_confirmed_1 etc. entries"
**Validation: VALIDATED**  
`lib/features/client/screens/bookings_screen.dart:408,423` — inline `id: 'fake_confirmed_1'`, `'fake_confirmed_2'`.  
Same in `bookings_screen_new.dart:291,304` and `bookings_screen_old.dart:303,316,329`.

---

### Raptor False Positives
None identified. All core Raptor findings are confirmed by primary source inspection. One finding (R-17) is more nuanced than reported but not a false positive.

---

## 2. Missed Issue Detection

Issues NOT captured, or only partially captured, by the Raptor audit:

---

### M-01 — Two Duplicate `BookingModel` / `Booking` Classes in Same File
**File:** `lib/shared/models/booking_model.dart:1-102`  
`Booking` (line 1) and `BookingModel` (line 63) are two separate, structurally different classes in the same file. `BookingService` uses `BookingModel`; `BookingProvider` ignores `BookingModel` entirely, using `Map<String,dynamic>` with its own hardcoded data. `BookingModel` lacks `toJson()`/`fromJson()`. `Booking` has `toJson()`/`fromJson()` but is not used by any service or provider. **Three incompatible booking data representations exist.**

---

### M-02 — `BookingProvider` and `BookingService` Are Completely Disconnected
**Files:** `lib/core/providers/booking_provider.dart` and `lib/core/services/booking_service.dart`  
`booking_provider.dart:35-85` implements its own `loadBookings()` with independent hardcoded data. It never calls `BookingService`. `booking_screen.dart:483` calls `BookingService.createBooking()` directly (bypassing the provider). These two layers have no relationship. Any real backend wiring will need to untangle this.

---

### M-03 — Dead Screen Files (Production Build Bloat)
**Files:**
- `lib/features/client/screens/bookings_screen_old.dart` — old version, still contains `fake_confirmed_*` entries
- `lib/features/client/screens/bookings_screen_new.dart` — yet another variant
- `lib/features/client/screens/booking_history_screen.dart` + `booking_history_screen_new.dart` + `bookings_history_screen.dart` — three near-duplicate history screens  

Dead files bloat the build, confuse maintainers, and contain leaked fake data (e.g. `bookings_screen_old.dart:303`).

---

### M-04 — `print()` Debug Statements in Production Code
**File:** `lib/features/mua/screens/mua_onboarding_wizard_screen.dart:784`
```dart
print('MUA Onboarding data: $onboardingData');
```
Raw `print()` will appear in production console/logs. PII (email, phone, address, VAT number) is logged. This is a compliance issue.

---

### M-05 — `GitHubVersionService` Returns Hardcoded Version; `package_info_plus` Not in pubspec
**File:** `lib/core/services/github_version_service.dart:9-14`
```dart
static Future<String> getCurrentVersion() async {
  // return (await PackageInfo.fromPlatform()).version;
  return '1.0.0'; // Fallback for iOS without CocoaPods
}
```
`package_info_plus` is commented out and absent from `pubspec.yaml`. Update-check features will always report version `1.0.0` regardless of the actual build. No retry logic on the GitHub API call.

---

### M-06 — `GeoDBService` Uses Unauthenticated Public Third-Party API
**File:** `lib/core/services/geodb_service.dart:6`
```dart
static const String _baseUrl =
    'http://geodb-free-service.wirefreethought.com/v1/geo';
```
HTTP (not HTTPS), unauthenticated, rate-limited free tier. Not owned by the team. City search will fail at scale or if the free service is discontinued. No fallback.

---

### M-07 — Multiple `localhost` Hardcoded Base URLs
**Files:**
- `lib/core/services/socket_chat_service.dart:8` — `'http://localhost:3000'`
- `lib/core/services/ai_service.dart:4` — `'http://localhost:5000/api'`  

No environment configuration; no production-ready base URL mechanism. These URLs will always fail on any non-development device.

---

### M-08 — `MuaProvider.searchMuas()` Does Not Actually Filter by `_searchQuery`
**File:** `lib/core/providers/mua_provider.dart:48`  
`_searchQuery` is stored (line 31) and `setSearchQuery()` exists, but `searchMuas()` always returns the full static list regardless of the query. Client-side filtering may happen in the UI but the provider's "search" is a no-op filter. When wired to a real backend, the query parameter must actually be sent.

---

### M-09 — No Error Field in Any Provider
**Files:** `lib/core/providers/auth_provider.dart`, `booking_provider.dart`, `mua_provider.dart`, `chat_provider.dart`, `notification_provider.dart`  
All providers expose only `bool isLoading`. None expose a typed or string error field. Errors are silently swallowed (caught internally and `return false` / empty list). UI has no mechanism to display server-side error messages (invalid credentials, booking conflict, etc.).

---

### M-10 — `StorageService` Not Initialized Before Use Risk
**File:** `lib/core/services/storage_service.dart:14-17`
```dart
static Future<bool> setString(String key, String value) async {
  _prefs ??= await SharedPreferences.getInstance();
  return await _prefs!.setString(key, value);
}
```
While the lazy-init guard `??=` mitigates most cases, multiple concurrent calls before `init()` completes could cause multiple parallel `getInstance()` calls. `main.dart` calls `StorageService.init()` but `_saveAuthState()` in `AuthProvider` fires synchronously after mock login without awaiting — if init is still in progress during fast startup, the save may use a separately-initialized prefs instance. Low risk but technically a race.

---

### M-11 — `booking_screen.dart` Booking ID Is Client-Generated
**File:** `lib/features/client/screens/booking_screen.dart:469`
```dart
id: DateTime.now().millisecondsSinceEpoch.toString(),
```
Booking IDs are generated client-side from current timestamp. This is collision-prone (two bookings in the same millisecond) and bypasses server-generated IDs. When/if real bookings are persisted, the server ID must replace this.

---

### M-12 — `review_screen.dart` Has Unimplemented API TODO
**File:** `lib/features/client/screens/review_screen.dart:131`
```dart
// TODO: Implement actual API call
```
Reviews are not persisted to any backend. Raptor audit did not call this out explicitly.

---

### M-13 — Fonts Commented Out in pubspec.yaml
**File:** `pubspec.yaml:64-80`  
Poppins and ProximaNova font declarations are commented out. App relies on system fonts, violating brand consistency. Not a production blocker but a polish issue in every screen.

---

### M-14 — `ChatProvider.loadChats()` Returns Empty List
**File:** `lib/core/providers/chat_provider.dart:41-48`
```dart
Future<void> loadChats() async {
  setLoading(true);
  await Future.delayed(const Duration(seconds: 1));
  _chats = [];
  setLoading(false);
  notifyListeners();
}
```
`loadChats()` always sets `_chats = []`. The chat list screen will always be empty if it uses `ChatProvider` (as opposed to `SimpleChatService` or `SocketChatService`). This is a silent regression — three separate chat data sources exist with no single source of truth.

---

### M-15 — `UserDataService` Stores Booking & Chat History in SharedPreferences
**File:** `lib/core/services/user_data_service.dart:11-13`
```dart
static const String _bookingHistoryKey = 'booking_history';
static const String _chatHistoryKey = 'chat_history';
```
Booking and chat history are serialized to SharedPreferences (string-encoded JSON). SharedPreferences is a flat key-value store not designed for structured data. This creates silent data loss risk (key eviction by OS on low memory), no query/sort capability, and no sync with any server source.

---

## 3. Flow Completeness Re-Audit

### 3.1 Authentication
| Aspect | Detail |
|---|---|
| **Expected** | Email/password + Google/Apple login → server validates → JWT access + refresh tokens returned → tokens stored securely → user profile fetched |
| **Implemented** | `login()` delays 1s, sets local flags, writes to SharedPreferences. No server call. |
| **Missing persistence** | Server session, JWT tokens, refresh flow |
| **Missing API calls** | `POST /auth/login`, `POST /auth/register`, `POST /auth/refresh-token`, `GET /auth/me` |
| **Missing state handling** | Error state (wrong password, account suspended), token expiry, session invalidation |
| **Classification** | **FRONTEND ONLY (FAKE)** |

### 3.2 MUA Search & Discovery
| Aspect | Detail |
|---|---|
| **Expected** | Query + filters sent to server → paginated MUA results with distance/availability |
| **Implemented** | `MuaProvider.searchMuas()` and `MUAData.getMockMUAs()` return static hardcoded lists. `_searchQuery` stored but not applied. |
| **Missing persistence** | Server-side MUA profiles |
| **Missing API calls** | `GET /muas/search?query=&page=&limit=&specialties=&location=` |
| **Missing state handling** | Pagination (page/hasNext), empty results, filter application, distance sort |
| **Classification** | **FRONTEND ONLY (FAKE)** |

### 3.3 Booking Creation & Lifecycle
| Aspect | Detail |
|---|---|
| **Expected** | Client selects MUA/date/service → `POST /bookings` → server persists → MUA notified → status machine (pending → confirmed → completed) |
| **Implemented** | `BookingService.createBooking()` returns `true`. `BookingProvider` has its own independent hardcoded data. Client-generated booking ID. |
| **Missing persistence** | Server-side booking record |
| **Missing API calls** | `POST /bookings`, `GET /bookings/user/:id`, `PATCH /bookings/:id/status` |
| **Missing state handling** | Booking conflict, MUA unavailable, optimistic update rollback, error state |
| **Classification** | **FRONTEND ONLY (FAKE)** |

### 3.4 Chat / Real-Time Messaging
| Aspect | Detail |
|---|---|
| **Expected** | WebSocket connection (authenticated with JWT) → messages persisted server-side → real-time delivery |
| **Implemented** | `SimpleChatService`: static in-memory arrays. `SocketChatService`: HTTP POST to `localhost:3000`, falls back to in-memory. `ChatProvider.loadChats()`: returns empty list always. Three disconnected implementations. |
| **Missing persistence** | Server-side message store |
| **Missing API calls** | `POST /chats`, `GET /chats/user/:id`, `GET /chats/:id/messages`, WebSocket `ws://` connection |
| **Missing state handling** | WS connect/disconnect state, message delivery confirmation, send queue, offline queue |
| **Classification** | **FRONTEND ONLY (FAKE)** |

### 3.5 Payments
| Aspect | Detail |
|---|---|
| **Expected** | Payment intent created on server → client completes payment via gateway → webhook confirms → booking marked paid |
| **Implemented** | `payment_screen.dart:121`: `Future.delayed(2s)` → immediate navigation to confirmation. `client_booking_detail_screen.dart:1647`: second independent simulated payment. |
| **Missing persistence** | Transaction record, booking payment status |
| **Missing API calls** | All payment gateway and server payment endpoints |
| **Missing state handling** | Payment declined, gateway timeout, refund flow, receipt |
| **Classification** | **FRONTEND ONLY (FAKE)** |

### 3.6 File Uploads (Profile / Portfolio / Chat Images)
| Aspect | Detail |
|---|---|
| **Expected** | `POST /upload` multipart → CDN URL returned → URL stored in model |
| **Implemented** | `upload_service.dart` does not exist. `mua_onboarding_wizard_screen.dart` counts portfolio images but never uploads. `socket_chat_service.dart:118` stores raw local file path as `imageUrl`. |
| **Missing persistence** | Server/CDN file storage |
| **Missing API calls** | `POST /upload` |
| **Missing state handling** | Progress, size/type validation, CDN URL propagation |
| **Classification** | **FRONTEND ONLY (FAKE)** |

### 3.7 MUA Onboarding
| Aspect | Detail |
|---|---|
| **Expected** | Multi-step wizard data POSTed to server → profile created/activated |
| **Implemented** | `_submitOnboarding()` calls `Future.delayed(1s)` and `print()` to console. Navigates to dashboard indicating success. |
| **Missing persistence** | Server-side MUA profile record |
| **Missing API calls** | `POST /api/mua/onboarding` or `PUT /users/:id/profile` |
| **Missing state handling** | Server validation errors, duplicate account |
| **Classification** | **FRONTEND ONLY (FAKE)** |

### 3.8 Profile Updates
| Aspect | Detail |
|---|---|
| **Expected** | `PUT /users/:id` → server persists updated profile |
| **Implemented** | `AuthProvider.updateProfile()` writes to SharedPreferences only. |
| **Missing persistence** | Server-side profile |
| **Missing API calls** | `PUT /users/:id` or `PATCH /users/:id` |
| **Classification** | **FRONTEND ONLY (FAKE)** |

### 3.9 Notifications
| Aspect | Detail |
|---|---|
| **Expected** | FCM token registered → push notifications delivered on booking events → in-app notification list from server |
| **Implemented** | `NotificationProvider.loadNotifications()` builds a hardcoded list. No FCM, no server call. |
| **Missing persistence** | Server notification store |
| **Missing API calls** | `GET /notifications/:userId`, `PATCH /notifications/:id/read` |
| **Missing state handling** | Push token registration, background notifications |
| **Classification** | **FRONTEND ONLY (FAKE)** |

### 3.10 AI Assistant
| Aspect | Detail |
|---|---|
| **Expected** | HTTP POST to production AI endpoint → match results returned |
| **Implemented** | Posts to `localhost:5000` — always fails on device, always falls back to canned responses. |
| **Classification** | **BROKEN (wrong URL, effectively fake in production)** |

### 3.11 Reviews / Ratings
| Aspect | Detail |
|---|---|
| **Expected** | Review submitted after completed booking → persisted server-side → reflected in MUA rating |
| **Implemented** | `review_screen.dart:131` — `// TODO: Implement actual API call`. Review form exists, submission is a no-op. |
| **Classification** | **FRONTEND ONLY (FAKE)** |

### 3.12 City / Location Search
| Aspect | Detail |
|---|---|
| **Expected** | Searchable city input backed by reliable geodata |
| **Implemented** | `GeoDBService` makes real HTTP calls to `http://geodb-free-service.wirefreethought.com` (HTTP, not HTTPS; free tier, unauthenticated). |
| **Classification** | **PARTIAL — functional in dev but unreliable / insecure in production** |

---

## 4. Backend Contract Requirements

**Behavior descriptions only. No invented endpoints. All derived from observed gaps.**

| Feature | Required Behavior | Persistence | Severity |
|---|---|---|---|
| Auth | Validate credentials; return JWT access + refresh tokens + user profile object. Validate token on protected routes. Support refresh-token rotation. | User accounts, token store/blacklist | **CRITICAL** |
| Booking create | Accept booking payload, validate MUA availability for requested date/time, persist booking, return booking object with server-generated ID. | Bookings table with status machine | **CRITICAL** |
| Booking read/update | Return paginated bookings for user/MUA. Accept status-change patch (pending → confirmed → completed / cancelled / refused). Trigger notifications on status change. | Same | **CRITICAL** |
| Chat rooms | Create or return existing room between client+MUA. Return room ID. | Chats table | **CRITICAL** |
| Chat messages (REST) | Return paginated message history for a room. Accept new message; persist and broadcast. | Messages table | **CRITICAL** |
| Chat messages (WS) | Authenticated WebSocket connection (JWT). Broadcast `message:new`, `typing`, `read` events to participants. | N/A (broadcast), messages persisted via REST | **CRITICAL** |
| File upload | Accept multipart upload; validate MIME type and size; store in durable object store / CDN; return accessible URL + metadata. | Object store | **CRITICAL** |
| Payment | Create payment intent; confirm payment completion (via webhook or client callback); update booking payment status; return transaction record. | Transactions table | **CRITICAL** |
| MUA search | Accept query + filter params; return paginated MUA profiles with computed distance if coordinates provided. Support sorting by rating/price/distance. | MUA profiles table | **HIGH** |
| Notifications | Store notification records. Deliver via FCM push. Provide endpoint to list and mark-as-read. | Notifications table | **HIGH** |
| Profile update | Accept partial user/MUA profile update; persist; return updated profile. | User/MUA profile tables | **HIGH** |
| MUA onboarding | Accept multi-field onboarding payload (services, pricing, availability, portfolio URLs, business info); persist as MUA profile record. | MUA profile table | **HIGH** |
| Reviews | Accept review (rating + text + booking reference); persist; update aggregated MUA rating. | Reviews table | **MEDIUM** |
| AI match | OPTIONAL: accept query + optional photo; return ranked MUA candidate list. | Conversation log (optional) | **MEDIUM** |

---

## 5. Frontend Architecture Re-Audit

### 5.1 UI Storing Business State
- `lib/features/client/screens/booking_screen.dart` — `_selectedDate`, `_selectedService`, `_selectedTime`, `_selectedLocation` stored in `StatefulWidget` state. Booking is created from this local state. No provider involved in booking creation.
- `lib/features/mua/screens/mua_onboarding_wizard_screen.dart` — All onboarding data (40+ controllers, `_selectedServices`, `_priceControllers`, `_openingHours`, `_portfolioImages`) stored in a single massive `StatefulWidget`. 3322 lines.

### 5.2 Duplicated State / Triple-Source Problem
**Bookings:** `BookingService` (mock data), `BookingProvider` (independent mock data), `booking_screen.dart` (local state) — three disconnected layers.  
**Chat:** `SimpleChatService._chats` (static), `SocketChatService._messageCache` (instance cache), `ChatProvider._messages` (load per chatId) — three disconnected layers; `ChatProvider.loadChats()` always returns empty.  
**MUA data:** `MUAData.getMockMUAs()` (static class method) and `MuaProvider._muas` (hardcoded in provider) — two independent datasets used in different screens.

### 5.3 Missing Repository Layer
No `lib/core/repositories/` directory exists. Screens and providers call services directly. No abstraction boundary between data origin and consumer.

### 5.4 Tight Coupling: UI → Service
`booking_screen.dart:483` calls `BookingService.createBooking()` directly (not through a provider).  
`favorites_screen.dart:26` calls `MUAData.getMockMUAs()` directly.  
Multiple screens call `MUAData.getMockMUAs()` directly, bypassing `MuaProvider` entirely.

### 5.5 Fake Loading States
`BookingProvider.createBooking()` completes with `return true` after a 1-second delay — the loading spinner is a fake wait. `BookingService.createBooking()` is the same. On replacement with real API calls both will need real async handling and error propagation.

### 5.6 Dead Services
- `SimpleChatService` and `SocketChatService` coexist with no clear routing between them. `ChatProvider` does not use either service for `loadChats()`.
- `Booking` class in `booking_model.dart` is never used.
- `bookings_screen_old.dart` / `bookings_screen_new.dart` / `booking_history_screen.dart` + `booking_history_screen_new.dart` + `bookings_history_screen.dart` — dead or near-dead screen variants.

### 5.7 No Dependency Injection Container
All providers are instantiated in `main.dart` via `MultiProvider`. No `get_it`/`injectable`. Providers directly instantiate services (or the services are static classes). This makes unit testing and mocking impossible without refactoring.

---

## 6. State Management Gap Analysis

### 6.1 Normalization Gaps
- Booking domain: `Booking`, `BookingModel`, and `Map<String,dynamic>` coexist with no normalization. Status enums are strings with three incompatible vocabularies (Dutch UI strings, English `booking_service.dart` strings, English `booking_model.dart` strings).
- MUA domain: `MUAData.getMockMUAs()` returns `Map<String,dynamic>`, `MuaProvider._muas` stores `List<Map<String,dynamic>>`. No typed `Mua` model.
- User domain: No `User` model exists. Auth data is stored as flat string fields in `AuthProvider`.

### 6.2 Cache Illusion
`BookingProvider._bookings` and `MuaProvider._muas` appear to be a loaded cache but contain hardcoded static data. When the user is offline (or always, in current state) the app shows "cached" data that is actually hardcoded. There is no real cache; there is no real invalidation.

### 6.3 Race Condition Risks
1. `AuthProvider` constructor calls async `_loadPersistentState()` without awaiting. App may render before auth state is known.
2. `BookingProvider.loadBookings()` and future real API calls: no request deduplication or cancellation token. If called twice rapidly, results are unpredictable.
3. `StorageService` concurrent access before `init()` completes (low risk, mitigated by `??=` lazy init, but not fully safe).

### 6.4 Missing Error State
Every provider exposes only `bool isLoading`. No provider exposes:
- `String? errorMessage`
- `Exception? lastError`
- `ProviderStatus` enum (idle / loading / success / failure)

Result: UI cannot display server errors, authentication failures, booking conflicts, or payment declines.

### 6.5 Pagination State Gaps
`MuaProvider` has no `int currentPage`, `int totalPages`, `bool hasNextPage` fields. `loadNotifications()` and `loadBookings()` in their respective providers have no pagination. When real APIs return paginated results these providers have nowhere to store page state.

### 6.6 Optimistic Update Gaps
`booking_screen.dart` shows a success snackbar and pops the screen after `BookingService.createBooking()` returns `true` (always). This is effectively optimistic — but without rollback capability. When replaced with a real API, any failure will require either displaying an error on the previous screen (already popped) or redesigning the flow.

---

## 7. Production Blocker Identification

The following are hard release blockers. Shipping with any of these active will result in data loss, security compromise, or non-functional user flows.

| # | Blocker | File(s) | Severity |
|---|---|---|---|
| B-01 | Authentication is entirely mocked — any user can "log in" with any string | `auth_provider.dart:86` | **P0 — CRITICAL** |
| B-02 | No secure token storage — user data (incl. accountType) stored in plaintext SharedPreferences | `storage_service.dart`, `pubspec.yaml` | **P0 — CRITICAL** |
| B-03 | Bookings are never persisted — all "created" bookings exist only in the current process memory | `booking_service.dart:150`, `booking_screen.dart:483` | **P0 — CRITICAL** |
| B-04 | Payments are fully simulated — users are shown a "payment confirmed" screen after a 2-second delay | `payment_screen.dart:121`, `client_booking_detail_screen.dart:1647` | **P0 — CRITICAL** |
| B-05 | Chat messages are never persisted — all messages are lost on app restart | `simple_chat_service.dart`, `socket_chat_service.dart` | **P0 — CRITICAL** |
| B-06 | File uploads do not upload — `upload_service.dart` does not exist; local paths stored as CDN URLs | `socket_chat_service.dart:118`, `mua_onboarding_wizard_screen.dart:784` | **P0 — CRITICAL** |
| B-07 | MUA onboarding data is printed to console and discarded — no MUA profile is ever created | `mua_onboarding_wizard_screen.dart:784` | **P0 — CRITICAL** |
| B-08 | `MessageModel`+`ChatModel` serialization crashes on real server JSON — `.millisecondsSinceEpoch` called on `int` | `message_model.dart:39`, `chat_model.dart:29,32,34` | **P0 — CRITICAL** |
| B-09 | PII (phone, address, VAT, onboarding data) logged via `print()` to device console | `mua_onboarding_wizard_screen.dart:784` | **P0 — COMPLIANCE** |
| B-10 | `localhost` hardcoded in services — all real HTTP calls fail silently on production devices | `socket_chat_service.dart:8`, `ai_service.dart:4` | **P0 — CRITICAL** |
| B-11 | `GeoDBService` uses plain HTTP to an unauthenticated free external service | `geodb_service.dart:6` | **P1 — HIGH** |
| B-12 | No push notifications — users never receive booking status changes | `notification_provider.dart`, `pubspec.yaml` | **P1 — HIGH** |
| B-13 | Profile updates and reviews are never sent to any server | `auth_provider.dart:178`, `review_screen.dart:131` | **P1 — HIGH** |

---

## 8. Clean Master TODO List

Duplicates merged. Each item is distinct, traceable to evidence, and non-overlapping.

---

### P0 — Must Fix Before Any Beta / Production Release

#### T-01 — Implement `ApiClient` with base URL configuration, auth header injection, and error mapping
**File(s):** Create `lib/core/services/api_client.dart`; update all services  
**Root cause:** No centralized HTTP abstraction. Services use raw `http` with hardcoded localhost URLs.  
**Evidence:** `socket_chat_service.dart:8`, `ai_service.dart:4`; `api_client.dart` absent from codebase  
**Fix strategy:** Create singleton `ApiClient` wrapping `http`/`dio` with: configurable `baseUrl` from environment/config, `Authorization: Bearer <token>` header injection, unified `ApiException` parsing, timeout, and logging hook. Replace all service HTTP calls to use `ApiClient`.  
**Dependency:** Frontend + BACKEND (base URL and auth token format confirmation)  
**Priority:** P0 | **Complexity:** Medium  
**Flows:** All

---

#### T-02 — Implement `AuthRepository` with real server calls + `flutter_secure_storage`
**File(s):** `lib/core/providers/auth_provider.dart`, create `lib/core/repositories/auth_repository.dart`  
**Root cause:** `login()` sets local flag with no server call. No token. No secure storage. `signInWithGoogle/Apple()` hardcodes dummy email strings.  
**Evidence:** `auth_provider.dart:86-96,123,139`; `pubspec.yaml` — no `flutter_secure_storage`  
**Fix strategy:** Add `flutter_secure_storage` to pubspec. Create `AuthRepository.login()`, `.signup()`, `.refreshToken()`, `.logout()` that call backend via `ApiClient`. Store access/refresh tokens in secure storage. Expose typed `AuthState` (unauthenticated / loading / authenticated / error) from `AuthProvider`. Remove all mock auth fallbacks.  
**Dependency:** Frontend + **BACKEND REQUIRED** (auth endpoints)  
**Priority:** P0 | **Complexity:** High  
**Flows:** Authentication

---

#### T-03 — Remove `print()` PII Leak in MUA Onboarding
**File(s):** `lib/features/mua/screens/mua_onboarding_wizard_screen.dart:784`  
**Root cause:** Debug `print()` statement logs full onboarding payload including phone, address, VAT number, social media.  
**Evidence:** Line 784: `print('MUA Onboarding data: $onboardingData')`  
**Fix strategy:** Remove `print()`. Replace with `LoggerService.debug()` gated behind a debug-only flag. Use `kDebugMode` guard.  
**Dependency:** Frontend only  
**Priority:** P0 | **Complexity:** Low  
**Flows:** MUA Onboarding

---

#### T-04 — Fix `MessageModel` and `ChatModel` Serialization Crash
**File(s):** `lib/shared/models/message_model.dart:39`, `lib/shared/models/chat_model.dart:29,32,34`  
**Root cause:** `fromMap()` calls `.millisecondsSinceEpoch` on a `dynamic` value that will be an `int` when decoded from JSON → runtime crash.  `toMap()` stores `DateTime` object as-is, not as int.  
**Evidence:** `message_model.dart:39`, `chat_model.dart:29,32,34`  
**Fix strategy:** In `fromMap()` use: `map['timestamp'] is int ? DateTime.fromMillisecondsSinceEpoch(map['timestamp']) : DateTime.tryParse(map['timestamp'].toString()) ?? DateTime.now()`. In `toMap()` store as `timestamp.millisecondsSinceEpoch`. Confirm int vs ISO8601 format with backend team, apply consistently. Add unit tests.  
**Dependency:** Frontend + **BACKEND CONFIRMATION** (timestamp format)  
**Priority:** P0 | **Complexity:** Low  
**Flows:** Chat

---

#### T-05 — Implement `BookingRepository` and Wire `BookingService` / `BookingProvider` to Server
**File(s):** `lib/core/services/booking_service.dart`, `lib/core/providers/booking_provider.dart`, `lib/features/client/screens/booking_screen.dart`, create `lib/core/repositories/booking_repository.dart`  
**Root cause:** `BookingService` returns hardcoded list. `BookingProvider` has its own independent hardcoded data and never calls `BookingService`. `booking_screen.dart` calls `BookingService` directly. Client-generated IDs.  
**Evidence:** `booking_service.dart:3-168`, `booking_provider.dart:35-85`, `booking_screen.dart:469,483`  
**Fix strategy:** Create `BookingRepository` using `ApiClient`. Remove hardcoded data from both service and provider. Unify to single source of truth: `BookingRepository`. Add error state to `BookingProvider`. Use server-generated IDs. Add pagination state.  
**Dependency:** Frontend + **BACKEND REQUIRED**  
**Priority:** P0 | **Complexity:** High  
**Flows:** Booking

---

#### T-06 — Implement `UploadService` and Replace Local File Paths with CDN URLs
**File(s):** Create `lib/core/services/upload_service.dart`; update `mua_onboarding_wizard_screen.dart`, `mua_profile_edit_screen.dart`, `socket_chat_service.dart:118`  
**Root cause:** No upload service exists. Onboarding stores local paths. Chat stores local image path as `imageUrl` in message.  
**Evidence:** `upload_service.dart` absent; `socket_chat_service.dart:118`; `mua_onboarding_wizard_screen.dart:784`  
**Fix strategy:** Implement `UploadService.uploadFile(File file) → Future<String>` making multipart POST to backend, returning CDN URL. Update all image upload flows to call `UploadService` before storing URL.  
**Dependency:** Frontend + **BACKEND REQUIRED**  
**Priority:** P0 | **Complexity:** Medium  
**Flows:** Onboarding, Profile, Chat

---

#### T-07 — Implement MUA Onboarding Server Persistence
**File(s):** `lib/features/mua/screens/mua_onboarding_wizard_screen.dart:784`  
**Root cause:** `_submitOnboarding()` simulates API call and discards data.  
**Evidence:** Line 784: `// Simulate API call`, `print('MUA Onboarding data:...')`  
**Fix strategy:** After T-06 (upload service) and T-02 (auth): call `MuaRepository.submitOnboarding(data)` via `ApiClient` with auth header. Handle server validation errors. Remove `print()` and `Future.delayed` mock.  
**Dependency:** Frontend + **BACKEND REQUIRED** + T-02 + T-06  
**Priority:** P0 | **Complexity:** Medium  
**Flows:** MUA Onboarding

---

#### T-08 — Implement Payment Gateway Integration
**File(s):** `lib/features/mua/screens/payment_screen.dart:116-143`, `lib/features/client/screens/client_booking_detail_screen.dart:1647`  
**Root cause:** `_processPayment()` is a `Future.delayed` + navigation. No gateway involved. Two independent simulated payment flows.  
**Evidence:** `payment_screen.dart:121`, `client_booking_detail_screen.dart:1647`  
**Fix strategy:** Create `PaymentService` that calls backend payment intent endpoint (from `ApiClient`). Integrate payment SDK (Stripe/Mollie/other — **BACKEND MUST CONFIRM**). Handle webhook-based or callback-based confirmation. Update booking status only after server confirmation. Consolidate the two payment flows.  
**Dependency:** Frontend + **BACKEND + Payment Gateway REQUIRED**  
**Priority:** P0 | **Complexity:** High  
**Flows:** Payment

---

#### T-09 — Implement Real-Time Chat with Authenticated WebSocket + Server Persistence
**File(s):** `lib/core/services/socket_chat_service.dart`, `lib/core/services/simple_chat_service.dart`, `lib/core/providers/chat_provider.dart`  
**Root cause:** Three disconnected chat layers. `ChatProvider.loadChats()` always returns empty list. `SocketChatService` posts to `localhost:3000`. No authenticated WS.  
**Evidence:** `chat_provider.dart:41-48`, `socket_chat_service.dart:8,155-237`, `simple_chat_service.dart:3-30`  
**Fix strategy:** Consolidate to single `ChatRepository` using `ApiClient` for REST + authenticated WebSocket for real-time. `ChatProvider` depends only on `ChatRepository`. Remove `SimpleChatService` and the mock methods from `SocketChatService`. Add WS reconnection, message queue, and error state.  
**Dependency:** Frontend + **BACKEND REQUIRED** (WS endpoint + message REST endpoints)  
**Priority:** P0 | **Complexity:** High  
**Flows:** Chat

---

#### T-10 — Replace Static MUA Dataset with `MuaRepository` + Pagination
**File(s):** `lib/shared/models/mua_data.dart`, `lib/core/providers/mua_provider.dart`, all 6 screens calling `getMockMUAs()`  
**Root cause:** Two independent static datasets (`mua_data.dart` and `mua_provider.dart`). `_searchQuery` stored but not used for filtering. No pagination state.  
**Evidence:** `mua_data.dart:2`, `mua_provider.dart:48`; `featured_muas_screen.dart:33`, `booking_results_screen.dart:54`, `booking_search_screen.dart:73`, `favorites_screen.dart:26`, `mua_booking_screen.dart:54`  
**Fix strategy:** Create `MuaRepository.search(params)` via `ApiClient`. Remove `MUAData` class entirely. Have `MuaProvider` use `MuaRepository` with page/limit/hasNext state. Update all 6+ screens to use `MuaProvider`.  
**Dependency:** Frontend + **BACKEND REQUIRED**  
**Priority:** P0 | **Complexity:** Medium  
**Flows:** MUA Search, Favorites, Booking

---

### P1 — Important (Next Sprint)

#### T-11 — Unify Booking Domain Model — Remove Duplicate `Booking`/`BookingModel`/`Map` Types
**File(s):** `lib/shared/models/booking_model.dart`, `lib/core/providers/booking_provider.dart`, `lib/core/services/booking_service.dart`  
**Root cause:** `Booking` and `BookingModel` coexist in the same file. `BookingProvider` uses `Map<String,dynamic>`. Three incompatible status vocabularies (Dutch, English-set-1, English-set-2).  
**Evidence:** `booking_model.dart:1`, `booking_provider.dart:44,53`, `booking_service.dart:21`  
**Fix strategy:** Single `BookingModel` with `toJson()`/`fromJson()`, typed `BookingStatus` enum. Delete `Booking` class. Migrate all usages to `BookingModel`. Normalize status values to enum.  
**Dependency:** Frontend  
**Priority:** P1 | **Complexity:** Medium  
**Flows:** Booking

---

#### T-12 — Add Typed Error State to All Providers
**File(s):** `lib/core/providers/auth_provider.dart`, `booking_provider.dart`, `mua_provider.dart`, `chat_provider.dart`, `notification_provider.dart`  
**Root cause:** No provider exposes an error field. Errors silently swallowed.  
**Evidence:** `booking_provider.dart` — no error field; `mua_provider.dart` — no error field  
**Fix strategy:** Add `String? errorMessage` or `AppError? error` to each provider. Update all `catch` blocks to populate error field and call `notifyListeners()`. Update UI widgets to show errors.  
**Dependency:** Frontend  
**Priority:** P1 | **Complexity:** Medium  
**Flows:** All

---

#### T-13 — Implement Profile Update Server Persistence
**File(s):** `lib/core/providers/auth_provider.dart:178`, `lib/features/client/screens/edit_profile_screen.dart`  
**Root cause:** `updateProfile()` writes only to SharedPreferences.  
**Evidence:** `auth_provider.dart:178`  
**Fix strategy:** After T-02 (auth): call `PATCH /users/:id` via `ApiClient` with updated profile. On success, update local cache. On failure, expose error state.  
**Dependency:** Frontend + **BACKEND REQUIRED** + T-02  
**Priority:** P1 | **Complexity:** Low  
**Flows:** Profile

---

#### T-14 — Implement Reviews Server Persistence
**File(s):** `lib/features/client/screens/review_screen.dart:131`  
**Root cause:** `// TODO: Implement actual API call` — review is never sent.  
**Evidence:** `review_screen.dart:131`  
**Fix strategy:** Create `ReviewRepository.submitReview()` via `ApiClient`. Call after completed booking. Handle success/failure.  
**Dependency:** Frontend + **BACKEND REQUIRED** + T-02  
**Priority:** P1 | **Complexity:** Low  
**Flows:** Reviews

---

#### T-15 — Implement Push Notifications (FCM) + Server Registration
**File(s):** `lib/core/providers/notification_provider.dart`, create FCM integration  
**Root cause:** Notifications are hardcoded static list. No FCM package.  
**Evidence:** `notification_provider.dart:37`, `pubspec.yaml` — no `firebase_messaging`  
**Fix strategy:** Add `firebase_core`, `firebase_messaging` to pubspec. Register FCM token with backend. Implement `NotificationProvider` to fetch from `GET /notifications/:userId` via `ApiClient`. Handle foreground/background FCM messages.  
**Dependency:** Frontend + **BACKEND + Firebase infra REQUIRED**  
**Priority:** P1 | **Complexity:** High  
**Flows:** Notifications

---

#### T-16 — Fix Authorization Race Condition in `AuthProvider` Constructor
**File(s):** `lib/core/providers/auth_provider.dart:38-43`  
**Root cause:** `_loadPersistentState()` is async and unawaited in constructor. App renders before auth state is resolved.  
**Evidence:** `auth_provider.dart:38-43`  
**Fix strategy:** Add `bool _isInitialized = false` flag. Set to `true` after `_loadPersistentState()` completes. `AuthWrapperScreen` should check `isInitialized` and show `SplashScreen` / `CircularProgressIndicator` while `false`.  
**Dependency:** Frontend  
**Priority:** P1 | **Complexity:** Low  
**Flows:** Authentication

---

#### T-17 — Replace `GeoDBService` HTTP with HTTPS + Add Fallback
**File(s):** `lib/core/services/geodb_service.dart:6`  
**Root cause:** HTTP (not HTTPS), unauthenticated, free external service. No retry.  
**Evidence:** `geodb_service.dart:6`  
**Fix strategy:** Switch to HTTPS URL. Add retry (max 2 retries with backoff). Add static country fallback list for when API is unavailable. Consider owning city data or using a reliable paid service.  
**Dependency:** Frontend (HTTPS is immediate; long-term may require backend-proxied endpoint)  
**Priority:** P1 | **Complexity:** Low  
**Flows:** City search (onboarding, profile)

---

#### T-18 — Delete Dead Screen Variants
**File(s):** `bookings_screen_old.dart`, `bookings_screen_new.dart`, `booking_history_screen.dart`, `booking_history_screen_new.dart`, `bookings_history_screen.dart`  
**Root cause:** Multiple near-duplicate screen files, some containing `fake_confirmed_*` IDs.  
**Evidence:** All five files confirmed via `find`; `bookings_screen_old.dart:303`  
**Fix strategy:** Determine the canonical screen for each concern. Delete others. Remove all `fake_confirmed_*` code.  
**Dependency:** Frontend  
**Priority:** P1 | **Complexity:** Low  
**Flows:** Booking

---

### P2 — Improvements / Architecture

#### T-19 — Introduce Typed `Mua` and `User` Domain Models
**File(s):** Create `lib/shared/models/user_model.dart`, `lib/shared/models/mua_model.dart`  
**Root cause:** No `User` model. MUA data uses `Map<String,dynamic>` everywhere.  
**Evidence:** `user_model.dart` absent; `mua_provider.dart:8` — `List<Map<String,dynamic>>`  
**Fix strategy:** Define typed models with `fromJson`/`toJson`. Migrate providers and screens to typed models.  
**Dependency:** Frontend + **BACKEND CONFIRMATION** (field names)  
**Priority:** P2 | **Complexity:** Medium  
**Flows:** Auth, MUA Search

---

#### T-20 — Introduce DI Container (GetIt) and Repository Layer
**File(s):** Create `lib/core/di/injection_container.dart`, `lib/core/repositories/`  
**Root cause:** Static service classes, no DI, providers directly instantiate services. Impossible to unit test.  
**Evidence:** `pubspec.yaml` — no `get_it`; all services are static  
**Fix strategy:** Add `get_it` + `injectable`. Register `ApiClient`, repositories, and providers. Refactor providers to receive repositories via constructor injection.  
**Dependency:** Frontend  
**Priority:** P2 | **Complexity:** High  
**Flows:** All

---

#### T-21 — Fix `GitHubVersionService` — Add `package_info_plus` and Real Version Read
**File(s):** `lib/core/services/github_version_service.dart:9`, `pubspec.yaml`  
**Root cause:** `package_info_plus` commented out and missing from pubspec. Version always `'1.0.0'`.  
**Evidence:** `github_version_service.dart:9-14`; `pubspec.yaml`  
**Fix strategy:** Add `package_info_plus` to pubspec. Uncomment and use real version read. Add retry on `getLatestVersion()`.  
**Dependency:** Frontend  
**Priority:** P2 | **Complexity:** Low  
**Flows:** Version check / auto-update

---

#### T-22 — Add Local Database Cache (sqflite or Hive) for Core Entities
**File(s):** `lib/core/services/user_data_service.dart`  
**Root cause:** Bookings and chat history stored as JSON strings in SharedPreferences — unsuitable for structured data.  
**Evidence:** `user_data_service.dart:11-13`  
**Fix strategy:** Add `sqflite` or `hive` for entity storage. Migrate booking history, chat messages, and MUA cache to local DB with proper invalidation strategy.  
**Dependency:** Frontend  
**Priority:** P2 | **Complexity:** High  
**Flows:** Booking, Chat, MUA Search

---

#### T-23 — Add Unit Tests for Models, Repositories, and Providers
**Dependency:** Frontend (requires T-04, T-05, T-09 as prerequisites)  
**Priority:** P2 | **Complexity:** Medium  
**Flows:** All

---

#### T-24 — Restore Custom Font Declarations in pubspec.yaml
**File(s):** `pubspec.yaml:64-80`  
**Root cause:** Poppins and ProximaNova font declarations commented out.  
**Evidence:** `pubspec.yaml:64-80`  
**Fix strategy:** Download font files to `assets/fonts/`, uncomment declarations.  
**Dependency:** Frontend  
**Priority:** P2 | **Complexity:** Low  
**Flows:** All (visual polish)

---

## 9. Flow Completion TODO

### Authentication
| Gap | Fix | Dependency |
|---|---|---|
| No server call in login/signup | T-02 | BACKEND |
| No secure token storage | T-02 | Frontend |
| No error state | T-12 | Frontend |
| Auth race condition on startup | T-16 | Frontend |
| Google/Apple SSO mocked with dummy emails | T-02 | Frontend + BACKEND |
| Profile updates not persisted | T-13 | BACKEND |

### Booking
| Gap | Fix | Dependency |
|---|---|---|
| `createBooking()` does not call server | T-05 | BACKEND |
| Hardcoded booking list in service | T-05 | BACKEND |
| Hardcoded booking list in provider (independent) | T-05 | BACKEND |
| No error state | T-12 | Frontend |
| No pagination | T-05 | BACKEND |
| Dutch/English status inconsistency | T-11 | Frontend |
| Client-generated booking IDs | T-05 | BACKEND |
| Dead screen variants | T-18 | Frontend |

### MUA Search
| Gap | Fix | Dependency |
|---|---|---|
| Static dataset in provider | T-10 | BACKEND |
| `MUAData.getMockMUAs()` called directly from 6+ screens | T-10 | Frontend |
| `_searchQuery` not applied to results | T-10 | BACKEND |
| No pagination state | T-10 | BACKEND |
| No typed `Mua` model | T-19 | Frontend |

### Chat
| Gap | Fix | Dependency |
|---|---|---|
| Three disconnected fake chat layers | T-09 | BACKEND |
| `loadChats()` always returns `[]` | T-09 | BACKEND |
| `localhost:3000` hardcoded | T-01 | Frontend |
| No authenticated WebSocket | T-09 | BACKEND |
| Local file paths stored as `imageUrl` | T-06 | BACKEND |
| Serialization crash in `MessageModel`/`ChatModel` | T-04 | Backend confirmation |

### Payments
| Gap | Fix | Dependency |
|---|---|---|
| `_processPayment()` is `Future.delayed()` | T-08 | BACKEND + Gateway |
| Two independent simulated payment flows | T-08 | Frontend |
| No transaction record | T-08 | BACKEND |

### File Uploads
| Gap | Fix | Dependency |
|---|---|---|
| `upload_service.dart` does not exist | T-06 | BACKEND |
| Onboarding counts images but does not upload | T-07 + T-06 | BACKEND |
| Chat images store local path | T-06 | BACKEND |

### MUA Onboarding
| Gap | Fix | Dependency |
|---|---|---|
| `_submitOnboarding()` is mock + prints PII | T-07, T-03 | BACKEND |
| No upload of portfolio images | T-06 | BACKEND |

### Notifications
| Gap | Fix | Dependency |
|---|---|---|
| Static hardcoded list | T-15 | BACKEND |
| No FCM integration | T-15 | Firebase + BACKEND |

### Reviews
| Gap | Fix | Dependency |
|---|---|---|
| `// TODO: Implement actual API call` | T-14 | BACKEND |

---

## 10. Execution Order Plan

**Principle:** unblock network infra first → auth → then each domain flow with backend dependency → architecture cleanup last.

| Phase | Tasks | Duration (estimate) | Prerequisites |
|---|---|---|---|
| **Phase 0 — Infra & Immediate Fixes** | T-03 (remove print PII) · T-04 (fix serialization) · T-16 (auth race fix) · T-17 (geodb HTTPS) · T-18 (delete dead screens) | 1–2 days | None |
| **Phase 1 — Network Foundation** | T-01 (ApiClient + env config) | 2–3 days | Phase 0 |
| **Phase 2 — Authentication** | T-02 (AuthRepository + secure storage) | 3–5 days | Phase 1 · backend auth endpoints |
| **Phase 3 — Booking Core** | T-05 (BookingRepository) · T-11 (unify booking model) · T-12 (error states) | 5–7 days | Phase 2 · backend booking endpoints |
| **Phase 4 — Uploads** | T-06 (UploadService) · T-07 (onboarding persistence) · T-13 (profile update) | 3–4 days | Phase 2 · backend upload endpoint |
| **Phase 5 — Chat** | T-09 (ChatRepository + WS) | 5–7 days | Phase 2 · backend WS + REST chat |
| **Phase 6 — Payments** | T-08 (PaymentService + gateway) | 5–7 days | Phase 3 · backend payment intent + gateway config |
| **Phase 7 — MUA Data** | T-10 (MuaRepository + pagination) · T-14 (reviews) · T-19 (typed models) | 4–5 days | Phase 2 · backend search endpoint |
| **Phase 8 — Notifications** | T-15 (FCM + server notifications) | 3–4 days | Phase 2 · Firebase setup · backend notification endpoint |
| **Phase 9 — Architecture** | T-20 (GetIt DI + repository layer) · T-22 (local DB cache) · T-23 (unit tests) | 5–7 days | All above |
| **Phase 10 — Polish** | T-21 (package_info_plus) · T-24 (fonts) | 1 day | Any phase |

**Total estimated frontend effort: ~37–52 engineer-days** (excludes backend, QA, and infra work).

---

## 11. Final App Readiness Score

### Frontend Readiness: 35 / 100
**Reasoning:** The UI shell is well-built and visually consistent across ~100 screens. Navigation, theming, and component structure are solid. However, every single domain flow (auth, booking, chat, payment, upload, onboarding, notifications, reviews) is mocked or simulated. The data layer is entirely fake. No production-ready network, storage, or error-handling infrastructure exists.

### Backend Dependency Risk: 95 / 100 blocked
**Reasoning:** 100% of P0 flows require backend endpoints that do not yet appear to exist in any deployed form. Services hardcode `localhost` URLs. No staging or production base URL is configured anywhere. The frontend cannot advance to real integration without backend contracts being delivered.

### Architecture Maturity: 20 / 100
**Reasoning:** Provider/ChangeNotifier is used consistently but without typed error states, DI, or repository abstraction. Three independent data sources for both bookings and chat. Two separate `BookingModel`s in the same file. Three incompatible status vocabularies. Static service classes that prevent unit testing. Significant architectural debt before production-grade code can be maintained.

### Production Readiness: **CANNOT SHIP — 8 / 100**
**Blocking factors:**
- Any user can authenticate as any other user (no real auth)
- All created bookings are silently discarded
- All payments are simulated with zero financial processing
- All chat messages are lost on restart
- MUA onboarding silently discarded (no MUA profile created)
- PII logged to device console
- Critical model serialization crashes on real server data
- All services connect to `localhost` — fail on any real device

The application is a high-fidelity prototype. No data it generates is real, no action it takes persists, and no user is actually authenticated. It must not be released or presented as functional to end users.
