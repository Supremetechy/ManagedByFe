# Managed By Fe - Backend API

Node.js/Express REST API for the Managed By Fe Property Management application.

## 🎯 Overview

This is a RESTful API server that provides backend services for property management, including authentication, property tracking, tenant management, maintenance requests, and payment processing.

## 🏗️ Architecture

```
src/
├── config/          # Configuration files (database, etc.)
├── controllers/     # Route controllers (business logic)
├── middleware/      # Custom middleware (auth, validation, error handling)
├── models/          # Mongoose models (database schemas)
├── routes/          # API routes
└── server.js        # App entry point
```

## ✨ Features

- **RESTful API Design**: Clean and intuitive endpoints
- **JWT Authentication**: Secure token-based authentication
- **MongoDB Integration**: NoSQL database with Mongoose ODM
- **Input Validation**: Request validation using express-validator
- **Error Handling**: Centralized error handling middleware
- **Security**: Helmet.js for security headers
- **CORS Support**: Cross-origin resource sharing enabled
- **Compression**: Response compression for better performance

## 🚀 Getting Started

### Prerequisites

- Node.js (v16 or higher)
- npm or yarn
- MongoDB (local installation or MongoDB Atlas account)

### Installation

1. **Install dependencies**
   ```bash
   npm install
   ```

2. **Environment Configuration**
   
   Copy the example environment file:
   ```bash
   cp .env.example .env
   ```
   
   Edit `.env` and configure your environment variables:
   ```env
   PORT=3000
   NODE_ENV=development
   MONGODB_URI=mongodb://localhost:27017/managed_by_fe
   JWT_SECRET=your-secret-key-change-this-in-production
   JWT_EXPIRE=7d
   CLIENT_URL=http://localhost:3000
   ```

3. **Start MongoDB**
   
   If using local MongoDB:
   ```bash
   mongod
   ```
   
   Or use MongoDB Atlas cloud service.

4. **Run the server**
   
   Development mode (with auto-reload):
   ```bash
   npm run dev
   ```
   
   Production mode:
   ```bash
   npm start
   ```

The server will start on `http://localhost:3000` (or the PORT specified in .env).

## 📚 API Documentation

### Authentication Endpoints

#### Register User
```http
POST /api/auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123",
  "firstName": "John",
  "lastName": "Doe"
}
```

#### Login
```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}
```

#### Get Current User
```http
GET /api/auth/me
Authorization: Bearer <token>
```

### Property Endpoints

All property endpoints require authentication.

#### Get All Properties
```http
GET /api/properties
Authorization: Bearer <token>
```

#### Get Single Property
```http
GET /api/properties/:id
Authorization: Bearer <token>
```

#### Create Property
```http
POST /api/properties
Authorization: Bearer <token>
Content-Type: application/json

{
  "name": "Sunset Apartments",
  "address": "123 Main St",
  "city": "Los Angeles",
  "state": "CA",
  "zipCode": "90001",
  "propertyType": "Apartment",
  "numberOfUnits": 10,
  "monthlyRent": 2000
}
```

#### Update Property
```http
PUT /api/properties/:id
Authorization: Bearer <token>
Content-Type: application/json
```

#### Delete Property
```http
DELETE /api/properties/:id
Authorization: Bearer <token>
```

### Tenant Endpoints

#### Get All Tenants
```http
GET /api/tenants
Authorization: Bearer <token>

# Filter by property
GET /api/tenants?propertyId=<property-id>
```

#### Create Tenant
```http
POST /api/tenants
Authorization: Bearer <token>
Content-Type: application/json

{
  "firstName": "Jane",
  "lastName": "Smith",
  "email": "jane@example.com",
  "phoneNumber": "555-1234",
  "property": "<property-id>",
  "monthlyRent": 2000,
  "securityDeposit": 4000,
  "leaseStartDate": "2024-01-01",
  "leaseEndDate": "2024-12-31"
}
```

