# UniSwap Backend Architecture Plan

## Overview
Complete backend system for UniSwap Flutter app targeting scalability, reliability, performance, and security.

## Technology Stack
- **Runtime**: Node.js 18+ with Express.js
- **Database**: PostgreSQL (Render hosted)
- **Authentication**: JWT with bcrypt password hashing
- **File Storage**: Google Drive API integration
- **Real-time**: Socket.IO for messaging
- **Validation**: Joi for request validation
- **Security**: Helmet, CORS, rate limiting, input sanitization
- **Logging**: Winston with structured logging
- **Testing**: Jest + Supertest
- **Documentation**: Swagger/OpenAPI 3.0

## Project Structure
```
backend/
├── src/
│   ├── config/
│   │   ├── database.js          # PostgreSQL configuration
│   │   ├── googleDrive.js       # Google Drive API setup
│   │   ├── jwt.js               # JWT configuration
│   │   └── redis.js             # Redis for sessions/caching
│   ├── controllers/
│   │   ├── authController.js    # Authentication endpoints
│   │   ├── userController.js    # User management
│   │   ├── productController.js # Product CRUD operations
│   │   ├── messageController.js # Messaging system
│   │   └── uploadController.js  # File upload handling
│   ├── middleware/
│   │   ├── auth.js              # JWT verification
│   │   ├── validation.js        # Request validation
│   │   ├── rateLimiter.js       # Rate limiting
│   │   ├── security.js          # Security headers
│   │   └── errorHandler.js      # Global error handling
│   ├── models/
│   │   ├── User.js              # User model
│   │   ├── Product.js           # Product model
│   │   ├── Message.js           # Message model
│   │   ├── Chat.js              # Chat room model
│   │   └── Review.js            # Review model
│   ├── routes/
│   │   ├── auth.js              # Authentication routes
│   │   ├── users.js             # User routes
│   │   ├── products.js          # Product routes
│   │   ├── messages.js          # Message routes
│   │   └── uploads.js           # Upload routes
│   ├── services/
│   │   ├── authService.js       # Authentication logic
│   │   ├── userService.js       # User business logic
│   │   ├── productService.js    # Product business logic
│   │   ├── messageService.js    # Messaging logic
│   │   ├── uploadService.js     # File upload logic
│   │   └── emailService.js      # Email notifications
│   ├── utils/
│   │   ├── logger.js            # Winston logger setup
│   │   ├── validators.js        # Joi validation schemas
│   │   ├── helpers.js           # Utility functions
│   │   └── constants.js         # Application constants
│   ├── database/
│   │   ├── migrations/          # Database migrations
│   │   └── seeders/             # Database seeders
│   ├── sockets/
│   │   └── messageSocket.js     # Socket.IO message handling
│   └── app.js                   # Express app setup
├── tests/
│   ├── unit/                    # Unit tests
│   ├── integration/             # Integration tests
│   └── setup.js                 # Test setup
├── docs/
│   └── api.yaml                 # Swagger API documentation
├── .env.example                 # Environment variables template
├── .gitignore                   # Git ignore rules
├── package.json                 # Dependencies and scripts
├── server.js                    # Server entry point
├── Dockerfile                   # Docker configuration
└── render.yaml                  # Render deployment config
```

## Database Schema

### Users Table
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    student_id VARCHAR(50) UNIQUE,
    university VARCHAR(100),
    phone VARCHAR(20),
    avatar_url TEXT,
    is_verified BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Products Table
