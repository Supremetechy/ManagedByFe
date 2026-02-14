# Quick Start Guide - Managed By Fe

Get up and running with the Managed By Fe property management system in minutes!

## ⚡ Quick Setup

### 1. Backend Setup (5 minutes)

```bash
# Navigate to backend directory
cd "Managed By Fe/backend"

# Install dependencies
npm install

# Create environment file
cp .env.example .env

# Edit .env file with your settings (use any text editor)
# Required: MONGODB_URI and JWT_SECRET

# Start the backend server
npm run dev
```

✅ Backend should now be running on http://localhost:3000

### 2. Mobile App Setup (5 minutes)

```bash
# Navigate to mobile directory
cd "Managed By Fe/mobile"

# Install dependencies
flutter pub get

# Update API endpoint in lib/config/constants.dart
# Change baseUrl to your backend URL (default: http://localhost:3000/api)

# Run the app
flutter run
```

✅ Mobile app should now be running on your device/emulator

## 🎯 First Steps

### 1. Register a User
- Open the mobile app
- Click "Don't have an account? Register"
- Fill in your details
- Click "Register"

### 2. Add Your First Property
- From the dashboard, click "Add Property"
- Fill in property details
- Click "Save"

### 3. Add a Tenant
- Click "Add Tenant" from the dashboard
- Select a property
- Fill in tenant information
- Set lease dates
- Click "Save"

### 4. Create a Maintenance Request
- Click "New Maintenance" from the dashboard
- Select property
- Enter issue details
- Set priority
- Click "Submit"

### 5. Record a Payment
- Click "Record Payment"
- Select tenant
- Enter payment details
- Click "Save"

## 🔧 Configuration Tips

### Backend (.env file)
```env
PORT=3000
MONGODB_URI=mongodb://localhost:27017/managed_by_fe
JWT_SECRET=your-secret-key-here
JWT_EXPIRE=7d
```

### Mobile App (lib/config/constants.dart)
```dart
// For local development
static const String baseUrl = 'http://localhost:3000/api';

// For Android emulator accessing local backend
static const String baseUrl = 'http://10.0.2.2:3000/api';

// For iOS simulator accessing local backend
static const String baseUrl = 'http://127.0.0.1:3000/api';

// For production
static const String baseUrl = 'https://your-api-domain.com/api';
```

## 📱 Testing on Physical Devices

### Android
```bash
# Make sure your device is connected
adb devices

# Run the app
flutter run
```

### iOS
```bash
# Open iOS simulator
open -a Simulator

# Or run on connected device
flutter run
```

## 🐛 Common Issues

### Issue: "Cannot connect to backend"
- **Solution**: Make sure backend is running on the correct port
- Check firewall settings
- For Android emulator, use `http://10.0.2.2:3000/api` instead of `localhost`

### Issue: "MongoDB connection failed"
- **Solution**: Make sure MongoDB is running
- Check MONGODB_URI in .env file
- For MongoDB Atlas, verify connection string and whitelist IP

### Issue: "Flutter dependencies not found"
- **Solution**: Run `flutter pub get` in the mobile directory
- Run `flutter doctor` to check Flutter installation

### Issue: "JWT token expired"
- **Solution**: Login again to get a new token
- Check JWT_EXPIRE setting in backend .env

## 📚 Next Steps

1. **Explore Features**: Try all the features - properties, tenants, maintenance, payments
2. **Customize**: Update theme colors in `mobile/lib/config/theme.dart`
3. **Add Data**: Populate with your real property data
4. **Deploy**: Follow deployment guides in README files for production

## 🎨 Customization Ideas

### Change App Theme
Edit `mobile/lib/config/theme.dart`:
```dart
static const Color primaryColor = Color(0xFF2196F3); // Your color
```

### Add New Property Types
Edit `mobile/lib/config/constants.dart`:
```dart
static const List<String> propertyTypes = [
  'Apartment',
  'House',
  'Your New Type',
];
```

### Modify Database Fields
Edit models in `backend/src/models/` and update corresponding Flutter models

## 📞 Need Help?

- Check the detailed README files in `/mobile` and `/backend` directories
- Review the API documentation in `/backend/README.md`
- Open an issue on GitHub

## 🚀 Production Deployment

### Backend
- Deploy to Heroku, AWS, DigitalOcean, or similar
- Set up MongoDB Atlas for database
- Configure environment variables
- Enable HTTPS

### Mobile App
- Build release APK: `flutter build apk --release`
- Build iOS app: `flutter build ios --release`
- Submit to Google Play Store / Apple App Store

---

**Happy Property Managing! 🏠**
