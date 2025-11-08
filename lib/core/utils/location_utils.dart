import 'dart:math';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationUtils {
  /// Generate random coordinates within a radius (in km) of a center point
  static List<LatLng> generateRandomLocations({
    required double centerLat,
    required double centerLng,
    required int count,
    required double radiusKm,
  }) {
    final random = Random();
    final locations = <LatLng>[];
    
    for (int i = 0; i < count; i++) {
      // Convert radius from km to degrees (approximate)
      final radiusInDegrees = radiusKm / 111.0;
      
      // Generate random angle and distance
      final angle = random.nextDouble() * 2 * pi;
      final distance = random.nextDouble() * radiusInDegrees;
      
      // Calculate new coordinates
      final lat = centerLat + (distance * cos(angle));
      final lng = centerLng + (distance * sin(angle));
      
      locations.add(LatLng(lat, lng));
    }
    
    return locations;
  }
  
  /// Calculate distance between two coordinates in km
  static double calculateDistance(LatLng point1, LatLng point2) {
    const earthRadiusKm = 6371.0;
    
    final dLat = _degreesToRadians(point2.latitude - point1.latitude);
    final dLng = _degreesToRadians(point2.longitude - point1.longitude);
    
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(point1.latitude)) *
            cos(_degreesToRadians(point2.latitude)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadiusKm * c;
  }
  
  static double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }
}
