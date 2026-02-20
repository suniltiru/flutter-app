# MUA Match - Backend Integration Guide

## 📋 Overview

This document provides a comprehensive guide for backend developers to understand the app structure, API requirements, and integration points.

---

## 🏗️ Current Architecture

The app currently runs **frontend-only** with mock data using `SharedPreferences` for local storage. All API calls are stubbed with mock responses.

### Key Integration Points

All backend integration points are located in `lib/core/services/`. These service files contain mock implementations that need to be replaced with real API calls.

---

## 🔌 API Services to Implement

### 1. Authentication Service
**File**: `lib/core/services/storage_service.dart` + `lib/core/providers/auth_provider.dart`

#### Required Endpoints:

```
POST   /api/auth/signup
POST   /api/auth/login
POST   /api/auth/logout
POST   /api/auth/verify-email
POST   /api/auth/reset-password
POST   /api/auth/refresh-token
GET    /api/auth/me
```

#### Data Models:
```dart
// User model needed
class User {
  String id;
  String email;
  String fullName;
  String userType; // 'client' or 'mua'
  bool emailVerified;
  String? profileImage;
  DateTime createdAt;
}
```

#### Current Mock Methods to Replace:
- `AuthProvider.login()` - Line ~80
- `AuthProvider.signup()` - Line ~100
- `AuthProvider.logout()` - Line ~140
- `AuthProvider.updateUserProfile()` - Line ~150
- `AuthProvider.updateUserType()` - Line ~165

---

### 2. Booking Service
**File**: `lib/core/services/booking_service.dart`

#### Required Endpoints:

```
GET    /api/bookings?userId={id}&status={status}
POST   /api/bookings
PUT    /api/bookings/{id}
DELETE /api/bookings/{id}
GET    /api/bookings/{id}
```

#### Data Models:
```dart
// Already defined in lib/shared/models/booking_model.dart
class BookingModel {
  String id;
  String userId;
  String muaId;
  String muaName;
  String service;
  DateTime date;
  String time;
  String location;
  double price;
  String status; // 'upcoming', 'completed', 'cancelled'
  DateTime createdAt;
}
```

#### Current Mock Methods to Replace:
- `BookingService.getBookings()` - Returns mock bookings
- `BookingService.createBooking()` - Returns success
- `BookingService.cancelBooking()` - Returns success
- `BookingService.hasUpcomingBookings()` - Returns mock boolean

---

### 3. MUA Service
**File**: `lib/core/providers/mua_provider.dart`

#### Required Endpoints:

```
GET    /api/muas?search={query}&filters={...}
GET    /api/muas/{id}
GET    /api/muas/{id}/services
GET    /api/muas/{id}/availability
POST   /api/muas/{id}/favorite
DELETE /api/muas/{id}/favorite
GET    /api/muas/favorites?userId={id}
```

#### Data Models:
```dart
// Already defined in lib/shared/models/mua_data.dart
class MUA {
  String id;
  String fullName;
  String email;
  String? businessName;
  List<String> services;
  List<String> portfolio;
  double rating;
  int reviewCount;
  double baseRate;
  String location;
  Map<String, dynamic> availability;
  Map<String, double> prices;
}
```

#### Current Mock Methods to Replace:
- `MuaProvider.searchMuas()` - Line ~50
- `MuaProvider.getMuaProfile()` - Line ~120
- `MuaProvider.loadFavorites()` - Line ~80
- `MuaProvider.addToFavorites()` - Line ~90
- `MuaProvider.removeFromFavorites()` - Line ~100

---

### 4. Chat Service
**File**: `lib/core/services/simple_chat_service.dart`

#### Required Endpoints:

```
GET    /api/chats?userId={id}
GET    /api/chats/{chatId}/messages
POST   /api/chats/{chatId}/messages
POST   /api/chats/create
```

#### WebSocket Endpoint (for real-time):
```
WS     /ws/chat/{chatId}
```

#### Data Models:
```dart
// Already defined in lib/shared/models/chat_model.dart
class Chat {
  String id;
  String otherUserId;
  String otherUserName;
  String? lastMessage;
  DateTime lastMessageTime;
  int unreadCount;
}

// Already defined in lib/shared/models/message_model.dart
class Message {
  String id;
  String chatId;
  String senderId;
  String content;
  DateTime timestamp;
  bool isRead;
}
```

#### Current Mock Methods to Replace:
- `ChatProvider.loadChats()` - Returns mock chats
- `ChatProvider.loadMessages()` - Returns mock messages
- `ChatProvider.sendMessage()` - Returns mock success
- `ChatProvider.createOrGetChat()` - Returns mock chat ID

---

### 5. MUA Onboarding Service
**File**: `lib/features/mua/screens/mua_onboarding_wizard_screen.dart`

#### Required Endpoint:

```
POST   /api/mua/onboarding
```

#### Request Payload:
```json
{
  "services": ["Bridal Makeup", "Natural Glam", ...],
  "profile": {
    "firstName": "string",
    "lastName": "string",
    "businessName": "string",
    "phone": "string",
    "address": {
      "street": "string",
      "houseNumber": "string",
      "postalCode": "string",
      "city": "string",
      "country": "string"
    },
    "socialLinks": {
      "facebook": "string",
      "instagram": "string",
      "website": "string"
    }
  },
  "prices": {
    "Bridal Makeup": 150.00,
    "Natural Glam": 85.00,
    ...
  },
  "openingHours": {
    "monday": { "open": "09:00", "close": "17:00", "closed": false },
    ...
  },
  "portfolio": ["image_url_1", "image_url_2", ...],
  "isPublished": true/false
}
```

