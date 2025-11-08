    # Requirements Document

    ## Introduction

    A comprehensive smart waste management system consisting of a Flutter mobile application and ESP32-CAM IoT devices. The system provides real-time monitoring of dual-compartment smart trash bins (recyclable and organic waste) in Thu Dau Mot city, with AI-powered waste classification, automated lid control, and intelligent collection route optimization through Firebase integration.

    ## Glossary

    - **Smart_Trash_Bin_App**: The Flutter mobile application system for waste management operators
    - **Smart_Bin_Device**: ESP32-CAM IoT device with sensors and actuators installed in trash bins
    - **Dual_Compartment_Bin**: A smart waste container with separate sections for recyclable and organic waste
    - **Fill_Level**: The percentage of capacity occupied in each compartment (0-100%)
    - **Firebase_Database**: The real-time database service storing bin data and alerts
    - **Firebase_Storage**: Cloud storage service for captured images from ESP32-CAM devices
    - **Collection_Threshold**: The 80% fill level that triggers collection recommendations and alerts
    - **Chatbot_System**: The AI assistant that analyzes bin data and provides collection suggestions
    - **Bottom_Sheet**: A modal UI component that slides up from the bottom of the screen
    - **Map_Marker**: A visual indicator on the map representing a trash bin location with color-coded status
    - **Edge_Impulse_Model**: AI classification model for waste type detection (plastic, metal, organic)
    - **Servo_Controller**: Motor system that opens appropriate compartment lid based on waste classification
    - **Ultrasonic_Sensor**: HC-SR04 sensor measuring fill levels in each compartment
    - **PIR_Sensor**: Motion detection sensor that triggers waste classification process
    - **ESP32_CAM**: AI Thinker model microcontroller with camera for image capture and processing

    ## Requirements

    ### Requirement 1

    **User Story:** As a waste management operator, I want to view all smart dual-compartment trash bins on a map of Thu Dau Mot city, so that I can see their locations and current status at a glance.

    #### Acceptance Criteria

    1. THE Smart_Trash_Bin_App SHALL display a Google Map centered on Thu Dau Mot city coordinates (10.9801, 106.6509)
    2. THE Smart_Trash_Bin_App SHALL show Map_Marker for each Dual_Compartment_Bin at their respective coordinates
    3. THE Smart_Trash_Bin_App SHALL retrieve bin locations and data from Firebase_Database in real-time
    4. THE Smart_Trash_Bin_App SHALL color-code Map_Marker based on highest Fill_Level: green (<50%), yellow (50-80%), red (>80%)
    5. THE Smart_Trash_Bin_App SHALL generate 10 random bin coordinates within a fixed radius of Thu Dau Mot city center

    ### Requirement 2

    **User Story:** As a waste management operator, I want to see real-time fill levels for both recyclable and organic compartments, so that I can monitor capacity and plan collections efficiently.

    #### Acceptance Criteria

    1. THE Smart_Trash_Bin_App SHALL connect to Firebase_Database for real-time data synchronization
    2. WHEN Fill_Level data changes in Firebase_Database, THE Smart_Trash_Bin_App SHALL update the corresponding Map_Marker immediately
    3. THE Smart_Trash_Bin_App SHALL display separate Fill_Level percentages for recyclable and organic compartments (0-100%)
    4. THE Smart_Trash_Bin_App SHALL store Fill_Level data with timestamp and last detected waste type
    5. THE Smart_Trash_Bin_App SHALL maintain persistent connection to Firebase_Database for live updates

    ### Requirement 3

    **User Story:** As a waste management operator, I want to tap on a bin marker to see detailed compartment information, so that I can get specific data about both recyclable and organic fill levels.

    #### Acceptance Criteria

    1. WHEN a user taps on a Map_Marker, THE Smart_Trash_Bin_App SHALL display a Bottom_Sheet
    2. THE Smart_Trash_Bin_App SHALL show the bin name, recyclable Fill_Level, and organic Fill_Level in the Bottom_Sheet
    3. THE Smart_Trash_Bin_App SHALL display the last detected waste type and timestamp in the Bottom_Sheet
    4. THE Smart_Trash_Bin_App SHALL show the captured image URL from the Smart_Bin_Device if available
    5. THE Smart_Trash_Bin_App SHALL allow users to dismiss the Bottom_Sheet by tapping outside or swiping down

    ### Requirement 4

    **User Story:** As a waste management operator, I want a chatbot to analyze bin data and suggest which bins to collect first, so that I can optimize my collection routes based on urgency and fill levels.

    #### Acceptance Criteria

    1. THE Smart_Trash_Bin_App SHALL include a Chatbot_System accessible through bottom navigation
    2. WHEN any compartment Fill_Level exceeds Collection_Threshold, THE Chatbot_System SHALL identify those bins as priority targets
    3. THE Chatbot_System SHALL analyze Firebase_Database data and provide intelligent collection suggestions
    4. THE Smart_Trash_Bin_App SHALL allow users to interact with the Chatbot_System through text input and chat bubbles
    5. THE Chatbot_System SHALL respond with actionable recommendations: "Schedule collection now" when >3 bins above 80%, "No collection needed" when all below 50%

    ### Requirement 5

    **User Story:** As a waste management operator, I want the app to have a modern interface with multiple screens, so that I can efficiently navigate between map view, chatbot, and settings.

    #### Acceptance Criteria

    1. THE Smart_Trash_Bin_App SHALL implement bottom navigation with 3 tabs: Map, Chatbot, Settings
    2. THE Smart_Trash_Bin_App SHALL use Material 3 design system with smooth animations
    3. THE Smart_Trash_Bin_App SHALL run on Android and iOS devices with responsive performance
    4. THE Smart_Trash_Bin_App SHALL handle network connectivity issues gracefully with appropriate error messages
    5. THE Smart_Trash_Bin_App SHALL provide loading states during data retrieval and Firebase operations

    ### Requirement 6

    **User Story:** As a smart bin IoT device, I want to connect to WiFi and Firebase to report sensor data, so that the mobile app can display real-time bin status.

    #### Acceptance Criteria

    1. THE Smart_Bin_Device SHALL connect to WiFi network and establish connection to Firebase_Database
    2. THE Smart_Bin_Device SHALL use two Ultrasonic_Sensor to measure Fill_Level for recyclable and organic compartments
    3. THE Smart_Bin_Device SHALL send JSON data to Firebase_Database every 10 seconds with bin_id, organic_level, recycle_level, last_update, image_url
    4. THE Smart_Bin_Device SHALL use non-blocking code with millis() timing instead of delay() functions
    5. THE Smart_Bin_Device SHALL optimize memory usage with PSRAM and compress images before upload to Firebase_Storage

    ### Requirement 7

    **User Story:** As a smart bin IoT device, I want to detect waste and automatically open the correct compartment lid, so that users can dispose of waste in the appropriate section.

    #### Acceptance Criteria

    1. WHEN PIR_Sensor detects movement, THE Smart_Bin_Device SHALL power on LED flash and capture an image
    2. THE Smart_Bin_Device SHALL classify the captured image using Edge_Impulse_Model for waste type detection
    3. IF classification result is "plastic" or "metal", THE Smart_Bin_Device SHALL move Servo_Controller A to 45 degrees for recyclable compartment
    4. IF classification result is "organic", THE Smart_Bin_Device SHALL move Servo_Controller B to 135 degrees for organic compartment
    5. THE Smart_Bin_Device SHALL send updated data to Firebase_Database including last_detected waste type and servo_action

    ### Requirement 8

    **User Story:** As a smart bin IoT device, I want to capture and upload images of detected waste, so that the system can maintain visual records and improve classification accuracy.

    #### Acceptance Criteria

    1. THE Smart_Bin_Device SHALL capture images using ESP32_CAM when motion is detected
    2. THE Smart_Bin_Device SHALL upload compressed images to Firebase_Storage with unique filenames
    3. THE Smart_Bin_Device SHALL include image_url in the JSON data sent to Firebase_Database
    4. THE Smart_Bin_Device SHALL handle image upload failures gracefully with retry mechanisms
    5. THE Smart_Bin_Device SHALL optimize image quality and file size for efficient storage and transmission

    ### Requirement 9

    **User Story:** As a waste management system, I want to generate alerts when bins are full, so that collection teams can be notified immediately.

    #### Acceptance Criteria

    1. WHEN any compartment Fill_Level exceeds Collection_Threshold, THE Smart_Bin_Device SHALL send alert data to Firebase_Database
    2. THE Smart_Bin_Device SHALL create alert nodes in Firebase_Database format: "alerts/bin_id": "Full"
    3. THE Smart_Trash_Bin_App SHALL read alert data and update Map_Marker colors accordingly
    4. THE Chatbot_System SHALL incorporate alert data into collection route suggestions
    5. THE Smart_Bin_Device SHALL update alert status when Fill_Level drops below Collection_Threshold