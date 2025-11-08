#!/bin/bash

echo "🚀 Setting up Smart Bins Flutter project..."

# Install Flutter dependencies
echo "📦 Installing Flutter dependencies..."
flutter pub get

# Check Flutter setup
echo "🔍 Checking Flutter setup..."
flutter doctor

echo ""
echo "✅ Basic setup complete!"
echo ""
echo "📋 Next steps:"
echo "1. Install Firebase CLI: npm install -g firebase-tools"
echo "2. Install FlutterFire CLI: dart pub global activate flutterfire_cli"
echo "3. Configure Firebase: flutterfire configure"
echo "4. Add Google Maps API key to android/app/src/main/AndroidManifest.xml"
echo "5. Uncomment Firebase initialization in lib/main.dart"
echo ""
echo "📖 See README.md for detailed instructions"
