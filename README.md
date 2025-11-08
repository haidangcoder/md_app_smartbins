# Smart Bins - Waste Management System

A comprehensive IoT-enabled waste management solution for Thu Dau Mot city consisting of a Flutter mobile app and ESP32-CAM smart bin devices.

## Features

- 🗺️ Real-time Google Maps visualization of dual-compartment smart bins
- 📊 Live monitoring of recyclable and organic waste fill levels
- 🤖 AI-powered waste classification using Edge Impulse
- 💬 Intelligent chatbot for collection route optimization
- 🔔 Automatic alerts when bins exceed 80% capacity
- 📸 Image capture and storage from ESP32-CAM devices

## Prerequisites

- Flutter SDK ^3.5.0
- Dart SDK ^3.5.0
- Firebase account and project
- Google Maps API key
- Node.js (for Firebase CLI)

## Setup Instructions

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Configure Firebase

Install Firebase CLI and FlutterFire CLI:

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Login to Firebase
firebase login

# Configure Firebase for this project
flutterfire configure
```

This will generate the `lib/firebase_options.dart` file with your Firebase configuration.

After configuration, uncomment the Firebase initialization code in `lib/main.dart`:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### 3. Configure Google Maps API

#### Android

1. Get a Google Maps API key from [Google Cloud Console](https://console.cloud.google.com/)
2. Add the API key to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest ...>
  <application ...>
    <meta-data
        android:name="com.google.android.geo.API_KEY"
        android:value="YOUR_API_KEY_HERE"/>
  </application>
</manifest>
```

#### iOS

1. Add the API key to `ios/Runner/AppDelegate.swift`:

```swift
import GoogleMaps

GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
```

2. Update `ios/Runner/Info.plist` with location permissions:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs access to location for map features.</string>
```

### 4. Firebase Database Structure

Set up your Firebase Realtime Database with this structure:

```json
{
  "bins": {
    "bin_01": {
      "name": "Bin 1",
      "lat": 10.9801,
      "lng": 106.6509,
      "organic_level": 0,
      "recycle_level": 0,
      "last_detected": null,
      "servo_action": null,
      "image_url": null,
      "last_update": null
    }
  },
  "alerts": {}
}
```

### 5. Firebase Security Rules

Configure Firebase Realtime Database rules:

```json
{
  "rules": {
    "bins": {
      ".read": true,
      ".write": true
    },
    "alerts": {
      ".read": true,
      ".write": true
    }
  }
}
```

## Running the App

```bash
# Run on connected device
flutter run

# Run on specific device
flutter run -d <device_id>

# Build for Android
flutter build apk

# Build for iOS
flutter build ios
```

## Project Structure

```
lib/
├── main.dart                      # App entry point
├── firebase_options.dart          # Firebase configuration
├── core/
│   ├── constants/                 # App constants
│   └── utils/                     # Helper functions
├── data/
│   ├── models/                    # Data models
│   └── services/                  # Firebase services
└── presentation/
    ├── screens/                   # UI screens
    ├── widgets/                   # Reusable widgets
    └── providers/                 # State management
```

## Development

### Code Style

- Follow Flutter/Dart style guide
- Use `flutter analyze` to check for issues
- Format code with `dart format .`

### Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage
```

## ESP32-CAM IoT Device

See `iot/esp32_camera/` directory for ESP32-CAM firmware code and setup instructions.

## Documentation

- [Requirements](md%20app%20smartbins/requirements.md)
- [Design](md%20app%20smartbins/design.md)
- [Implementation Tasks](md%20app%20smartbins/tasks.md)

## License

Private project - not for public distribution.
