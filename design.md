# Design Document

## Overview

The Smart Waste Collection System is a comprehensive IoT solution consisting of ESP32-CAM smart bin devices and a Flutter mobile application. The system provides real-time monitoring of dual-compartment waste containers with AI-powered waste classification, automated lid control, image capture, and intelligent collection route optimization through Firebase integration.

## Architecture

### High-Level System Architecture

```mermaid
graph TB
    subgraph "IoT Layer"
        A[ESP32-CAM Device] --> B[PIR Motion Sensor]
        A --> C[2x HC-SR04 Ultrasonic]
        A --> D[2x MG996R Servo Motors]
        A --> E[Camera Module]
        A --> F[Edge Impulse AI Model]
    end
    
    subgraph "Cloud Layer"
        G[Firebase Realtime Database]
        H[Firebase Storage]
        I[Firebase Authentication]
    end
    
    subgraph "Mobile App Layer"
        J[Flutter App] --> K[Google Maps]
        J --> L[Bottom Navigation]
        J --> M[Chatbot Interface]
        J --> N[Settings Screen]
    end
    
    A --> G
    A --> H
    J --> G
    J --> H
    K --> O[Map Markers]
    O --> P[Bottom Sheet]
```

### System Components

- **IoT Hardware Layer**: ESP32-CAM devices with sensors and actuators
- **Edge AI Layer**: Local waste classification using Edge Impulse models
- **Cloud Data Layer**: Firebase services for real-time data and storage
- **Mobile Presentation Layer**: Flutter app with maps, chat, and settings
- **Business Logic Layer**: Collection algorithms and data processing

## Components and Interfaces

### ESP32-CAM IoT Device Components

#### 1. Motion Detection System
- **Purpose**: Detect user approach and trigger waste classification
- **Components**: PIR motion sensor, LED flash control
- **Key Features**:
  - Motion detection with configurable sensitivity
  - LED flash activation for image capture
  - Power management for battery optimization

#### 2. Waste Classification System
- **Purpose**: AI-powered waste type identification using Edge Impulse
- **Components**: ESP32-CAM camera, Edge Impulse model integration
- **Key Features**:
  - Local image processing and classification
  - Support for plastic, metal, and organic waste detection
  - Confidence scoring for classification results
  - Fallback handling for unrecognized items

#### 3. Dual Compartment Control System
- **Purpose**: Automated lid control based on waste classification
- **Components**: 2x MG996R servo motors, mechanical lid mechanisms
- **Key Features**:
  - Servo A (45°): Recyclable compartment (plastic/metal)
  - Servo B (135°): Organic compartment
  - Position feedback and error handling
  - Safety mechanisms to prevent damage

#### 4. Fill Level Monitoring System
- **Purpose**: Real-time capacity measurement for both compartments
- **Components**: 2x HC-SR04 ultrasonic sensors
- **Key Features**:
  - Separate monitoring for recyclable and organic compartments
  - Percentage calculation (0-100%)
  - Calibration for different bin sizes
  - Noise filtering and accuracy optimization

#### 5. Communication System
- **Purpose**: WiFi connectivity and Firebase integration
- **Key Features**:
  - WiFi connection management with reconnection logic
  - Firebase Realtime Database integration
  - Firebase Storage for image uploads
  - Non-blocking communication using millis() timing
  - Data compression and optimization

### Flutter Mobile App Components

#### 1. Map Screen Component
- **Purpose**: Main screen displaying Google Map with dual-compartment bin markers
- **Key Features**:
  - Google Maps integration centered on Thu Dau Mot (10.9801, 106.6509)
  - Color-coded markers: green (<50%), yellow (50-80%), red (>80%)
  - Real-time marker updates from Firebase
  - 10 randomly generated bin locations within city radius
  - Tap handling for detailed bin information

#### 2. Bottom Navigation Component
- **Purpose**: Material 3 navigation between main app sections
- **Key Features**:
  - Map tab (primary screen)
  - Chatbot tab (AI assistant)
  - Settings tab (configuration)
  - Smooth animations and transitions

#### 3. Enhanced Bottom Sheet Component
- **Purpose**: Detailed dual-compartment bin information display
- **Key Features**:
  - Bin name and location details
  - Separate fill levels for recyclable and organic compartments
  - Last detected waste type and timestamp
  - Captured image display from ESP32-CAM
  - Dismissal handling and animations

