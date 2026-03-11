# Firebase Setup Guide

This guide will help you set up Firebase for your Flutter questionnaire app.

## Prerequisites
- A Firebase project created at [Firebase Console](https://console.firebase.google.com/)
- Flutter SDK installed
- Android Studio / Xcode for mobile app setup

## 1. Firebase Project Setup

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or select existing project
3. Follow the setup wizard

## 2. Android Setup

1. In Firebase Console, go to Project Settings
2. Click "Add app" → Android
3. Enter your Android package name (found in `android/app/build.gradle`)
4. Download `google-services.json`
5. Place it in `android/app/` directory
6. Add the following to `android/build.gradle`:
   ```gradle
   buildscript {
     dependencies {
       classpath 'com.google.gms:google-services:4.3.15'
     }
   }
   ```
7. Add the following to `android/app/build.gradle`:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

## 3. iOS Setup

1. In Firebase Console, go to Project Settings
2. Click "Add app" → iOS
3. Enter your iOS bundle ID (found in `ios/Runner.xcodeproj`)
4. Download `GoogleService-Info.plist`
5. Open `ios/Runner.xcworkspace` in Xcode
6. Drag the plist file into the Runner project root
7. Add the following to `ios/Runner/Info.plist`:
   ```xml
   <key>CFBundleURLTypes</key>
   <array>
     <dict>
       <key>CFBundleURLName</key>
       <string>firebase.auth</string>
       <key>CFBundleURLSchemes</key>
       <array>
         <string>YOUR_REVERSED_CLIENT_ID</string>
       </array>
     </dict>
   </array>
   ```

## 4. Firebase Services Configuration

### Authentication
1. In Firebase Console, go to Authentication
2. Click "Get started"
3. Enable "Email/Password" sign-in method
4. Configure email/password settings as needed

### Firestore Database
1. In Firebase Console, go to Firestore Database
2. Click "Create database"
3. Choose "Start in test mode" for development
4. Select a location for your database

### Security Rules
For development, use these test rules in Firestore:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.time < timestamp.date(2024, 12, 31);
    }
  }
}
```

For production, implement proper security rules:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Users can only read/write their own submissions
    match /submissions/{submissionId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.firebaseUid;
    }
    
    // Questionnaires can be read by all authenticated users
    match /questionnaires/{questionnaireId} {
      allow read: if request.auth != null;
    }
  }
}
```

## 5. Cloud Storage (Optional)

If you need file storage:
1. In Firebase Console, go to Storage
2. Click "Get started"
3. Follow the setup wizard
4. Configure security rules appropriately

## 6. Run the App

1. Run `flutter pub get` to ensure all dependencies are installed
2. Run `dart run build_runner build --delete-conflicting-outputs` to regenerate Hive adapters
3. Run `flutter run` to start the app

## 7. Testing

1. Open the app
2. Try registering a new account with email/password
3. Verify the user appears in Firebase Authentication
4. Check Firestore for user data
5. Submit a questionnaire and verify data appears in Firestore

## 8. Production Checklist

- [ ] Enable Email/Password authentication
- [ ] Configure proper Firestore security rules
- [ ] Set up appropriate Firebase project location
- [ ] Enable App Check if needed
- [ ] Configure Firebase Analytics
- [ ] Set up Firebase Crashlytics
- [ ] Test on real devices
- [ ] Verify all Firebase services work in production build

## Troubleshooting

### Common Issues
1. **"Missing google-services.json"**: Ensure the file is placed in `android/app/`
2. **"Authentication not working"**: Check if Email/Password is enabled in Firebase Console
3. **"Firestore permissions denied"**: Review and update security rules
4. **"Build errors"**: Run `flutter clean` and `flutter pub get`

### Debug Commands
```bash
# Clean build cache
flutter clean

# Reinstall dependencies
flutter pub get

# Check Firebase configuration
flutterfire configure

# Run with verbose logging
flutter run --verbose
```

## Firebase Features Used

- **Authentication**: Email/Password sign-in
- **Firestore**: User data and questionnaire submissions
- **Cloud Messaging**: Push notifications (configured)
- **Cloud Storage**: File uploads (configured)

## Next Steps

1. Implement proper error handling
2. Add offline sync capabilities
3. Set up Firebase Analytics
4. Configure production security rules
5. Add more authentication providers (Google, Apple, etc.)

For more information, visit the [FlutterFire documentation](https://firebase.flutter.dev/docs/overview).
