# MUA Match - Backend Developer Guide

## 🎯 Doel van dit Document

Deze gids helpt backend developers om snel te begrijpen hoe de MUA Match app werkt en hoe je een backend moet bouwen die naadloos integreert met de Flutter frontend.

---

## 📱 App Overzicht

MUA Match is een two-sided marketplace die makeup artists (MUAs) verbindt met klanten.

### Gebruikersrollen

1. **Client** - Zoekt en boekt makeup artists
2. **MUA** - Biedt makeup services aan

### Core Functionaliteit

```
┌─────────────────────────────────────────────────────────┐
│                      MUA MATCH APP                      │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  CLIENT FLOW                    MUA FLOW                │
│  ├─ Search MUAs                ├─ Dashboard             │
│  ├─ View Profiles              ├─ Manage Bookings       │
│  ├─ Create Booking             ├─ Set Availability      │
│  ├─ Chat with MUA              ├─ View Earnings         │
│  ├─ Leave Review               ├─ Portfolio Management  │
│  └─ Manage Profile             └─ Chat with Clients     │
│                                                         │
│  SHARED                                                 │
│  ├─ Authentication                                      │
│  ├─ Real-time Chat                                      │
│  ├─ Notifications                                       │
│  └─ Profile Management                                  │
└─────────────────────────────────────────────────────────┘
```

---

## 🗄️ Database Schema

### Users Table
```sql
CREATE TABLE users (
    id VARCHAR(36) PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    phone_number VARCHAR(20),
    profile_image TEXT,
    user_type ENUM('client', 'mua') NOT NULL,
    is_verified BOOLEAN DEFAULT FALSE,
    fcm_token VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_email (email),
    INDEX idx_user_type (user_type)
);
```

### MUA Profiles Table
```sql
CREATE TABLE mua_profiles (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    bio TEXT,
    specialties JSON,
    location JSON,
    pricing JSON,
    availability JSON,
    verified BOOLEAN DEFAULT FALSE,
    total_earnings DECIMAL(10, 2) DEFAULT 0,
    rating_average DECIMAL(3, 2) DEFAULT 0,
    total_reviews INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_location (location),
    INDEX idx_verified (verified),
    INDEX idx_rating (rating_average)
);
```

### Bookings Table
```sql
CREATE TABLE bookings (
    id VARCHAR(36) PRIMARY KEY,
    mua_id VARCHAR(36) NOT NULL,
    user_id VARCHAR(36) NOT NULL,
    service VARCHAR(255) NOT NULL,
    booking_date DATE NOT NULL,
    booking_time TIME NOT NULL,
    location TEXT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    status ENUM('pending', 'confirmed', 'cancelled', 'completed') DEFAULT 'pending',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (mua_id) REFERENCES users(id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_mua_date (mua_id, booking_date),
    INDEX idx_user_date (user_id, booking_date),
    INDEX idx_status (status)
);
```

### Chats Table
```sql
CREATE TABLE chats (
    id VARCHAR(36) PRIMARY KEY,
    participants JSON NOT NULL,
    channel_name VARCHAR(255),
    last_message TEXT,
    last_message_time TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_participants (participants)
);
```

### Messages Table
```sql
CREATE TABLE messages (
    id VARCHAR(36) PRIMARY KEY,
    chat_id VARCHAR(36) NOT NULL,
    sender_id VARCHAR(36) NOT NULL,
    message TEXT NOT NULL,
    message_type ENUM('text', 'voice', 'image', 'file') DEFAULT 'text',
    audio_url TEXT,
    image_url TEXT,
    file_url TEXT,
    duration VARCHAR(10),
    is_read BOOLEAN DEFAULT FALSE,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (chat_id) REFERENCES chats(id) ON DELETE CASCADE,
    FOREIGN KEY (sender_id) REFERENCES users(id),
    INDEX idx_chat_timestamp (chat_id, timestamp),
    INDEX idx_sender (sender_id),
    INDEX idx_read (is_read)
);
```

