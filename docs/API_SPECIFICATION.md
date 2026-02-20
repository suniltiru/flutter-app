# MUA Match - API Specification

## Overview
This document describes the API endpoints and data structures needed for the MUA Match backend integration.

---

## Base URL
```
Production: https://api.muamatch.com/v1
Development: http://localhost:3000/api
```

---

## Authentication

### Register User
**POST** `/auth/register`

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "securePassword123",
  "fullName": "John Doe",
  "phoneNumber": "+31612345678",
  "userType": "client" | "mua",
  "language": "en" | "nl"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "userId": "user_123",
    "email": "user@example.com",
    "accessToken": "jwt_token_here",
    "refreshToken": "refresh_token_here"
  }
}
```

### Login
**POST** `/auth/login`

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "securePassword123"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "userId": "user_123",
    "email": "user@example.com",
    "fullName": "John Doe",
    "userType": "client" | "mua",
    "accessToken": "jwt_token_here",
    "refreshToken": "refresh_token_here"
  }
}
```

### Reset Password
**POST** `/auth/reset-password`

**Request Body:**
```json
{
  "email": "user@example.com"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Password reset email sent"
}
```

---

## User Profile

### Get User Profile
**GET** `/users/:userId`

**Headers:**
```
Authorization: Bearer {accessToken}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "userId": "user_123",
    "email": "user@example.com",
    "fullName": "John Doe",
    "phoneNumber": "+31612345678",
    "profileImage": "https://cdn.muamatch.com/profiles/user_123.jpg",
    "userType": "client",
    "createdAt": "2024-01-01T00:00:00Z",
    "updatedAt": "2024-01-15T10:30:00Z"
  }
}
```

### Update User Profile
**PUT** `/users/:userId`

**Headers:**
```
Authorization: Bearer {accessToken}
```

**Request Body:**
```json
{
  "fullName": "John Doe",
  "phoneNumber": "+31612345678",
  "profileImage": "base64_or_url"
}
```

---

## MUA (Makeup Artist) Management

### Get MUA Profile
**GET** `/muas/:muaId`

**Response:**
```json
{
  "success": true,
  "data": {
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
      "basePrice": 85,
      "currency": "EUR"
    },
    "rating": {
      "average": 4.9,
      "totalReviews": 127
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
        "caption": "Bridal makeup"
      }
    ],
    "verified": true,
    "createdAt": "2023-06-15T00:00:00Z"
  }
}
```

### Search MUAs
**GET** `/muas/search`

**Query Parameters:**
```
?query=Emma
&location=Amsterdam
&specialty=Bridal
&minPrice=50
&maxPrice=150
&sortBy=rating|price|distance
&page=1
&limit=20
```

**Response:**
```json
{
  "success": true,
  "data": {
    "muas": [
      {
        "id": "mua_123",
        "name": "Emma Wilson",
        "specialty": "Bridal & Event",
        "location": "Amsterdam",
        "price": 85,
        "rating": 4.9,
        "reviewCount": 127,
        "isAvailable": true,
        "profileImage": "url",
        "distance": 2.5
      }
    ],
    "pagination": {
      "currentPage": 1,
      "totalPages": 5,
      "totalResults": 95,
      "limit": 20
    }
  }
}
```

### Update MUA Profile
**PUT** `/muas/:muaId`

**Headers:**
```
Authorization: Bearer {accessToken}
```

**Request Body:**
```json
{
  "bio": "Updated bio",
  "specialties": ["Bridal", "Editorial"],
  "pricing": {
    "basePrice": 95
  },
  "availability": {
    "isAvailable": true
  }
}
```

---

## Bookings

### Create Booking
**POST** `/bookings`

**Headers:**
```
Authorization: Bearer {accessToken}
```