```sql
CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    category VARCHAR(50) NOT NULL,
    condition VARCHAR(20) NOT NULL,
    location VARCHAR(100),
    images TEXT[], -- Array of Google Drive URLs
    is_urgent BOOLEAN DEFAULT FALSE,
    is_student_deal BOOLEAN DEFAULT FALSE,
    is_available BOOLEAN DEFAULT TRUE,
    views_count INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Chats Table
```sql
CREATE TABLE chats (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    buyer_id UUID REFERENCES users(id) ON DELETE CASCADE,
    seller_id UUID REFERENCES users(id) ON DELETE CASCADE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Messages Table
```sql
CREATE TABLE messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    chat_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    sender_id UUID REFERENCES users(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    message_type VARCHAR(20) DEFAULT 'text',
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Reviews Table
```sql
CREATE TABLE reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reviewer_id UUID REFERENCES users(id) ON DELETE CASCADE,
    reviewed_id UUID REFERENCES users(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Wishlists Table
```sql
CREATE TABLE wishlists (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, product_id)
);
```

## API Endpoints

### Authentication
- `POST /api/auth/register` - User registration
- `POST /api/auth/login` - User login
- `POST /api/auth/refresh` - Refresh JWT token
- `POST /api/auth/logout` - User logout
- `POST /api/auth/forgot-password` - Password reset request
- `POST /api/auth/reset-password` - Password reset confirmation

### Users
- `GET /api/users/profile` - Get current user profile
- `PUT /api/users/profile` - Update user profile
- `POST /api/users/verify-student` - Verify student ID
- `GET /api/users/:id/reviews` - Get user reviews
- `GET /api/users/:id/products` - Get user's products

### Products
- `GET /api/products` - Get all products (with filters)
- `GET /api/products/:id` - Get single product
- `POST /api/products` - Create new product
- `PUT /api/products/:id` - Update product
- `DELETE /api/products/:id` - Delete product
- `POST /api/products/:id/wishlist` - Add to wishlist
- `DELETE /api/products/:id/wishlist` - Remove from wishlist
- `GET /api/products/categories` - Get product categories

### Messages
- `GET /api/chats` - Get user's chats
- `GET /api/chats/:id/messages` - Get chat messages
- `POST /api/chats` - Create new chat
- `POST /api/chats/:id/messages` - Send message
- `PUT /api/messages/:id/read` - Mark message as read

### Uploads
- `POST /api/uploads/image` - Upload image to Google Drive
- `DELETE /api/uploads/image/:id` - Delete image from Google Drive

### Reviews
- `POST /api/reviews` - Create review
- `GET /api/reviews/user/:id` - Get user reviews
- `PUT /api/reviews/:id` - Update review
- `DELETE /api/reviews/:id` - Delete review

## Security Features

### Authentication & Authorization
- JWT tokens with refresh token rotation
- Password hashing with bcrypt (12 rounds)
- Role-based access control
- Session management with Redis

### Input Validation & Sanitization
- Joi schema validation for all endpoints
- SQL injection prevention with parameterized queries
- XSS protection with input sanitization
- File upload validation (type, size, content)

### Rate Limiting
- Global rate limiting: 100 requests/15 minutes
- Auth endpoints: 5 attempts/15 minutes
- Upload endpoints: 10 uploads/hour
- IP-based and user-based limiting

### Security Headers
- Helmet.js for security headers
- CORS configuration for Flutter app
- Content Security Policy
- HTTPS enforcement in production

## Performance Optimizations

### Database
- Proper indexing on frequently queried columns
- Connection pooling with pg-pool
- Query optimization and monitoring
- Database migrations for schema management

### Caching
- Redis for session storage
- API response caching for static data
- Image URL caching

### File Handling
- Google Drive API for scalable image storage
- Image compression before upload
- Lazy loading for product images

## Deployment Configuration

### Environment Variables
```
NODE_ENV=production
PORT1=3000
DATABASE_URL=postgresql://...
JWT_SECRET=...
JWT_REFRESH_SECRET=...
GOOGLE_DRIVE_CLIENT_ID=...
GOOGLE_DRIVE_CLIENT_SECRET=...
GOOGLE_DRIVE_REFRESH_TOKEN=...
REDIS_URL=...
```

### Render Deployment
- Automatic deployments from Git
- Environment variable management
- PostgreSQL database integration
- Health check endpoints
- Logging and monitoring

## Real-time Features

### Socket.IO Implementation
- Real-time messaging between users
- Online status tracking
- Message delivery confirmations
- Typing indicators
- Room-based chat organization

## Error Handling & Logging

### Error Management
- Global error handler middleware
- Custom error classes for different scenarios
- Proper HTTP status codes
- Error response standardization

### Logging
- Winston logger with multiple transports
- Structured logging with metadata
- Request/response logging
- Error tracking and monitoring

## Testing Strategy

### Unit Tests
- Service layer testing
- Utility function testing
- Model validation testing

### Integration Tests
- API endpoint testing
- Database integration testing
- Authentication flow testing

### Load Testing
- Performance testing with Artillery
- Database performance monitoring
- API response time optimization

## Monitoring & Health Checks

### Health Endpoints
- `GET /health` - Basic health check
- `GET /health/db` - Database connectivity
- `GET /health/detailed` - Comprehensive system status

### Monitoring
- Application performance monitoring
- Database query monitoring
- Error rate tracking
- Response time metrics

This architecture ensures scalability, reliability, performance, and security while providing all the features needed for the UniSwap Flutter application.