### Reviews Table
```sql
CREATE TABLE reviews (
    id VARCHAR(36) PRIMARY KEY,
    mua_id VARCHAR(36) NOT NULL,
    user_id VARCHAR(36) NOT NULL,
    booking_id VARCHAR(36) NOT NULL,
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    images JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (mua_id) REFERENCES users(id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (booking_id) REFERENCES bookings(id),
    INDEX idx_mua_created (mua_id, created_at),
    INDEX idx_rating (rating),
    UNIQUE KEY unique_review (booking_id)
);
```

### Notifications Table
```sql
CREATE TABLE notifications (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    notification_type VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    data JSON,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_created (user_id, created_at),
    INDEX idx_read (is_read)
);
```

### Portfolio Table
```sql
CREATE TABLE portfolio (
    id VARCHAR(36) PRIMARY KEY,
    mua_id VARCHAR(36) NOT NULL,
    image_url TEXT NOT NULL,
    caption VARCHAR(255),
    category VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (mua_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_mua_category (mua_id, category)
);
```

---

## 🔌 API Implementatie

### 1. Authentication Endpoints

#### POST `/auth/register`
**Functie**: Registreer nieuwe gebruiker

**Request:**
```json
{
  "email": "user@example.com",
  "password": "securePassword123",
  "fullName": "John Doe",
  "phoneNumber": "+31612345678",
  "userType": "client",
  "language": "nl"
}
```

**Backend Logic:**
```python
def register_user(data):
    # 1. Valideer input
    validate_email(data.email)
    validate_password(data.password)
    
    # 2. Check if email exists
    if user_exists(data.email):
        raise ConflictError("Email already registered")
    
    # 3. Hash password
    password_hash = bcrypt.hash(data.password)
    
    # 4. Create user
    user = User.create(
        id=generate_uuid(),
        email=data.email,
        password_hash=password_hash,
        full_name=data.fullName,
        phone_number=data.phoneNumber,
        user_type=data.userType
    )
    
    # 5. If MUA, create MUA profile
    if data.userType == 'mua':
        MuaProfile.create(user_id=user.id)
    
    # 6. Generate tokens
    access_token = generate_jwt(user.id, expires_in=3600)
    refresh_token = generate_jwt(user.id, expires_in=86400*30)
    
    # 7. Send verification email
    send_verification_email(user.email)
    
    return {
        "userId": user.id,
        "accessToken": access_token,
        "refreshToken": refresh_token
    }
```

#### POST `/auth/login`
**Functie**: Login gebruiker

**Backend Logic:**
```python
def login_user(email, password):
    # 1. Find user
    user = User.find_by_email(email)
    if not user:
        raise UnauthorizedError("Invalid credentials")
    
    # 2. Verify password
    if not bcrypt.verify(password, user.password_hash):
        raise UnauthorizedError("Invalid credentials")
    
    # 3. Generate tokens
    access_token = generate_jwt(user.id)
    refresh_token = generate_jwt(user.id, expires_in=86400*30)
    
    # 4. Update FCM token if provided
    if fcm_token:
        user.update(fcm_token=fcm_token)
    
    return {
        "userId": user.id,
        "accessToken": access_token,
        "refreshToken": refresh_token,
        "userType": user.user_type
    }
```

---

### 2. MUA Search

#### GET `/muas/search`
**Functie**: Zoek makeup artists met filters

**Query Parameters:**
```
?query=Emma
&location=Amsterdam
&specialty=Bridal
&minPrice=50
&maxPrice=150
&sortBy=rating
&page=1
&limit=20
```