**Request Body:**
```json
{
  "muaId": "mua_123",
  "userId": "user_456",
  "service": "Bridal Makeup",
  "date": "2024-06-15",
  "time": "14:00",
  "location": "Amsterdam, Hoofdstraat 123",
  "price": 85,
  "notes": "Prefer natural look"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "bookingId": "booking_789",
    "muaId": "mua_123",
    "muaName": "Emma Wilson",
    "userId": "user_456",
    "service": "Bridal Makeup",
    "date": "2024-06-15T14:00:00Z",
    "location": "Amsterdam, Hoofdstraat 123",
    "price": 85,
    "status": "pending",
    "createdAt": "2024-01-15T10:30:00Z"
  }
}
```

### Get User Bookings
**GET** `/bookings/user/:userId`

**Headers:**
```
Authorization: Bearer {accessToken}
```

**Query Parameters:**
```
?status=pending|confirmed|cancelled|completed
&from=2024-01-01
&to=2024-12-31
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "bookingId": "booking_789",
      "muaId": "mua_123",
      "muaName": "Emma Wilson",
      "service": "Bridal Makeup",
      "date": "2024-06-15T14:00:00Z",
      "location": "Amsterdam",
      "price": 85,
      "status": "confirmed",
      "createdAt": "2024-01-15T10:30:00Z"
    }
  ]
}
```

### Get MUA Bookings
**GET** `/bookings/mua/:muaId`

**Headers:**
```
Authorization: Bearer {accessToken}
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "bookingId": "booking_789",
      "userId": "user_456",
      "userName": "Jane Doe",
      "service": "Bridal Makeup",
      "date": "2024-06-15T14:00:00Z",
      "location": "Amsterdam",
      "price": 85,
      "status": "confirmed",
      "notes": "Prefer natural look"
    }
  ]
}
```

### Update Booking Status
**PATCH** `/bookings/:bookingId/status`

**Headers:**
```
Authorization: Bearer {accessToken}
```

**Request Body:**
```json
{
  "status": "confirmed" | "cancelled" | "completed"
}
```

---

## Chat

### Create Chat Room
**POST** `/chats`

**Headers:**
```
Authorization: Bearer {accessToken}
```

**Request Body:**
```json
{
  "clientId": "user_456",
  "muaId": "mua_123",
  "channelName": "Emma & Jane"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "chatId": "chat_xyz",
    "participants": ["user_456", "mua_123"],
    "channelName": "Emma & Jane",
    "createdAt": "2024-01-15T10:30:00Z"
  }
}
```

### Get User Chats
**GET** `/chats/user/:userId`

**Headers:**
```
Authorization: Bearer {accessToken}
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "chatId": "chat_xyz",
      "participants": ["user_456", "mua_123"],
      "channelName": "Emma & Jane",
      "lastMessage": "Thanks for booking!",
      "lastMessageTime": "2024-01-15T11:00:00Z",
      "unreadCount": {
        "user_456": 2,
        "mua_123": 0
      }
    }
  ]
}
```

### Get Chat Messages
**GET** `/chats/:chatId/messages`

**Headers:**
```
Authorization: Bearer {accessToken}
```

**Query Parameters:**
```
?limit=50
&before=messageId
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "messageId": "msg_123",
      "chatId": "chat_xyz",
      "senderId": "user_456",
      "message": "Hi! I'd like to book you for my wedding",
      "type": "text",
      "timestamp": "2024-01-15T10:30:00Z",
      "isRead": true,
      "readBy": ["user_456", "mua_123"]
    }
  ]
}
```

### Send Message
**POST** `/chats/:chatId/messages`

**Headers:**
```
Authorization: Bearer {accessToken}
```

**Request Body:**
```json
{
  "senderId": "user_456",
  "message": "Hi! I'd like to book you for my wedding",
  "type": "text" | "voice" | "image"
}
```

For media messages:
```json
{
  "senderId": "user_456",
  "message": "Image",
  "type": "image",
  "imageUrl": "https://cdn.muamatch.com/chat/img_123.jpg"
}
```

---

## Reviews

### Create Review
**POST** `/reviews`

**Headers:**
```
Authorization: Bearer {accessToken}
```

**Request Body:**
```json
{
  "muaId": "mua_123",
  "userId": "user_456",
  "bookingId": "booking_789",
  "rating": 5,
  "comment": "Amazing service! Highly recommend",
  "images": ["url1", "url2"]
}
```

