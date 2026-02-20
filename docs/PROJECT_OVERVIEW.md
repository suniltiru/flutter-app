# MUA Match - Project Overview voor Backend Developers

## 📌 Quick Start

Dit document geeft een volledig overzicht van de MUA Match applicatie voor backend developers.

---

## 🎯 Wat is MUA Match?

Een **two-sided marketplace** Flutter app die makeup artists (MUAs) verbindt met klanten voor beauty service boekingen.

### Key Metrics
- **2 User Types**: Clients & MUAs  
- **5 Core Features**: Search, Booking, Chat, Reviews, Payments
- **2 Languages**: Nederlands & Engels
- **3 Platforms**: iOS, Android, Web

---

## 📂 Project Structuur Overzicht

```
MUA MATCH - V3/
│
├── lib/                          # Flutter applicatie code
│   ├── main.dart                # Entry point
│   │
│   ├── core/                    # Core functionaliteit
│   │   ├── providers/          # State management (9 providers)
│   │   ├── services/           # Business logic (9 services)
│   │   └── l10n/              # Localization (NL/EN)
│   │
│   ├── features/               # Feature modules
│   │   ├── auth/              # 13 authenticatie screens
│   │   ├── client/            # 10 client screens + widgets
│   │   ├── mua/               # 9 MUA screens + widgets
│   │   └── chat/              # 3 chat screens
│   │
│   └── shared/                # Gedeelde resources
│       ├── models/           # 4 data models
│       └── widgets/          # 9 herbruikbare widgets
│
└── docs/                       # Complete documentatie
    ├── API_SPECIFICATION.md   # ✅ Alle API endpoints
    ├── DATA_MODELS.md         # ✅ Database schema
    ├── BACKEND_DEVELOPER_GUIDE.md # ✅ Implementation guide
    └── PROJECT_OVERVIEW.md    # ✅ Dit document
```

---

## 🔑 Belangrijkste Componenten

### 1. State Management (Providers)

| Provider | Functie |
|----------|---------|
| `AuthProvider` | User authenticatie & sessie |
| `MuaProvider` | MUA data & search |
| `BookingProvider` | Booking management |
| `ChatProvider` | Real-time messaging |
| `ThemeProvider` | Dark/Light mode |
| `LanguageProvider` | NL/EN switching |
| `NavigationProvider` | App navigatie |
| `NotificationProvider` | Push notificaties |
| `VersionProvider` | Auto-update checking |

### 2. Services (Business Logic)

| Service | Functie |
|---------|---------|
| `user_data_service.dart` | Local data persistence |
| `booking_service.dart` | Booking operations |
| `simple_chat_service.dart` | Basic chat (mock) |
| `socket_chat_service.dart` | Real-time chat |
| `logger_service.dart` | Logging & debugging |
| `storage_service.dart` | File storage |
| `github_version_service.dart` | Version checking |
| `geodb_service.dart` | Location services |
| `ai_service.dart` | AI features |

### 3. Data Models

```dart
// Core Models
User                  // Basis gebruiker
MUAProfile           // Makeup artist profiel
Booking              // Afspraak
ChatModel            // Chat conversatie
MessageModel         // Chat bericht
Review               // Beoordeling
Notification         // Notificatie
```

---

## 🔌 Backend Integratie - Snel Overzicht

### API Base URL
```
Production: https://api.muamatch.com/v1
Development: http://localhost:3000/api
```

### Belangrijkste Endpoints

```
Authentication
  POST   /auth/register          → Registreer user
  POST   /auth/login             → Login
  POST   /auth/reset-password    → Reset password

Users
  GET    /users/:userId          → Haal user op
  PUT    /users/:userId          → Update user

MUAs
  GET    /muas/search            → Zoek MUAs (filters)
  GET    /muas/:muaId            → MUA profiel
  PUT    /muas/:muaId            → Update MUA

Bookings
  POST   /bookings               → Nieuwe booking
  GET    /bookings/user/:userId  → User bookings
  GET    /bookings/mua/:muaId    → MUA bookings
  PATCH  /bookings/:id/status    → Update status

Chat
  POST   /chats                  → Nieuwe chat
  GET    /chats/user/:userId     → User chats
  GET    /chats/:id/messages     → Chat messages
  POST   /chats/:id/messages     → Verstuur bericht

Reviews
  POST   /reviews                → Nieuwe review
  GET    /reviews/mua/:muaId     → MUA reviews

Notifications
  GET    /notifications/:userId   → User notificaties
  PATCH  /notifications/:id/read → Markeer gelezen

Upload
  POST   /upload                 → Upload files
```

