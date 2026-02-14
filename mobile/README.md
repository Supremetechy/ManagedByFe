# Managed By Fe - Mobile App

A Flutter-based mobile application for Real Estate Property Management.

## 🎯 Overview

This mobile application provides property managers with a comprehensive tool to manage properties, tenants, maintenance requests, and payments on the go.

## 🏗️ Architecture

The app follows a clean architecture pattern with clear separation of concerns:

```
lib/
├── config/          # App configuration (theme, routes, constants)
├── models/          # Data models
├── providers/       # State management (Provider pattern)
├── services/        # API services and business logic
├── screens/         # UI screens
├── widgets/         # Reusable UI components
└── main.dart        # App entry point
```

## ✨ Features

### Authentication
- User registration and login
- Secure token-based authentication
- Profile management

### Property Management
- View all properties
- Add new properties
- Edit property details
- Track occupancy status

### Tenant Management
- Tenant directory
- Lease tracking
- Contact information
- Lease expiration alerts

### Maintenance Requests
- Create maintenance tickets
- Priority levels (Low, Medium, High, Urgent)
- Status tracking (Pending, In Progress, Completed)
- Image attachments
- Cost estimation and tracking

### Payment Tracking
- Record rent payments
- Track payment history
- Overdue payment alerts
- Multiple payment types

### Reports & Analytics
- Property portfolio overview
- Revenue tracking
- Maintenance cost analysis
- Dashboard with key metrics

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio or Xcode
- A running instance of the backend API

### Installation

1. **Install dependencies**
   ```bash
   flutter pub get
   ```

2. **Configure API endpoint**
   
   Edit `lib/config/constants.dart` and update the `baseUrl`:
   ```dart
   static const String baseUrl = 'http://your-api-url:3000/api';
   ```

3. **Run the app**
   ```bash
   # For development
   flutter run
   
   # For specific device
   flutter run -d <device-id>
   
   # For Android
   flutter run -d android
   
   # For iOS
   flutter run -d ios
   ```

### Building for Production

#### Android
```bash
flutter build apk --release
# or for app bundle
flutter build appbundle --release
```

#### iOS
```bash
flutter build ios --release
```

## 📦 Dependencies

### Core Dependencies
- **flutter**: SDK
- **provider**: State management
- **go_router**: Navigation
- **dio**: HTTP client
- **flutter_secure_storage**: Secure local storage

### UI Dependencies
- **google_fonts**: Custom fonts
- **flutter_svg**: SVG support
- **cached_network_image**: Image caching
- **fl_chart**: Charts and graphs

### Form & Validation
- **flutter_form_builder**: Form building
- **form_builder_validators**: Input validation

### Utilities
- **intl**: Internationalization and date formatting
- **uuid**: Unique ID generation
- **file_picker**: File selection
- **image_picker**: Image selection
- **pdf**: PDF generation

## 🎨 Theming

The app supports both light and dark themes using Material Design 3. Theme configuration is in `lib/config/theme.dart`.

## 🔐 Security

- Secure token storage using `flutter_secure_storage`
- API authentication using JWT tokens
- Input validation on all forms

## 📱 Supported Platforms

- ✅ Android (API 21+)
- ✅ iOS (iOS 12+)

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage
```

## 🐛 Debugging

```bash
# Run in debug mode with verbose logging
flutter run --verbose

# Analyze code
flutter analyze
```

## 📝 Code Style

This project uses the official Flutter linting rules:
```bash
flutter analyze
```

## 🔄 State Management

The app uses the Provider pattern for state management. Each feature has its own provider:
- `AuthProvider`: User authentication
- `PropertyProvider`: Property management
- `TenantProvider`: Tenant management
- `MaintenanceProvider`: Maintenance requests
- `PaymentProvider`: Payment tracking

## 🌐 API Integration

All API calls are handled through service classes in `lib/services/`:
- `ApiService`: Base HTTP client with interceptors
- `AuthService`: Authentication endpoints
- `PropertyService`: Property CRUD operations
- `TenantService`: Tenant CRUD operations
- `MaintenanceService`: Maintenance request operations
- `PaymentService`: Payment operations

## 📄 Models

Data models are defined in `lib/models/`:
- `User`: User account information
- `Property`: Property details
- `Tenant`: Tenant information and lease details
- `MaintenanceRequest`: Maintenance ticket information
- `Payment`: Payment transaction details

## 🎯 Roadmap

- [ ] Push notifications for important events
- [ ] Offline mode with local database sync
- [ ] Document storage and management
- [ ] In-app messaging with tenants
- [ ] Calendar view for lease expirations
- [ ] Advanced analytics and reporting
- [ ] Multi-language support

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📞 Support

For issues or questions, please open an issue in the repository.