**Backend Logic:**
```python
def search_muas(filters):
    query = MuaProfile.query().join(User)
    
    # Text search
    if filters.query:
        query = query.where(
            User.full_name.like(f"%{filters.query}%")
        )
    
    # Location filter
    if filters.location:
        query = query.where(
            MuaProfile.location['city'] == filters.location
        )
    
    # Specialty filter
    if filters.specialty:
        query = query.where(
            MuaProfile.specialties.contains(filters.specialty)
        )
    
    # Price range
    if filters.minPrice:
        query = query.where(
            MuaProfile.pricing['basePrice'] >= filters.minPrice
        )
    if filters.maxPrice:
        query = query.where(
            MuaProfile.pricing['basePrice'] <= filters.maxPrice
        )
    
    # Distance calculation (if coordinates provided)
    if filters.lat and filters.lng:
        query = query.add_column(
            haversine_distance(
                filters.lat, 
                filters.lng,
                MuaProfile.location['coordinates']['lat'],
                MuaProfile.location['coordinates']['lng']
            ).label('distance')
        )
        if filters.maxDistance:
            query = query.having('distance <= %s', filters.maxDistance)
    
    # Sorting
    if filters.sortBy == 'rating':
        query = query.order_by(MuaProfile.rating_average.desc())
    elif filters.sortBy == 'price':
        query = query.order_by(MuaProfile.pricing['basePrice'].asc())
    elif filters.sortBy == 'distance':
        query = query.order_by('distance')
    
    # Pagination
    total = query.count()
    results = query.paginate(
        page=filters.page,
        per_page=filters.limit
    )
    
    return {
        "muas": [format_mua(m) for m in results],
        "pagination": {
            "currentPage": filters.page,
            "totalPages": ceil(total / filters.limit),
            "totalResults": total,
            "limit": filters.limit
        }
    }
```

---

### 3. Booking Management

#### POST `/bookings`
**Functie**: Create nieuwe booking

**Backend Logic:**
```python
def create_booking(data):
    # 1. Validate MUA exists and is available
    mua = MuaProfile.find(data.muaId)
    if not mua:
        raise NotFoundError("MUA not found")
    
    if not mua.is_available_at(data.date, data.time):
        raise ConflictError("MUA not available at this time")
    
    # 2. Create booking
    booking = Booking.create(
        id=generate_uuid(),
        mua_id=data.muaId,
        user_id=data.userId,
        service=data.service,
        booking_date=data.date,
        booking_time=data.time,
        location=data.location,
        price=data.price,
        notes=data.notes,
        status='pending'
    )
    
    # 3. Create chat room if not exists
    chat = get_or_create_chat(data.userId, data.muaId)
    
    # 4. Send notifications
    send_notification(
        user_id=data.muaId,
        type='new_booking',
        title='New Booking Request',
        message=f'New booking request for {data.service}',
        data={'bookingId': booking.id}
    )
    
    # 5. Send confirmation email
    send_booking_email(booking)
    
    return booking
```

#### PATCH `/bookings/:bookingId/status`
**Functie**: Update booking status

**Backend Logic:**
```python
def update_booking_status(booking_id, status):
    booking = Booking.find(booking_id)
    if not booking:
        raise NotFoundError("Booking not found")
    
    old_status = booking.status
    booking.update(status=status)
    
    # Update MUA earnings if completed
    if status == 'completed' and old_status != 'completed':
        mua = MuaProfile.find(booking.mua_id)
        mua.update(
            total_earnings=mua.total_earnings + booking.price
        )
    
    # Send notifications
    send_notification(
        user_id=booking.user_id,
        type='booking_status_changed',
        title=f'Booking {status.title()}',
        message=f'Your booking has been {status}',
        data={'bookingId': booking.id, 'status': status}
    )
    
    # WebSocket event
    broadcast_to_user(booking.user_id, {
        'event': 'booking:status_changed',
        'data': {
            'bookingId': booking.id,
            'status': status
        }
    })
    
    return booking
```

---

### 4. Real-time Chat

#### WebSocket Implementation

**Connection:**
```python
@websocket.route('/ws')
async def websocket_handler(websocket):
    # 1. Authenticate
    user_id = authenticate_websocket(websocket.query['token'])
    if not user_id:
        await websocket.close(code=4001, reason="Unauthorized")
        return
    
    # 2. Register connection
    connection_manager.connect(user_id, websocket)
    
    try:
        while True:
            # 3. Receive message
            data = await websocket.receive_json()
            
            if data['type'] == 'message':
                # Save message
                message = Message.create(
                    id=generate_uuid(),
                    chat_id=data['chatId'],
                    sender_id=user_id,
                    message=data['message'],
                    message_type=data.get('messageType', 'text'),
                    timestamp=datetime.now()
                )
                
                # Update chat
                Chat.update(data['chatId'], {
                    'last_message': data['message'],
                    'last_message_time': datetime.now()
                })
                
                # Send to other participant
                chat = Chat.find(data['chatId'])
                recipient_id = [p for p in chat.participants if p != user_id][0]
                
                await connection_manager.send_to_user(recipient_id, {
                    'event': 'message:new',
                    'data': message.to_dict()
                })
                
                # Send push notification if offline
                if not connection_manager.is_online(recipient_id):
                    send_push_notification(recipient_id, {
                        'title': 'New Message',
                        'body': data['message'][:50]
                    })
    
    except WebSocketDisconnect:
        connection_manager.disconnect(user_id)
```

