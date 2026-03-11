# Questionnaire App

A complete Flutter questionnaire application with clean architecture, GetX state management, and offline storage capabilities.

## Features

- **Authentication**: User registration and login with phone/password
- **Questionnaires**: Interactive MCQ questionnaires with progress tracking
- **Offline Storage**: Persistent data storage using Hive database
- **Location Services**: Automatic location capture on submission
- **Professional UI**: Material 3 design with responsive layout
- **State Management**: GetX for efficient state management
- **Clean Architecture**: Well-structured, maintainable codebase

## Tech Stack

- **Flutter**: Latest stable version
- **State Management**: GetX
- **Local Storage**: Hive with code generation
- **Location**: Geolocator
- **Architecture**: Clean Architecture pattern
- **UI**: Material 3 theme

## Project Structure

```
lib/
├── core/
│   ├── constants/          # App constants and colors
│   ├── utils/             # Validation utilities
│   ├── theme/             # App theme configuration
│   └── services/          # Location service
├── data/
│   ├── models/            # Data models with Hive adapters
│   ├── local/             # Hive service for local storage
│   └── mock/              # Mock questionnaire service
├── controllers/           # GetX controllers
├── views/                 # UI screens
│   ├── auth/              # Login and register screens
│   ├── home/              # Home screen with questionnaire list
│   ├── questionnaire/     # Questionnaire completion screen
│   └── profile/           # User profile and submission history
├── widgets/               # Reusable UI components
├── routes/                # App routing configuration
└── main.dart              # App entry point
```

## Setup Instructions

### Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd strelema
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Platform Setup

#### Android
- Ensure Android SDK is installed
- Add location permissions in `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
   ```

#### iOS
- Add location permissions in `ios/Runner/Info.plist`:
   ```xml
   <key>NSLocationWhenInUseUsageDescription</key>
   <string>This app needs location access to save questionnaire submission locations</string>
   ```

## Usage

### Authentication
1. **Register**: Create a new account with phone number and password
2. **Login**: Sign in with your credentials
3. **Logout**: Clear session and return to login screen

### Questionnaires
1. **Home Screen**: View available questionnaires
2. **Complete**: Answer all MCQ questions (required)
3. **Submit**: Automatically captures location and saves to local storage

### Profile
- View user information
- Check total submissions
- Browse submission history with timestamps and locations

## Data Storage

The app uses Hive for offline storage:
- **User data**: Persistent login sessions
- **Submissions**: Questionnaire responses with location data
- **Persistence**: Data survives app restarts and logouts

## Key Features

### Validation
- Phone number validation (minimum 10 digits)
- Password validation (minimum 6 characters)
- Confirm password matching
- Required field validation

### Location Services
- Automatic location capture on submission
- Fallback handling when location is unavailable
- Location data stored with submissions

### UI/UX
- Material 3 design system
- Responsive layouts
- Loading states and error handling
- Smooth transitions and animations
- Professional color scheme

### State Management
- GetX for reactive state management
- Dependency injection
- Route management with authentication guards
- Snackbar notifications

## Mock Data

The app includes 2 sample questionnaires:
1. **Technology Survey**: Programming preferences and experience
2. **Workplace Preferences**: Work style and environment choices

Each questionnaire contains 5 multiple-choice questions.

## Development

### Code Quality
- Clean architecture principles
- Separation of concerns
- Reusable components
- Type safety with Hive code generation
- Comprehensive error handling

### Testing
- Run tests: `flutter test`
- Integration tests can be added for critical user flows

## Troubleshooting

### Common Issues

1. **Build Runner Issues**
   ```bash
   flutter clean
   flutter pub get
   dart run build_runner clean
   dart run build_runner build --delete-conflicting-outputs
   ```

2. **Location Permission Denied**
   - Enable location services on device
   - Grant app location permissions
   - Check platform-specific permission settings

3. **Hive Initialization Errors**
   - Ensure build runner has generated adapters
   - Check for model class annotations
   - Verify Hive initialization in main.dart

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is for educational and interview purposes.

## Interview Notes

This project demonstrates:
- Clean architecture implementation
- GetX state management expertise
- Local database integration (Hive)
- Location services integration
- Professional UI development
- Error handling and validation
- Code organization and maintainability
- Flutter best practices

Perfect for showcasing Flutter development skills in technical interviews.
