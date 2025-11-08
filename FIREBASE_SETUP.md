# Firebase Setup Guide

This guide will help you configure Firebase for the Smart Bins project.

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: `smart-bins-thu-dau-mot`
4. Disable Google Analytics (optional)
5. Click "Create project"

## Step 2: Enable Firebase Services

### Realtime Database

1. In Firebase Console, go to "Build" → "Realtime Database"
2. Click "Create Database"
3. Choose location: `asia-southeast1` (Singapore - closest to Vietnam)
4. Start in "Test mode" for development
5. Click "Enable"

### Storage

1. Go to "Build" → "Storage"
2. Click "Get started"
3. Start in "Test mode" for development
4. Choose location: `asia-southeast1`
5. Click "Done"

## Step 3: Configure Flutter App

### Install Required Tools

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Make sure flutterfire is in your PATH
export PATH="$PATH":"$HOME/.pub-cache/bin"
```

### Run FlutterFire Configuration

```bash
# Login to Firebase
firebase login

# Configure Firebase for this Flutter project
flutterfire configure
```

This will:
- List your Firebase projects
- Let you select `smart-bins-thu-dau-mot`
- Generate `lib/firebase_options.dart` with platform-specific configs
- Update Android and iOS configuration files

### Enable Firebase in App

After running `flutterfire configure`, uncomment these lines in `lib/main.dart`:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

## Step 4: Set Up Database Structure

### Import Initial Data

1. Go to Firebase Console → Realtime Database
2. Click the three dots (⋮) → "Import JSON"
3. Create a file `firebase_initial_data.json`:

```json
{
  "bins": {
    "bin_01": {
      "name": "Bin 1 - City Center",
      "lat": 10.9801,
      "lng": 106.6509,
      "organic_level": 0,
      "recycle_level": 0,
      "last_detected": null,
      "servo_action": null,
      "image_url": null,
      "last_update": null
    },
    "bin_02": {
      "name": "Bin 2 - Market Area",
      "lat": 10.9820,
      "lng": 106.6530,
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

4. Import this file

### Configure Security Rules

For development, use these rules (Firebase Console → Realtime Database → Rules):

```json
{
  "rules": {
    "bins": {
      ".read": true,
      ".write": true,
      "$binId": {
        ".validate": "newData.hasChildren(['name', 'lat', 'lng', 'organic_level', 'recycle_level'])"
      }
    },
    "alerts": {
      ".read": true,
      ".write": true
    }
  }
}
```

For production, restrict write access:

```json
{
  "rules": {
    "bins": {
      ".read": true,
      ".write": "auth != null",
      "$binId": {
        ".validate": "newData.hasChildren(['name', 'lat', 'lng', 'organic_level', 'recycle_level'])"
      }
    },
    "alerts": {
      ".read": true,
      ".write": "auth != null"
    }
  }
}
```

### Configure Storage Rules

For development (Firebase Console → Storage → Rules):

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /smart_bins/{allPaths=**} {
      allow read: if true;
      allow write: if true;
    }
  }
}
```

For production:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /smart_bins/bin_images/{binId}/{imageFile} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

## Step 5: Test Firebase Connection

Create a simple test to verify Firebase is working:

```dart
// In lib/main.dart or a test file
import 'package:firebase_database/firebase_database.dart';

void testFirebaseConnection() async {
  final ref = FirebaseDatabase.instance.ref('bins');
  final snapshot = await ref.get();
  
  if (snapshot.exists) {
    print('✅ Firebase connected! Data: ${snapshot.value}');
  } else {
    print('❌ No data available');
  }
}
```

## Step 6: Get Firebase URLs

You'll need these URLs for ESP32-CAM configuration:

1. **Realtime Database URL**: 
   - Go to Realtime Database in Firebase Console
   - Copy the URL (e.g., `https://smart-bins-xxx.firebaseio.com/`)

2. **Storage Bucket**: 
   - Go to Storage in Firebase Console
   - Copy the bucket name (e.g., `smart-bins-xxx.appspot.com`)

3. **Web API Key**:
   - Go to Project Settings → General
   - Copy the Web API Key

Save these for ESP32-CAM configuration.

## Troubleshooting

### FlutterFire CLI not found

```bash
# Add to PATH
export PATH="$PATH":"$HOME/.pub-cache/bin"

# Or add to ~/.bashrc or ~/.zshrc
echo 'export PATH="$PATH":"$HOME/.pub-cache/bin"' >> ~/.bashrc
```

### Firebase initialization error

Make sure you've:
1. Run `flutterfire configure`
2. Uncommented Firebase initialization in `main.dart`
3. Run `flutter pub get`

### Android build errors

Add to `android/app/build.gradle`:

```gradle
android {
    defaultConfig {
        minSdkVersion 21  // Firebase requires minimum API 21
    }
}
```

## Next Steps

After Firebase is configured:
1. ✅ Test the app runs: `flutter run`
2. ✅ Verify Firebase connection
3. ✅ Move to Task 1.1: Configure Firebase services and data models
4. ✅ Set up Google Maps API key

## Resources

- [Firebase Console](https://console.firebase.google.com/)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firebase Realtime Database](https://firebase.google.com/docs/database)
- [Firebase Storage](https://firebase.google.com/docs/storage)
