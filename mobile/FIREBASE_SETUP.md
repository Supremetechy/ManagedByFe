# Firebase Cloud Messaging Setup Guide

This guide will help you set up Firebase Cloud Messaging (FCM) for push notifications in the Managed By Fe app.

## Prerequisites

- Firebase account (create one at https://firebase.google.com)
- Flutter development environment set up
- iOS: Apple Developer account (for APNs)
- Android: No additional account needed

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Add project"
3. Enter project name: "Managed By Fe"
4. Follow the setup wizard
5. Enable Google Analytics (optional)

## Step 2: Add Firebase to iOS

1. In Firebase Console, click iOS icon
2. Enter iOS bundle ID (e.g., `com.managedbefe.app`)
3. Download `GoogleService-Info.plist`
4. Add file to `ios/Runner/` directory in Xcode
5. Install Firebase dependencies:
   ```bash
   cd ios
   pod install
   ```

6. Update `ios/Runner/Info.plist`:
   ```xml
   <key>UIBackgroundModes</key>
   <array>
     <string>fetch</string>
     <string>remote-notification</string>
   </array>
   ```

## Step 3: Add Firebase to Android

1. In Firebase Console, click Android icon
2. Enter Android package name (e.g., `com.managedbefe.app`)
3. Download `google-services.json`
4. Place file in `android/app/` directory

5. Update `android/build.gradle`:
   ```gradle
   buildscript {
     dependencies {
       classpath 'com.google.gms:google-services:4.3.15'
     }
   }
   ```

6. Update `android/app/build.gradle`:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   
   android {
     defaultConfig {
       minSdkVersion 21  // FCM requires 21+
     }
   }
   ```

## Step 4: Add Flutter Dependencies

Add to `pubspec.yaml`:
```yaml
dependencies:
  firebase_core: ^2.24.2
  firebase_messaging: ^14.7.9
  flutter_local_notifications: ^16.3.0
```

Run:
```bash
flutter pub get
```

## Step 5: Initialize Firebase in App

Update `lib/main.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  // Initialize notifications
  await NotificationService().initialize();
  
  runApp(const ManagedByFeApp());
}
```

## Step 6: Uncomment Firebase Code

In `lib/services/notification_service.dart`, uncomment:
- Firebase imports
- Firebase initialization code
- Message handlers

## Step 7: Configure APNs (iOS Only)

1. Log in to [Apple Developer Portal](https://developer.apple.com)
2. Go to Certificates, Identifiers & Profiles
3. Create APNs Key:
   - Click Keys → (+) button
   - Check "Apple Push Notifications service (APNs)"
   - Download the key file (.p8)
   - Note the Key ID

4. Upload APNs Key to Firebase:
   - Firebase Console → Project Settings → Cloud Messaging
   - Under iOS app configuration, upload APNs key
   - Enter Team ID and Key ID

## Step 8: Test Notifications

### From Firebase Console:
1. Go to Cloud Messaging
2. Click "Send your first message"
3. Enter notification details
4. Select target app
5. Send test message

### Programmatically:
```dart
// Get FCM token
String? token = await FirebaseMessaging.instance.getToken();
print('FCM Token: $token');

// Send token to your backend
// Store it in user profile for targeted notifications
```

## Step 9: Backend Integration

Update your Node.js backend to send notifications:

```bash
npm install firebase-admin
```

Create `src/services/notification.service.js`:
```javascript
const admin = require('firebase-admin');

// Initialize with service account
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

async function sendNotification(token, title, body, data) {
  const message = {
    notification: { title, body },
    data: data,
    token: token
  };
  
  await admin.messaging().send(message);
}
```

## Notification Types to Implement

### 1. Rent Payment Reminders
- Send 3 days before due date
- Send on due date
- Send when overdue

### 2. Lease Expiration Alerts
- 60 days before expiration
- 30 days before expiration
- 7 days before expiration

### 3. Maintenance Updates
- New request created
- Status changed
- Request completed

### 4. Payment Confirmations
- Payment received
- Payment processed

## Testing Checklist

- [ ] iOS foreground notifications
- [ ] iOS background notifications
- [ ] iOS notification tap handling
- [ ] Android foreground notifications
- [ ] Android background notifications
- [ ] Android notification tap handling
- [ ] Token refresh handling
- [ ] Backend integration

## Troubleshooting

### iOS Issues:
- Ensure APNs key is uploaded correctly
- Check bundle ID matches exactly
- Verify provisioning profile includes push notifications
- Test on physical device (simulator doesn't support push)

### Android Issues:
- Ensure `google-services.json` is in correct location
- Check package name matches exactly
- Verify minSdkVersion is 21+
- Test notification channels

## Security Best Practices

1. Never commit Firebase config files to public repos
2. Use environment variables for sensitive data
3. Implement server-side token validation
4. Regularly rotate service account keys
5. Limit FCM token scope on backend

## Additional Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev)
- [FCM Best Practices](https://firebase.google.com/docs/cloud-messaging/best-practices)

---

**Note**: Push notifications require physical devices for testing. iOS simulator and Android emulator do not support push notifications.