#### Current Mock Method to Replace:
- `_submitOnboarding()` in `mua_onboarding_wizard_screen.dart` - Line ~700

---

### 6. Image Upload Service
**File**: Currently not implemented, needs to be created

#### Required Endpoint:

```
POST   /api/upload/image
```

#### Implementation Required:
Create `lib/core/services/upload_service.dart`:

```dart
class UploadService {
  static Future<String> uploadImage(File image) async {
    // Implement multipart upload to backend
    // Return: URL of uploaded image
  }
  
  static Future<List<String>> uploadMultipleImages(List<File> images) async {
    // Implement batch upload
    // Return: List of URLs
  }
}
```

---

### 7. AI Service
**File**: `lib/core/services/ai_service.dart`

#### Required Endpoint:

```
POST   /api/ai/match
```

#### Request Payload:
```json
{
  "date": "2025-10-25",
  "occasion": "Wedding",
  "look": "Bridal Look",
  "photo": "base64_or_url",
  "notes": "string",
  "budget": 200
}
```

#### Response:
```json
{
  "matches": [
    {
      "muaId": "string",
      "matchScore": 0.95,
      "reasons": ["Specializes in bridal", "In your budget", ...]
    }
  ]
}
```

---

## 🔒 Authentication Flow

### Current Implementation
The app uses `SharedPreferences` to store:
- `userId`: User's unique ID
- `userEmail`: User's email
- `userName`: User's display name
- `userType`: 'client' or 'mua'
- `isLoggedIn`: boolean

### Required Backend Implementation
1. **JWT Tokens**: Implement JWT-based authentication
2. **Token Storage**: Store access token and refresh token
3. **Token Refresh**: Auto-refresh expired tokens
4. **Secure Storage**: Use `flutter_secure_storage` for tokens

---

## 📦 API Response Format

### Standard Success Response
```json
{
  "success": true,
  "data": {...},
  "message": "Operation successful"
}
```

### Standard Error Response
```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable error message"
  }
}
```

---

## 🛠️ How to Replace Mock Data

### Step 1: Create HTTP Client
Create `lib/core/services/api_client.dart`:

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiClient {
  static const String baseUrl = 'YOUR_API_BASE_URL';
  
  static Future<Map<String, dynamic>> get(String endpoint) async {
    // Implement GET request with auth headers
  }
  
  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    // Implement POST request with auth headers
  }
  
  // ... PUT, DELETE, etc.
}
```

### Step 2: Update Service Files
Replace mock implementations in service files:

**Example - BookingService**:
```dart
// Before (Mock)
static Future<List<BookingModel>> getBookings(String userId) async {
  await Future.delayed(const Duration(milliseconds: 500));
  return [/* mock data */];
}

// After (Real API)
static Future<List<BookingModel>> getBookings(String userId) async {
  final response = await ApiClient.get('/api/bookings?userId=$userId');
  return (response['data'] as List)
      .map((json) => BookingModel.fromJson(json))
      .toList();
}
```

### Step 3: Add Error Handling
```dart
try {
  final bookings = await BookingService.getBookings(userId);
  // Handle success
} catch (e) {
  // Show error to user
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Failed to load bookings: $e')),
  );
}
```

---

## 📱 App Flows for Backend Reference

### Client Flow
```
1. Splash Screen
2. Welcome Screen
3. Login/Signup
4. Email Verification
5. Account Type Selection (if new user)
6. Client Dashboard
   - Home (upcoming bookings, recommended MUAs)
   - Explore (browse MUAs with filters)
   - Chat (conversations)
   - Profile (bookings tab, favorites, reviews)
```

### MUA Flow
```
1. Splash Screen
2. Welcome Screen
3. Login/Signup
4. Email Verification
5. Account Type Selection (if new user)
6. MUA Onboarding Wizard (6 steps)
   - Services selection
   - Profile information
   - Pricing
   - Opening hours
   - Portfolio upload
   - Publish profile
7. MUA Dashboard
   - Bookings (manage client requests)
   - Agenda (calendar with appointments)
   - Statistics (revenue, bookings stats)
   - Profile/My Business (edit profile, services, portfolio)
```

---

## 🔍 Testing Backend Integration

### Required Test Accounts
Please create the following test accounts:

1. **Client Account**:
   - Email: `client@test.com`
   - Password: `Test123!`
   - userType: `client`

2. **MUA Account** (with completed onboarding):
   - Email: `mua@test.com`
   - Password: `Test123!`
   - userType: `mua`
   - Has services, portfolio, and availability set up

---

## 📞 Questions & Support

For any questions about the frontend implementation or API requirements:
- Check `PROJECT_STRUCTURE.md` for file locations
- Review service files in `lib/core/services/`
- Check model definitions in `lib/shared/models/`

---

**Last Updated**: October 2025
**Maintained By**: MUA Match Development Team