### Get MUA Reviews
**GET** `/reviews/mua/:muaId`

**Query Parameters:**
```
?page=1
&limit=10
&sortBy=recent|rating
```

**Response:**
```json
{
  "success": true,
  "data": {
    "reviews": [
      {
        "reviewId": "review_123",
        "userId": "user_456",
        "userName": "Jane Doe",
        "rating": 5,
        "comment": "Amazing service!",
        "images": ["url1"],
        "createdAt": "2024-01-15T10:30:00Z"
      }
    ],
    "summary": {
      "averageRating": 4.9,
      "totalReviews": 127,
      "ratingDistribution": {
        "5": 100,
        "4": 20,
        "3": 5,
        "2": 1,
        "1": 1
      }
    }
  }
}
```

---

## Notifications

### Get User Notifications
**GET** `/notifications/:userId`

**Headers:**
```
Authorization: Bearer {accessToken}
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "notificationId": "notif_123",
      "userId": "user_456",
      "type": "booking_confirmed" | "new_message" | "review_received",
      "title": "Booking Confirmed",
      "message": "Your booking with Emma Wilson is confirmed",
      "data": {
        "bookingId": "booking_789"
      },
      "isRead": false,
      "createdAt": "2024-01-15T10:30:00Z"
    }
  ]
}
```

### Mark Notification as Read
**PATCH** `/notifications/:notificationId/read`

**Headers:**
```
Authorization: Bearer {accessToken}
```

---

## File Upload

### Upload File
**POST** `/upload`

**Headers:**
```
Authorization: Bearer {accessToken}
Content-Type: multipart/form-data
```

**Request Body:**
```
file: <binary>
type: profile|portfolio|chat
```

**Response:**
```json
{
  "success": true,
  "data": {
    "fileUrl": "https://cdn.muamatch.com/uploads/file_123.jpg",
    "fileId": "file_123",
    "fileName": "photo.jpg",
    "fileSize": 1024000,
    "mimeType": "image/jpeg"
  }
}
```

---

## WebSocket Events

### Connection
```
ws://api.muamatch.com/ws?userId={userId}&token={accessToken}
```

### Events

#### New Message
```json
{
  "event": "message:new",
  "data": {
    "chatId": "chat_xyz",
    "messageId": "msg_123",
    "senderId": "user_456",
    "message": "Hello!",
    "timestamp": "2024-01-15T10:30:00Z"
  }
}
```

#### Booking Status Update
```json
{
  "event": "booking:status_changed",
  "data": {
    "bookingId": "booking_789",
    "status": "confirmed",
    "updatedAt": "2024-01-15T10:30:00Z"
  }
}
```

#### User Online Status
```json
{
  "event": "user:online",
  "data": {
    "userId": "user_456",
    "isOnline": true
  }
}
```

---

## Error Responses

All error responses follow this format:

```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "Human readable error message",
    "details": {}
  }
}
```

### Common Error Codes

| Code | HTTP Status | Description |
|------|-------------|-------------|
| `UNAUTHORIZED` | 401 | Invalid or missing authentication token |
| `FORBIDDEN` | 403 | User doesn't have permission |
| `NOT_FOUND` | 404 | Resource not found |
| `VALIDATION_ERROR` | 400 | Invalid request data |
| `CONFLICT` | 409 | Resource already exists |
| `SERVER_ERROR` | 500 | Internal server error |
| `RATE_LIMIT` | 429 | Too many requests |

---

## Rate Limiting

- **General API**: 100 requests per minute per user
- **Search**: 20 requests per minute
- **File Upload**: 10 uploads per minute
- **WebSocket**: 1000 messages per minute

---

## Pagination

All list endpoints support pagination with these query parameters:

```
?page=1&limit=20
```

Response includes pagination metadata:

```json
{
  "data": [...],
  "pagination": {
    "currentPage": 1,
    "totalPages": 10,
    "totalResults": 195,
    "limit": 20,
    "hasNext": true,
    "hasPrevious": false
  }
}
```























