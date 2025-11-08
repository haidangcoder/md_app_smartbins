# Implementation Plan

- [x] 1. Set up Flutter project structure and Firebase integration
  - Create Flutter project with Material 3 and required dependencies
  - Configure Firebase project with Realtime Database and Storage
  - Set up google_maps_flutter integration with API keys
  - Create project directory structure following Flutter best practices
  - _Requirements: 1.1, 2.1, 5.1_

- [x] 1.1 Configure Firebase services and data models
  - Set up Firebase Realtime Database with dual-compartment bin structure
  - Configure Firebase Storage for ESP32-CAM image uploads
  - Create Dart data models for DualCompartmentBin, ChatMessage, and BinAlert
  - Implement JSON serialization/deserialization for Firebase data
  - _Requirements: 2.1, 2.2, 6.3, 9.2_

- [x] 1.2 Create core Flutter app navigation structure
  - Implement bottom navigation with Map, Chatbot, and Settings tabs
  - Set up Material 3 theme and design system
  - Create placeholder screens for each navigation tab
  - Implement smooth navigation animations and transitions
  - _Requirements: 5.1, 5.2_

- [x] 2. Implement Google Maps integration with dual-compartment bin markers
  - Create map screen centered on Thu Dau Mot coordinates (10.9801, 106.6509)
  - Generate 10 random bin locations within 2km radius of city center
  - Implement color-coded markers: green (<50%), yellow (50-80%), red (>80%)
  - Create custom marker icons for different bin status levels
  - _Requirements: 1.1, 1.2, 1.4, 1.5_

- [ ] 2.1 Implement real-time Firebase data integration for map markers
  - Create Firebase service layer for real-time bin data streaming
  - Implement StreamBuilder for live marker updates
  - Handle Firebase connection states and error scenarios
  - Add offline caching for last known bin data
  - _Requirements: 2.1, 2.2, 2.5, 5.4_

- [ ] 2.2 Create enhanced bottom sheet for dual-compartment bin details
  - Implement bottom sheet UI showing bin name and both fill levels
  - Display last detected waste type and timestamp information
  - Add image display functionality for ESP32-CAM captured photos
  - Implement dismissal handling with tap outside and swipe gestures
  - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

- [ ] 3. Develop intelligent chatbot system with Firebase data analysis
  - Create chat interface with text input and message bubbles
  - Implement rule-based chatbot logic analyzing bin fill levels
  - Add collection priority algorithm for bins >80% threshold
  - Create smart response system: "Schedule collection now" vs "No collection needed"
  - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

- [ ] 3.1 Implement chatbot Firebase data analysis and suggestions
  - Create real-time Firebase data monitoring for chatbot decisions
  - Implement collection route optimization based on bin locations and fill levels
  - Add alert integration for full bin notifications
  - Create conversation history and message persistence
  - _Requirements: 4.2, 4.3, 4.5, 9.3, 9.4_

- [ ]* 3.2 Add optional external AI integration for advanced chatbot features
  - Integrate Gemini API or OpenAI API for enhanced chatbot responses
  - Implement natural language processing for user queries
  - Add advanced route optimization with traffic and distance considerations
  - Create fallback to rule-based system when external APIs are unavailable
  - _Requirements: 4.3, 4.5_

- [ ] 4. Create ESP32-CAM IoT device firmware with sensor integration
  - Set up ESP32-CAM project with required libraries and Edge Impulse integration
  - Implement WiFi connection management with auto-reconnection logic
  - Create Firebase Realtime Database and Storage integration
  - Set up non-blocking code architecture using millis() timing
  - _Requirements: 6.1, 6.4, 6.5_

- [ ] 4.1 Implement dual ultrasonic sensor system for fill level monitoring
  - Configure 2x HC-SR04 sensors for recyclable and organic compartments
  - Create fill level calculation algorithms (0-100% based on bin height)
  - Implement sensor calibration and noise filtering
  - Add periodic sensor reading every 10 seconds with Firebase updates
  - _Requirements: 6.2, 6.3, 6.5_

- [ ] 4.2 Develop motion detection and image capture system
  - Configure PIR motion sensor for user approach detection
  - Implement LED flash control for optimal image capture lighting
  - Create image capture functionality using ESP32-CAM module
  - Add image compression and optimization for Firebase Storage upload
  - _Requirements: 7.1, 8.1, 8.3, 8.4_

- [ ] 4.3 Integrate Edge Impulse AI model for waste classification
  - Include smart_bins_inferencing.h for local waste type detection
  - Implement image preprocessing for Edge Impulse model input
  - Create classification pipeline for plastic, metal, and organic waste detection
  - Add confidence scoring and fallback handling for low-confidence results
  - _Requirements: 7.2, 8.5_

- [ ] 4.4 Implement servo motor control system for automated lid operation
  - Configure 2x MG996R servo motors for recyclable and organic compartments
  - Create servo control logic: plastic/metal → Servo A (45°), organic → Servo B (135°)
  - Implement position feedback and error handling for servo operations
  - Add safety mechanisms to prevent mechanical damage
  - _Requirements: 7.3, 7.4, 7.5_

- [ ] 4.5 Create Firebase data transmission and alert system
  - Implement JSON data structure for bin status updates to Firebase
  - Create image upload functionality to Firebase Storage with unique filenames
  - Add alert generation when fill levels exceed 80% threshold
  - Implement retry mechanisms for failed Firebase operations
  - _Requirements: 6.3, 7.5, 8.2, 9.1, 9.2_

- [ ] 5. Integrate ESP32-CAM data with Flutter app real-time updates
  - Test end-to-end data flow from ESP32-CAM sensors to Flutter app
  - Verify real-time marker color updates based on ESP32-CAM fill level data
  - Implement image display in bottom sheet from Firebase Storage URLs
  - Test alert system integration between ESP32-CAM and chatbot suggestions
  - _Requirements: 2.2, 3.3, 9.3, 9.4_

- [ ] 5.1 Optimize system performance and add error handling
  - Implement comprehensive error handling for network failures and device issues
  - Add offline mode support for Flutter app with cached data
  - Optimize ESP32-CAM memory usage and power consumption
  - Create system monitoring and logging for debugging and maintenance
  - _Requirements: 5.3, 5.4, 5.5_

- [ ]* 5.2 Create comprehensive testing suite for both Flutter app and ESP32-CAM
  - Write unit tests for Flutter data models and Firebase services
  - Create widget tests for map interactions and chatbot interface
  - Develop ESP32-CAM hardware testing procedures for sensors and actuators
  - Implement integration tests for end-to-end system functionality
  - _Requirements: All requirements validation_

- [ ]* 5.3 Add advanced features and system optimizations
  - Implement marker clustering for improved map performance with many bins
  - Add user authentication and role-based access control
  - Create admin dashboard for system monitoring and configuration
  - Implement advanced analytics and reporting features
  - _Requirements: 5.3, 5.5_ 