### WebSocket
```
Endpoint: ws://api.muamatch.com/ws?userId={id}&token={token}

Events:
  - message:new                  → Nieuw bericht
  - booking:status_changed       → Booking update
  - user:online                  → User status
```

---

## 📊 Database Schema Samenvatting

### 8 Hoofdtabellen

1. **users** - Alle gebruikers (clients + MUAs)
2. **mua_profiles** - MUA specifieke info
3. **bookings** - Alle afspraken
4. **chats** - Chat conversaties
5. **messages** - Chat berichten
6. **reviews** - MUA beoordelingen
7. **notifications** - Push notificaties
8. **portfolio** - MUA portfolio afbeeldingen

### Belangrijke Relaties

```
users (1) ──< mua_profiles (1)
users (1) ──< bookings (*) ──< reviews (*)
users (*) ──< chats (*) ──< messages (*)
users (1) ──< notifications (*)
mua_profiles (1) ──< portfolio (*)
```

---

## 🚀 Features in Detail

### Client Flow
```
1. Registreer/Login
2. Zoek MUAs (locatie, specialiteit, prijs)
3. Bekijk MUA profiel & reviews
4. Maak booking
5. Chat met MUA
6. Complete booking
7. Schrijf review
```

### MUA Flow
```
1. Registreer als MUA
2. Complete profiel & portfolio
3. Stel beschikbaarheid in
4. Ontvang booking aanvragen
5. Accepteer/afwijzen bookings
6. Chat met klanten
7. Complete bookings
8. Bekijk verdiensten
```

---

## 🔒 Security Requirements

### Authentication
- JWT tokens (access + refresh)
- Password hashing (bcrypt)
- Email verification
- Password reset flow

### Authorization
- Role-based (client vs MUA)
- Resource ownership checks
- Token validation per request

### Data Protection
- HTTPS only
- Input validation
- SQL injection prevention
- XSS protection
- Rate limiting

---

## 📱 Real-time Features

### WebSocket Events

**Client → Server:**
```json
{
  "type": "message",
  "chatId": "chat_123",
  "message": "Hello!",
  "messageType": "text"
}
```

**Server → Client:**
```json
{
  "event": "message:new",
  "data": {
    "messageId": "msg_456",
    "chatId": "chat_123",
    "senderId": "user_789",
    "message": "Hello!",
    "timestamp": "2024-01-15T10:30:00Z"
  }
}
```

---

## 🎨 App Screens Overzicht

### Authentication (13 screens)
- Splash Screen
- Welcome Screen
- Onboarding (3 screens)
- Login Screen
- Signup Screen
- Account Type Selection
- Reset Password
- Verify Email

### Client Screens (10 screens)
- Main Screen (tab navigation)
- Home Screen
- Explore Screen
- Find MUA Screen
- MUA Profile Screen
- Booking Screen
- Bookings List
- Bookings History
- Profile Screen
- Edit Profile

### MUA Screens (9 screens)
- MUA Dashboard
- Bookings Management
- Availability Calendar
- Earnings & Statistics
- Profile Edit
- Portfolio Management
- Services Management
- Onboarding Wizard

### Chat Screens (3 screens)
- Chat List
- Chat Room
- Chat Settings

### Shared Screens (9 widgets)
- Settings
- Notifications
- Privacy Policy
- Terms of Service
- AI Assistant
- Success Animations
- Custom Components

---

## 📊 Data Flow Voorbeeld

### Booking Creation Flow

```
Client App                Backend                     Database
    |                        |                            |
    |-- POST /bookings ----->|                            |
    |                        |-- Validate MUA available ->|
    |                        |<-- MUA data --------------|
    |                        |                            |
    |                        |-- Create booking -------->|
    |                        |<-- Booking created -------|
    |                        |                            |
    |                        |-- Create/Get chat ------->|
    |                        |<-- Chat created ----------|
    |                        |                            |
    |                        |-- Send notification ----->|
    |                        |                            |
    |<-- Booking response ---|                            |
    |                        |                            |
    |<====== WebSocket ======|                            |
    |   booking:created      |                            |
```

---

## 🧪 Testing Endpoints

### Quick Test Scripts

```bash
# Register
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "Test123!",
    "fullName": "Test User",
    "userType": "client"
  }'

# Login
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "Test123!"
  }'

# Search MUAs
curl -X GET "http://localhost:3000/api/muas/search?location=Amsterdam&sortBy=rating" \
  -H "Authorization: Bearer YOUR_TOKEN"

# Create Booking
curl -X POST http://localhost:3000/api/bookings \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "muaId": "mua_123",
    "userId": "user_456",
    "service": "Bridal Makeup",
    "date": "2024-06-15",
    "time": "14:00",
    "location": "Amsterdam",
    "price": 85
  }'
```