#### 4. Intelligent Chatbot Component
- **Purpose**: AI-powered collection route optimization and suggestions
- **Key Features**:
  - Chat bubble interface with text input
  - Real-time Firebase data analysis
  - Collection priority algorithms (>80% threshold logic)
  - Smart responses: "Schedule collection now" vs "No collection needed"
  - Optional integration with Gemini/OpenAI APIs for advanced suggestions

#### 5. Firebase Service Layer
- **Purpose**: Real-time data synchronization and image management
- **Key Features**:
  - Real-time database listeners for bin data updates
  - Image URL handling from Firebase Storage
  - Alert system integration for full bins
  - Offline caching and sync capabilities

### Data Models

#### Firebase Database Structure
```json
{
  "bins": {
    "bin_01": {
      "name": "Bin 1",
      "lat": 10.9801,
      "lng": 106.6509,
      "organic_level": 74,
      "recycle_level": 58,
      "last_detected": "plastic",
      "servo_action": "moved_left",
      "image_url": "https://firebasestorage.googleapis.com/...",
      "last_update": "2025-11-05T20:00:00",
      "timestamp": "2025-11-05T20:00:00"
    }
  },
  "alerts": {
    "bin_01": "Full",
    "bin_03": "Full"
  }
}
```

#### Flutter Data Models

##### DualCompartmentBin Model
```dart
class DualCompartmentBin {
  final String id;
  final String name;
  final LatLng location;
  final double organicLevel;    // 0.0 to 100.0
  final double recycleLevel;    // 0.0 to 100.0
  final String? lastDetected;   // "plastic", "metal", "organic"
  final String? servoAction;    // "moved_left", "moved_right"
  final String? imageUrl;
  final DateTime lastUpdate;
  final BinStatus status;
}

enum BinStatus {
  normal,    // Both compartments <50%
  warning,   // Any compartment 50-80%
  critical   // Any compartment >80%
}

enum WasteType {
  plastic,
  metal,
  organic,
  unknown
}
```

##### ChatMessage Model
```dart
class ChatMessage {
  final String id;
  final String text;
  final MessageType type;
  final DateTime timestamp;
  final List<String>? suggestedBins; // For collection suggestions
}

enum MessageType {
  user,
  bot,
  system
}
```

##### Alert Model
```dart
class BinAlert {
  final String binId;
  final String message;
  final AlertType type;
  final DateTime timestamp;
}

enum AlertType {
  full,
  maintenance,
  offline
}
```

#### ESP32-CAM Data Structures

##### Sensor Reading Structure
```cpp
struct SensorData {
  float organicLevel;
  float recycleLevel;
  String lastDetected;
  String servoAction;
  String imageUrl;
  String timestamp;
  bool alertTriggered;
};

struct ClassificationResult {
  String wasteType;      // "plastic", "metal", "organic"
  float confidence;      // 0.0 to 1.0
  bool isValid;
};
```

## Error Handling

### ESP32-CAM Device Error Handling

#### Hardware Failures
- Sensor malfunction detection (ultrasonic sensor timeout)
- Camera module failure handling with retry mechanisms
- Servo motor position feedback and error recovery
- PIR sensor calibration and false positive filtering
- Power management and low battery detection

#### Network and Connectivity
- WiFi connection loss and automatic reconnection
- Firebase connection timeout handling with exponential backoff
- Image upload failure retry with local caching
- Data transmission error recovery
- Offline mode with local data buffering

#### AI Classification Errors
- Edge Impulse model loading failures
- Low confidence classification handling (fallback to manual sorting)
- Image quality validation before classification
- Memory overflow protection during image processing
- Model inference timeout handling

### Flutter App Error Handling

#### Network Connectivity
- Connection state monitoring with visual indicators
- Offline mode with cached data display
- Firebase reconnection logic with user feedback
- Image loading failures with placeholder handling
- Real-time data stream interruption recovery

#### Firebase Integration
- Authentication error handling
- Database permission error management
- Data parsing and validation errors
- Real-time listener connection failures
- Storage access error handling

#### Map Integration
- Google Maps API key validation
- Location permission request handling
- Marker rendering error recovery
- Map loading failure fallbacks
- GPS accuracy and availability checks

#### Data Validation
- Fill level range validation (0-100%)
- Coordinate boundary checking for Thu Dau Mot area
- Timestamp validation and timezone handling
- Image URL validation and accessibility
- Alert data consistency checks

## Testing Strategy

### ESP32-CAM Device Testing