### Maintenance Endpoints

#### Get All Maintenance Requests
```http
GET /api/maintenance
Authorization: Bearer <token>

# Filter by property
GET /api/maintenance?propertyId=<property-id>
```

#### Create Maintenance Request
```http
POST /api/maintenance
Authorization: Bearer <token>
Content-Type: application/json

{
  "property": "<property-id>",
  "title": "Leaking Faucet",
  "description": "Kitchen faucet is leaking",
  "category": "Plumbing",
  "priority": "High"
}
```

### Payment Endpoints

#### Get All Payments
```http
GET /api/payments
Authorization: Bearer <token>

# Filter by tenant
GET /api/payments?tenantId=<tenant-id>

# Filter by property
GET /api/payments?propertyId=<property-id>
```

#### Create Payment
```http
POST /api/payments
Authorization: Bearer <token>
Content-Type: application/json

{
  "tenant": "<tenant-id>",
  "property": "<property-id>",
  "amount": 2000,
  "paymentType": "Rent",
  "dueDate": "2024-01-01",
  "status": "Pending"
}
```

## 🗄️ Database Models

### User
- email (unique)
- password (hashed)
- firstName
- lastName
- phoneNumber
- role (property_manager, admin, staff)

### Property
- name
- address, city, state, zipCode
- propertyType
- numberOfUnits
- bedrooms, bathrooms, squareFeet
- monthlyRent
- owner (ref: User)
- isOccupied

### Tenant
- firstName, lastName
- email, phoneNumber
- emergencyContact, emergencyPhone
- property (ref: Property)
- monthlyRent, securityDeposit
- leaseStartDate, leaseEndDate
- leaseStatus

### MaintenanceRequest
- property (ref: Property)
- tenant (ref: Tenant)
- title, description
- category, priority, status
- estimatedCost, actualCost
- scheduledDate, completedDate

### Payment
- tenant (ref: Tenant)
- property (ref: Property)
- amount, paymentType, status
- dueDate, paidDate
- transactionId

## 🔐 Security

- Passwords hashed using bcryptjs
- JWT tokens for authentication
- Protected routes with middleware
- Helmet.js for security headers
- Input validation and sanitization
- CORS configured for client access

## 🧪 Testing

```bash
# Run tests
npm test

# Run tests with watch mode
npm run test:watch
```

## 📝 Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| PORT | Server port | 3000 |
| NODE_ENV | Environment (development/production) | development |
| MONGODB_URI | MongoDB connection string | mongodb://localhost:27017/managed_by_fe |
| JWT_SECRET | Secret key for JWT | - |
| JWT_EXPIRE | JWT expiration time | 7d |
| CLIENT_URL | Frontend URL for CORS | * |

## 🐛 Error Handling

The API uses centralized error handling middleware that provides consistent error responses:

```json
{
  "success": false,
  "message": "Error message here"
}
```

Common HTTP status codes:
- 200: Success
- 201: Created
- 400: Bad Request
- 401: Unauthorized
- 403: Forbidden
- 404: Not Found
- 500: Server Error

## 📊 Logging

The API uses Morgan for HTTP request logging in development mode.

## 🚀 Deployment

### Production Checklist

1. Set `NODE_ENV=production` in environment
2. Use strong JWT_SECRET
3. Configure MongoDB Atlas or production database
4. Set up proper CORS origins
5. Enable HTTPS
6. Set up monitoring and logging
7. Configure backup strategy

### Deploy to Heroku

```bash
# Login to Heroku
heroku login

# Create app
heroku create managed-by-fe-api

# Set environment variables
heroku config:set NODE_ENV=production
heroku config:set MONGODB_URI=<your-mongodb-uri>
heroku config:set JWT_SECRET=<your-secret>

# Deploy
git push heroku main
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📄 License

This project is licensed under the ISC License.

## 📞 Support

For issues or questions, please open an issue in the repository.
