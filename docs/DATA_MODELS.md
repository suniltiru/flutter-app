# MUA Match - Data Models

## Overview
This document describes all data models used in the MUA Match application.

---

## User Models

### User
Basic user information for authentication and profile.

```dart
class User {
  final String id;
  final String email;
  final String fullName;
  final String? phoneNumber;
  final String? profileImage;
  final UserType userType; // client or mua
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isVerified;
  final String? fcmToken; // For push notifications
}

enum UserType {
  client,
  mua
}
```

**JSON Example:**
```json
{
  "id": "user_123",
  "email": "user@example.com",
  "fullName": "John Doe",
  "phoneNumber": "+31612345678",
  "profileImage": "https://cdn.muamatch.com/profiles/user_123.jpg",
  "userType": "client",
  "createdAt": "2024-01-01T00:00:00Z",
  "updatedAt": "2024-01-15T10:30:00Z",
  "isVerified": true,
  "fcmToken": "firebase_token_here"
}
```

---

## MUA Models

### MUA Profile
Complete makeup artist profile with services and availability.

```dart
class MUAProfile {
  final String id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? bio;
  final List<String> specialties;
  final Location location;
  final Pricing pricing;
  final Rating rating;
  final Availability availability;
  final List<PortfolioItem> portfolio;
  final bool verified;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class Location {
  final String city;
  final String? address;
  final Coordinates coordinates;
}

class Coordinates {
  final double lat;
  final double lng;
}

class Pricing {
  final double basePrice;
  final String currency; // EUR
  final Map<String, double>? servicesPricing;
}

class Rating {
  final double average;
  final int totalReviews;
  final Map<int, int> distribution; // {5: 100, 4: 20, ...}
}

class Availability {
  final bool isAvailable;
  final Map<String, List<String>> schedule; // {monday: ["09:00-17:00"]}
}

class PortfolioItem {
  final String imageUrl;
  final String? caption;
  final String? category;
}
```

**JSON Example:**
```json
{
  "id": "mua_123",
  "name": "Emma Wilson",
  "email": "emma@example.com",
  "phoneNumber": "+31612345678",
  "bio": "Professional makeup artist with 5+ years experience",
  "specialties": ["Bridal", "Party", "Photoshoot"],
  "location": {
    "city": "Amsterdam",
    "address": "Hoofdstraat 123",
    "coordinates": {
      "lat": 52.3676,
      "lng": 4.9041
    }
  },
  "pricing": {
    "basePrice": 85.0,
    "currency": "EUR",
    "servicesPricing": {
      "bridal": 120.0,
      "party": 75.0,
      "photoshoot": 95.0
    }
  },
  "rating": {
    "average": 4.9,
    "totalReviews": 127,
    "distribution": {
      "5": 100,
      "4": 20,
      "3": 5,
      "2": 1,
      "1": 1
    }
  },
  "availability": {
    "isAvailable": true,
    "schedule": {
      "monday": ["09:00-17:00"],
      "tuesday": ["09:00-17:00"],
      "wednesday": ["09:00-17:00"],
      "thursday": ["09:00-17:00"],
      "friday": ["09:00-17:00"],
      "saturday": ["10:00-16:00"],
      "sunday": []
    }
  },
  "portfolio": [
    {
      "imageUrl": "https://cdn.muamatch.com/portfolio/img1.jpg",
      "caption": "Bridal makeup for Sarah",
      "category": "bridal"
    }
  ],
  "verified": true,
  "createdAt": "2023-06-15T00:00:00Z",
  "updatedAt": "2024-01-15T10:30:00Z"
}
```

---

## Booking Models

### Booking
Represents a booking between a client and a MUA.

```dart
class Booking {
  final String id;
  final String muaId;
  final String muaName;
  final String userId;
  final String userName;
  final String service;
  final DateTime date;
  final String time;
  final String location;
  final double price;
  final BookingStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;
}

enum BookingStatus {
  pending,
  confirmed,
  cancelled,
  completed
}
```

**JSON Example:**
```json
{
  "id": "booking_789",
  "muaId": "mua_123",
  "muaName": "Emma Wilson",
  "userId": "user_456",
  "userName": "Jane Doe",
  "service": "Bridal Makeup",
  "date": "2024-06-15T14:00:00Z",
  "time": "14:00",
  "location": "Amsterdam, Hoofdstraat 123",
  "price": 85.0,
  "status": "confirmed",
  "notes": "Prefer natural look with light foundation",
  "createdAt": "2024-01-15T10:30:00Z",
  "updatedAt": "2024-01-15T11:00:00Z"
}
```

---

## Chat Models

### Chat
Represents a chat conversation between two users.