---

## 📦 Required Backend Dependencies

### Minimum Requirements

```python
# Python Example
flask                  # Web framework
flask-cors            # CORS support
flask-jwt-extended    # JWT authentication
bcrypt                # Password hashing
sqlalchemy            # ORM
redis                 # Caching
celery                # Background tasks
websockets            # Real-time features
boto3                 # File storage (S3)
pillow                # Image processing
```

```javascript
// Node.js Example
express               // Web framework
jsonwebtoken          // JWT
bcrypt                // Password hashing
socket.io             // WebSocket
sequelize             // ORM
redis                 // Caching
multer                // File upload
sharp                 // Image processing
```

---

## 🚀 Development Checklist

### Backend Setup
- [ ] Database setup (PostgreSQL/MySQL)
- [ ] Redis voor caching
- [ ] JWT authentication
- [ ] File storage (S3/CloudFlare)
- [ ] WebSocket server
- [ ] Email service (SendGrid/Mailgun)
- [ ] Push notifications (FCM)
- [ ] Rate limiting
- [ ] Logging system
- [ ] Error monitoring (Sentry)

### API Implementation
- [ ] Authentication endpoints
- [ ] User management
- [ ] MUA search & filters
- [ ] Booking CRUD
- [ ] Chat system
- [ ] Notifications
- [ ] File upload
- [ ] Review system

### Testing
- [ ] Unit tests
- [ ] Integration tests
- [ ] API documentation (Swagger)
- [ ] Postman collection

### Deployment
- [ ] CI/CD pipeline
- [ ] Docker containers
- [ ] SSL certificates
- [ ] Load balancing
- [ ] Database backups
- [ ] Monitoring & alerts

---

## 📚 Documentatie Overzicht

| Document | Inhoud | Voor wie |
|----------|--------|----------|
| `README.md` | Project overview & setup | Iedereen |
| `API_SPECIFICATION.md` | Volledige API docs | Backend Devs |
| `DATA_MODELS.md` | Database schema | Backend Devs |
| `BACKEND_DEVELOPER_GUIDE.md` | Implementation guide | Backend Devs |
| `PROJECT_OVERVIEW.md` | Dit document | Backend Devs |
| `FLUTTER_DEVELOPMENT_RULES.md` | Flutter guidelines | Frontend Devs |

---

## 💡 Tips voor Backend Developers

### 1. Start met Mock Data
De app werkt al met mock data, dus je kunt stap voor stap endpoints toevoegen.

### 2. Prioriteit van Features
1. ✅ Authentication (POST /auth/register, /auth/login)
2. ✅ MUA Search (GET /muas/search)
3. ✅ Bookings (POST /bookings, GET /bookings/user/:id)
4. ✅ Chat (WebSocket + REST endpoints)
5. ✅ Reviews
6. ✅ Notifications

### 3. Test met Flutter App
```bash
# Update base URL in services
lib/core/services/socket_chat_service.dart
lib/core/services/booking_service.dart

# Replace:
static const String baseUrl = 'http://localhost:3000';

# Met je backend URL
```

### 4. WebSocket Testing
```javascript
// Test WebSocket verbinding
const ws = new WebSocket('ws://localhost:3000/ws?userId=user_123&token=xxx');

ws.onmessage = (event) => {
  console.log('Received:', JSON.parse(event.data));
};

ws.send(JSON.stringify({
  type: 'message',
  chatId: 'chat_123',
  message: 'Test'
}));
```

---

## 🐛 Common Issues & Solutions

### CORS Errors
```python
# Flask
from flask_cors import CORS
CORS(app, origins=['*'])
```

### JWT Token Format
```
Header: Authorization: Bearer eyJhbGc...
```

### Date/Time Format
```
ISO 8601: "2024-01-15T10:30:00Z"
```

### File Upload Size
```
Max 5MB voor images
Max 10MB voor voice messages
```

---

## 📞 Contact

Voor vragen over de app of backend integratie:

- **Technical Lead**: dev@muamatch.com
- **Documentation**: Zie `/docs` folder
- **API Issues**: GitHub Issues

---

## ✅ Status

- ✅ Project gestructureerd volgens Clean Architecture
- ✅ Alle duplicate bestanden verwijderd
- ✅ Complete API documentatie
- ✅ Database schema gedocumenteerd
- ✅ Backend developer guide
- ✅ 0 Flutter analyze errors
- ✅ Ready voor backend integratie

---

**De app is volledig gedocumenteerd en klaar voor backend development! 🚀**