---

### 5. File Upload

#### POST `/upload`
**Functie**: Upload afbeeldingen (profiel, portfolio, chat)

**Backend Logic:**
```python
async def upload_file(file, file_type, user_id):
    # 1. Validate file
    validate_file(file, max_size=5*1024*1024, allowed_types=['image/jpeg', 'image/png'])
    
    # 2. Generate unique filename
    filename = f"{generate_uuid()}_{sanitize_filename(file.filename)}"
    
    # 3. Optimize image
    image = Image.open(file)
    if image.width > 1920:
        image.thumbnail((1920, 1920))
    
    # 4. Upload to CDN (S3, CloudFlare, etc.)
    url = await cdn.upload(
        file=image,
        path=f"uploads/{file_type}/{user_id}/{filename}",
        content_type=file.content_type
    )
    
    # 5. Save to database
    file_record = File.create(
        id=generate_uuid(),
        user_id=user_id,
        file_url=url,
        file_type=file_type,
        file_size=file.size,
        mime_type=file.content_type
    )
    
    return {
        "fileUrl": url,
        "fileId": file_record.id
    }
```

---

## 🔐 Security

### Authentication
```python
# JWT Token Generation
def generate_jwt(user_id, expires_in=3600):
    payload = {
        'user_id': user_id,
        'exp': datetime.utcnow() + timedelta(seconds=expires_in),
        'iat': datetime.utcnow()
    }
    return jwt.encode(payload, SECRET_KEY, algorithm='HS256')

# Middleware
def require_auth(f):
    def wrapper(*args, **kwargs):
        token = request.headers.get('Authorization', '').replace('Bearer ', '')
        try:
            payload = jwt.decode(token, SECRET_KEY, algorithms=['HS256'])
            request.user_id = payload['user_id']
            return f(*args, **kwargs)
        except jwt.ExpiredSignatureError:
            return {'error': 'Token expired'}, 401
        except jwt.InvalidTokenError:
            return {'error': 'Invalid token'}, 401
    return wrapper
```

### Rate Limiting
```python
from flask_limiter import Limiter

limiter = Limiter(
    app,
    key_func=lambda: request.headers.get('X-User-ID'),
    default_limits=["100 per minute"]
)

@app.route('/muas/search')
@limiter.limit("20 per minute")
def search_muas():
    # ...
```

---

## 📊 Performance Optimization

### Database Indexing
```sql
-- Compound indexes for common queries
CREATE INDEX idx_bookings_mua_date_status ON bookings(mua_id, booking_date, status);
CREATE INDEX idx_messages_chat_timestamp ON messages(chat_id, timestamp DESC);
CREATE INDEX idx_mua_location_rating ON mua_profiles(location, rating_average DESC);
```

### Caching
```python
from redis import Redis

cache = Redis(host='localhost', port=6379)

def get_mua_profile(mua_id):
    # Try cache first
    cached = cache.get(f'mua:{mua_id}')
    if cached:
        return json.loads(cached)
    
    # Get from database
    mua = MuaProfile.find(mua_id)
    
    # Cache for 5 minutes
    cache.setex(f'mua:{mua_id}', 300, json.dumps(mua.to_dict()))
    
    return mua
```

---

## 🚀 Deployment Checklist

- [ ] Database migrations setup
- [ ] Environment variables configured
- [ ] CDN voor file storage
- [ ] Redis voor caching
- [ ] WebSocket server
- [ ] SSL certificaat
- [ ] CORS configuratie
- [ ] Rate limiting
- [ ] Logging & monitoring
- [ ] Backup strategie
- [ ] CI/CD pipeline

---

## 📞 Support

Voor vragen over backend integratie:
- Email: dev@muamatch.com
- Slack: #backend-support

---

**Happy Coding! 🚀**