```dart
class ChatModel {
  final String id;
  final List<String> participants; // [userId1, userId2]
  final String lastMessage;
  final DateTime lastMessageTime;
  final Map<String, int> unreadCount; // {userId: count}
  final DateTime createdAt;
  final DateTime updatedAt;
  final String channelName;
}
```

**JSON Example:**
```json
{
  "id": "chat_xyz",
  "participants": ["user_456", "mua_123"],
  "lastMessage": "Thanks for booking! See you on the 15th",
  "lastMessageTime": "2024-01-15T11:00:00Z",
  "unreadCount": {
    "user_456": 2,
    "mua_123": 0
  },
  "createdAt": "2024-01-15T10:00:00Z",
  "updatedAt": "2024-01-15T11:00:00Z",
  "channelName": "Emma & Jane"
}
```

### Message
Individual message within a chat.

```dart
class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String message;
  final MessageType type;
  final DateTime timestamp;
  final bool isRead;
  final List<String> readBy;
  final String? audioUrl;
  final String? imageUrl;
  final String? fileUrl;
  final String? duration; // For voice messages
  final String? fileName; // For file messages
}

enum MessageType {
  text,
  voice,
  image,
  file
}
```

**JSON Example (Text):**
```json
{
  "id": "msg_123",
  "chatId": "chat_xyz",
  "senderId": "user_456",
  "message": "Hi! I'd like to book you for my wedding",
  "type": "text",
  "timestamp": "2024-01-15T10:30:00Z",
  "isRead": true,
  "readBy": ["user_456", "mua_123"]
}
```

**JSON Example (Voice):**
```json
{
  "id": "msg_124",
  "chatId": "chat_xyz",
  "senderId": "mua_123",
  "message": "Voice message",
  "type": "voice",
  "timestamp": "2024-01-15T10:35:00Z",
  "isRead": false,
  "readBy": ["mua_123"],
  "audioUrl": "https://cdn.muamatch.com/voice/msg_124.m4a",
  "duration": "00:45"
}
```

**JSON Example (Image):**
```json
{
  "id": "msg_125",
  "chatId": "chat_xyz",
  "senderId": "user_456",
  "message": "Image",
  "type": "image",
  "timestamp": "2024-01-15T10:40:00Z",
  "isRead": false,
  "readBy": ["user_456"],
  "imageUrl": "https://cdn.muamatch.com/chat/img_125.jpg"
}
```

---

## Review Models

### Review
Customer review for a MUA.

```dart
class Review {
  final String id;
  final String muaId;
  final String userId;
  final String userName;
  final String? userProfileImage;
  final String bookingId;
  final int rating; // 1-5
  final String comment;
  final List<String>? images;
  final DateTime createdAt;
}
```

**JSON Example:**
```json
{
  "id": "review_123",
  "muaId": "mua_123",
  "userId": "user_456",
  "userName": "Jane Doe",
  "userProfileImage": "https://cdn.muamatch.com/profiles/user_456.jpg",
  "bookingId": "booking_789",
  "rating": 5,
  "comment": "Amazing service! Emma was professional and created the perfect bridal look. Highly recommend!",
  "images": [
    "https://cdn.muamatch.com/reviews/img1.jpg",
    "https://cdn.muamatch.com/reviews/img2.jpg"
  ],
  "createdAt": "2024-01-20T15:00:00Z"
}
```

---

## Notification Models

### Notification
Push notification or in-app notification.

```dart
class Notification {
  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String message;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;
}

enum NotificationType {
  bookingConfirmed,
  bookingCancelled,
  newMessage,
  reviewReceived,
  paymentReceived,
  reminder
}
```

**JSON Example:**
```json
{
  "id": "notif_123",
  "userId": "user_456",
  "type": "bookingConfirmed",
  "title": "Booking Confirmed",
  "message": "Your booking with Emma Wilson on June 15 at 14:00 is confirmed",
  "data": {
    "bookingId": "booking_789",
    "muaId": "mua_123"
  },
  "isRead": false,
  "createdAt": "2024-01-15T10:30:00Z"
}
```

---

## Search Models

### Search Filter
Used for MUA search functionality.

```dart
class SearchFilter {
  final String? query;
  final String? location;
  final List<String>? specialties;
  final double? minPrice;
  final double? maxPrice;
  final double? maxDistance; // in km
  final SortBy sortBy;
  final int page;
  final int limit;
}

enum SortBy {
  rating,
  price,
  distance,
  recent
}
```

**JSON Example:**
```json
{
  "query": "bridal makeup",
  "location": "Amsterdam",
  "specialties": ["Bridal", "Party"],
  "minPrice": 50.0,
  "maxPrice": 150.0,
  "maxDistance": 10.0,
  "sortBy": "rating",
  "page": 1,
  "limit": 20
}
```