#### Hardware Testing
- Ultrasonic sensor accuracy validation across different fill levels
- Servo motor position accuracy and response time testing
- PIR sensor sensitivity and range testing
- Camera image quality and lighting condition testing
- Power consumption and battery life testing

#### Software Testing
- Edge Impulse model accuracy testing with various waste samples
- WiFi connection stability and reconnection testing
- Firebase data transmission reliability testing
- Image compression and upload performance testing
- Memory usage optimization and leak detection

### Flutter App Testing

#### Unit Testing
- Data model validation and serialization testing
- Firebase service layer mocking and testing
- Chatbot algorithm logic testing
- Fill level calculation and status determination testing
- Alert generation and processing testing

#### Widget Testing
- Map marker rendering and color coding testing
- Bottom sheet display and interaction testing
- Navigation between tabs testing
- Chat interface and message display testing
- Settings screen functionality testing

#### Integration Testing
- End-to-end Firebase real-time data flow testing
- Google Maps integration and marker updates testing
- Image loading and display from Firebase Storage testing
- Offline/online state transition testing
- Cross-platform compatibility testing (Android/iOS)

### System Integration Testing
- ESP32-CAM to Firebase data pipeline testing
- Real-time synchronization between devices and app testing
- Alert system end-to-end functionality testing
- Image capture, upload, and display workflow testing
- Multi-device concurrent operation testing

## Technical Implementation Details

### ESP32-CAM Implementation

#### Hardware Configuration
- ESP32-CAM AI Thinker model with PSRAM enabled
- 2x HC-SR04 ultrasonic sensors (trigger/echo pins)
- 2x MG996R servo motors with PWM control
- PIR motion sensor with digital input
- LED flash control for image capture lighting

#### Software Architecture
- Non-blocking code using millis() timing instead of delay()
- Edge Impulse integration with smart_bins_inferencing.h
- WiFi connection management with auto-reconnection
- Firebase Realtime Database and Storage integration
- Image compression and optimization before upload
- Memory management with PSRAM utilization

#### AI Classification Pipeline
```cpp
// Edge Impulse integration flow
1. Capture image when PIR detects motion
2. Preprocess image for Edge Impulse model
3. Run inference using smart_bins_inferencing.h
4. Parse classification results (plastic/metal/organic)
5. Control appropriate servo based on result
6. Upload image and update Firebase data
```

### Flutter App Implementation

#### Firebase Configuration
- Realtime Database structure: `/bins/{binId}/{organic_level, recycle_level, last_detected, image_url, timestamp}`
- Alert system: `/alerts/{binId}` for full bin notifications
- Storage integration for ESP32-CAM captured images
- Security rules for read-only access from mobile app
- Offline persistence for better user experience

#### Google Maps Integration
- `google_maps_flutter` package with custom marker icons
- Color-coded markers based on highest fill level between compartments
- Thu Dau Mot city center coordinates (10.9801, 106.6509)
- Random bin generation within 2km radius
- Marker clustering for performance optimization

#### State Management
- Provider pattern for state management
- Separate providers for: BinData, ChatBot, Navigation, Settings
- StreamBuilder for real-time Firebase data binding
- Proper disposal of streams and controllers

#### Chatbot Intelligence
- Rule-based system analyzing Firebase data in real-time
- Priority algorithm: bins with any compartment >80% first
- Smart responses based on bin status analysis
- Optional integration with Gemini/OpenAI APIs
- Collection route optimization suggestions

### Performance Optimizations

#### ESP32-CAM Optimizations
- Image compression before Firebase upload
- Efficient memory usage with PSRAM
- Power management for battery-operated deployment
- Sensor reading optimization and noise filtering
- Non-blocking Firebase operations

#### Flutter App Optimizations
- Efficient marker rendering with clustering
- Image caching for Firebase Storage URLs
- Lazy loading of chat history
- Optimized Firebase listeners with proper disposal
- Material 3 animations with performance considerations

## Security Considerations

### ESP32-CAM Security
- Secure WiFi connection with WPA2/WPA3
- Firebase authentication tokens for device access
- Image encryption during transmission
- Secure storage of WiFi credentials
- Device identification and authentication

### Flutter App Security
- Firebase security rules for data access control
- Input validation for all user interactions
- Secure image URL handling and validation
- Network security with HTTPS enforcement
- User data privacy and local storage security

### System-Wide Security
- End-to-end data encryption between devices and Firebase
- Regular security updates for Edge Impulse models
- Access logging and monitoring for suspicious activities
- Secure API key management for external services
- Data retention policies for images and sensor data