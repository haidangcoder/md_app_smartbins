# Google Maps API Setup Guide

This guide will help you configure Google Maps API for the Smart Bins Flutter project.

## Step 1: Get Google Maps API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing project: `smart-bins-thu-dau-mot`
3. Enable the following APIs:
   - **Maps JavaScript API** (for web)
   - **Maps SDK for Android** (for Android)
   - **Maps SDK for iOS** (for iOS)

### Enable APIs

1. In Google Cloud Console, go to "APIs & Services" → "Library"
2. Search for "Maps JavaScript API" and click "Enable"
3. Search for "Maps SDK for Android" and click "Enable"
4. Search for "Maps SDK for iOS" and click "Enable"

### Create API Key

1. Go to "APIs & Services" → "Credentials"
2. Click "Create Credentials" → "API Key"
3. Copy the API key (you'll need it for all platforms)
4. Click "Restrict Key" to add security restrictions

### Restrict API Key (Recommended for Production)

For development, you can use an unrestricted key, but for production:

1. **Application restrictions:**
   - For web: Add your website URLs
   - For Android: Add your app's package name and SHA-1 fingerprint
   - For iOS: Add your app's bundle identifier

2. **API restrictions:**
   - Select "Restrict key"
   - Choose the Maps APIs you enabled above

## Step 2: Configure Web Platform

Edit `web/index.html` and replace `YOUR_API_KEY_HERE` with your actual API key:

```html
<script src="https://maps.googleapis.com/maps/api/js?key=YOUR_ACTUAL_API_KEY"></script>
```

## Step 3: Configure Android Platform

### Add API Key to AndroidManifest.xml

Edit `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest ...>
  <application ...>
    <!-- Google Maps API Key -->
    <meta-data
        android:name="com.google.android.geo.API_KEY"
        android:value="YOUR_ACTUAL_API_KEY"/>
  </application>
</manifest>
```

### Update build.gradle (if needed)

Make sure `android/app/build.gradle` has minimum SDK 21:

```gradle
android {
    defaultConfig {
        minSdkVersion 21  // Required for Google Maps
    }
}
```

## Step 4: Configure iOS Platform

### Add API Key to AppDelegate

Edit `ios/Runner/AppDelegate.swift`:

```swift
import UIKit
import Flutter
import GoogleMaps  // Add this import

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Add your Google Maps API key
    GMSServices.provideAPIKey("YOUR_ACTUAL_API_KEY")
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

### Update Podfile

Edit `ios/Podfile` and ensure platform is iOS 14.0 or higher:

```ruby
platform :ios, '14.0'
```

### Update Info.plist

Edit `ios/Runner/Info.plist` to add location permissions:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs access to location for map features.</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>This app needs access to location for map features.</string>
```

## Step 5: Test the Setup

### Test on Web

```bash
flutter run -d chrome
```

You should see:
- Google Maps centered on Thu Dau Mot (10.9801, 106.6509)
- 10 bin markers with different colors
- Interactive map with zoom and pan

### Test on Android

```bash
flutter run -d <android-device-id>
```

### Test on iOS

```bash
flutter run -d <ios-device-id>
```

## Troubleshooting

### Web: "This page can't load Google Maps correctly"

**Problem:** Invalid or missing API key

**Solution:**
1. Check that you replaced `YOUR_API_KEY_HERE` in `web/index.html`
2. Verify the API key is correct in Google Cloud Console
3. Make sure "Maps JavaScript API" is enabled
4. Clear browser cache and reload

### Android: Map shows blank or gray

**Problem:** API key not configured or incorrect

**Solution:**
1. Check `AndroidManifest.xml` has the correct API key
2. Verify "Maps SDK for Android" is enabled
3. For production, add your app's SHA-1 fingerprint to API restrictions
4. Run `flutter clean` and rebuild

### iOS: Map not showing

**Problem:** API key not configured

**Solution:**
1. Check `AppDelegate.swift` has the correct API key
2. Verify "Maps SDK for iOS" is enabled
3. Run `pod install` in the `ios/` directory
4. Clean and rebuild the project

### Getting SHA-1 Fingerprint (Android)

For debug builds:
```bash
cd android
./gradlew signingReport
```

Look for the SHA-1 under "Variant: debug" → "Task: :app:signingReport"

## API Key Security Best Practices

1. **Never commit API keys to version control**
   - Add API keys to `.gitignore`
   - Use environment variables or secure storage

2. **Use API restrictions**
   - Restrict by HTTP referrer (web)
   - Restrict by Android app (package name + SHA-1)
   - Restrict by iOS app (bundle identifier)

3. **Monitor usage**
   - Set up billing alerts in Google Cloud Console
   - Monitor API usage regularly
   - Google Maps provides $200 free credit per month

4. **For production:**
   - Use separate API keys for development and production
   - Enable only the APIs you need
   - Set up proper application restrictions

## Cost Estimation

Google Maps Platform pricing (as of 2024):
- **Maps JavaScript API:** $7 per 1,000 loads
- **Maps SDK for Android/iOS:** $7 per 1,000 loads
- **Free tier:** $200 credit per month (~28,500 map loads)

For the Smart Bins project with 10 bins and moderate usage, you should stay within the free tier.

## Resources

- [Google Maps Platform Documentation](https://developers.google.com/maps/documentation)
- [Flutter Google Maps Plugin](https://pub.dev/packages/google_maps_flutter)
- [Google Cloud Console](https://console.cloud.google.com/)
- [API Key Best Practices](https://developers.google.com/maps/api-security-best-practices)

## Next Steps

After configuring Google Maps:
1. ✅ Test the map on all platforms
2. ✅ Verify bin markers are showing correctly
3. ✅ Test bottom sheet interactions
4. ✅ Move to Task 3: Implement chatbot system
