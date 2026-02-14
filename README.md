# Managed By Fe

A comprehensive Real Estate Property Management application built with Flutter (mobile) and Node.js/Express (backend).

## 📱 Features

- **Property Management**: Add, edit, and manage multiple properties
- **Tenant Management**: Track tenant information, leases, and contact details
- **Maintenance Requests**: Create and monitor maintenance tasks with priority levels
- **Payment Tracking**: Record and track rent payments, late fees, and other charges
- **Reports & Analytics**: Generate insights on your property portfolio
- **User Authentication**: Secure login and user management

## 🏗️ Project Structure

```
Managed By Fe/
├── mobile/          # Flutter mobile application
├── backend/         # Node.js/Express API server
└── README.md        # This file
```

## 🚀 Getting Started

### Prerequisites

- **For Mobile App**:
  - Flutter SDK (3.0.0 or higher)
  - Dart SDK
  - Android Studio / Xcode (for mobile development)

- **For Backend**:
  - Node.js (v16 or higher)
  - MongoDB (local or Atlas)
  - npm or yarn

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd "Managed By Fe"
   ```

2. **Set up the backend**
   ```bash
   cd backend
   npm install
   cp .env.example .env
   # Edit .env file with your configuration
   npm run dev
   ```

3. **Set up the mobile app**
   ```bash
   cd mobile
   flutter pub get
   flutter run
   ```

For detailed setup instructions, see:
- [Mobile App README](./mobile/README.md)
- [Backend README](./backend/README.md)

## 📚 Documentation

### Mobile App (Flutter)
- Built with Flutter for cross-platform support (iOS & Android)
- State management using Provider
- Clean architecture with separation of concerns
- Material Design 3 UI

### Backend (Node.js/Express)
- RESTful API design
- MongoDB database with Mongoose ODM
- JWT authentication
- Input validation and error handling

## 🔐 Security

- Password hashing with bcrypt
- JWT-based authentication
- Protected routes with middleware
- Input validation and sanitization

## 📄 License

This project is licensed under the ISC License.

## 👥 Contributors

- Property Management Team

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📞 Support

For support, please contact the development team.