### Search Result
Result from MUA search.

```dart
class SearchResult {
  final List<MUAProfile> muas;
  final Pagination pagination;
}

class Pagination {
  final int currentPage;
  final int totalPages;
  final int totalResults;
  final int limit;
  final bool hasNext;
  final bool hasPrevious;
}
```

---

## Statistics Models (for MUA Dashboard)

### Earnings
MUA earnings statistics.

```dart
class Earnings {
  final double totalEarnings;
  final double monthlyEarnings;
  final List<MonthlyEarning> monthlyBreakdown;
  final int totalBookings;
  final double averageBookingValue;
}

class MonthlyEarning {
  final String month; // "2024-01"
  final double amount;
  final int bookingCount;
}
```

**JSON Example:**
```json
{
  "totalEarnings": 15420.0,
  "monthlyEarnings": 2850.0,
  "monthlyBreakdown": [
    {
      "month": "2024-01",
      "amount": 2850.0,
      "bookingCount": 32
    },
    {
      "month": "2023-12",
      "amount": 3200.0,
      "bookingCount": 38
    }
  ],
  "totalBookings": 182,
  "averageBookingValue": 84.73
}
```

---

## Settings Models

### User Preferences
User app preferences.

```dart
class UserPreferences {
  final String userId;
  final String language; // "en" or "nl"
  final bool darkMode;
  final NotificationSettings notifications;
  final PrivacySettings privacy;
}

class NotificationSettings {
  final bool pushNotifications;
  final bool emailNotifications;
  final bool bookingReminders;
  final bool chatNotifications;
  final bool marketingNotifications;
}

class PrivacySettings {
  final bool profileVisible;
  final bool showEmail;
  final bool showPhone;
}
```

**JSON Example:**
```json
{
  "userId": "user_456",
  "language": "nl",
  "darkMode": true,
  "notifications": {
    "pushNotifications": true,
    "emailNotifications": true,
    "bookingReminders": true,
    "chatNotifications": true,
    "marketingNotifications": false
  },
  "privacy": {
    "profileVisible": true,
    "showEmail": false,
    "showPhone": true
  }
}
```

---

## Database Schema Recommendations

### Tables

1. **users**
   - id (PK)
   - email (unique)
   - password_hash
   - full_name
   - phone_number
   - profile_image
   - user_type (enum)
   - is_verified
   - fcm_token
   - created_at
   - updated_at

2. **mua_profiles**
   - id (PK, FK to users)
   - bio
   - specialties (JSON array)
   - location (JSON object)
   - pricing (JSON object)
   - availability (JSON object)
   - verified
   - total_earnings
   - created_at
   - updated_at

3. **bookings**
   - id (PK)
   - mua_id (FK)
   - user_id (FK)
   - service
   - date
   - time
   - location
   - price
   - status (enum)
   - notes
   - created_at
   - updated_at

4. **chats**
   - id (PK)
   - participants (JSON array)
   - channel_name
   - last_message
   - last_message_time
   - created_at
   - updated_at

5. **messages**
   - id (PK)
   - chat_id (FK)
   - sender_id (FK)
   - message
   - type (enum)
   - audio_url
   - image_url
   - file_url
   - duration
   - is_read
   - timestamp
   - created_at

6. **reviews**
   - id (PK)
   - mua_id (FK)
   - user_id (FK)
   - booking_id (FK)
   - rating
   - comment
   - images (JSON array)
   - created_at

7. **notifications**
   - id (PK)
   - user_id (FK)
   - type (enum)
   - title
   - message
   - data (JSON)
   - is_read
   - created_at

8. **portfolio**
   - id (PK)
   - mua_id (FK)
   - image_url
   - caption
   - category
   - created_at

### Indexes

```sql
-- Users
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_type ON users(user_type);

-- Bookings
CREATE INDEX idx_bookings_mua ON bookings(mua_id, date);
CREATE INDEX idx_bookings_user ON bookings(user_id, date);
CREATE INDEX idx_bookings_status ON bookings(status);

-- Messages
CREATE INDEX idx_messages_chat ON messages(chat_id, timestamp);
CREATE INDEX idx_messages_sender ON messages(sender_id);

-- Reviews
CREATE INDEX idx_reviews_mua ON reviews(mua_id, created_at);
CREATE INDEX idx_reviews_rating ON reviews(rating);

-- Notifications
CREATE INDEX idx_notifications_user ON notifications(user_id, created_at);
CREATE INDEX idx_notifications_read ON notifications(is_read);
```























