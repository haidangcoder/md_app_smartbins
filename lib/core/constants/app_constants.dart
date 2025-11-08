// App-wide constants
class AppConstants {
  // Thu Dau Mot city coordinates
  static const double thuDauMotLat = 10.9801;
  static const double thuDauMotLng = 106.6509;
  
  // Bin configuration
  static const int numberOfBins = 10;
  static const double binRadiusKm = 2.0;
  
  // Fill level thresholds
  static const double normalThreshold = 50.0;
  static const double warningThreshold = 80.0;
  static const double collectionThreshold = 80.0;
  
  // Firebase paths
  static const String binsPath = 'bins';
  static const String alertsPath = 'alerts';
  
  // Update intervals
  static const int sensorUpdateIntervalSeconds = 10;
}
