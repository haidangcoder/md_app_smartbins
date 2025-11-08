import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/location_utils.dart';
import '../models/dual_compartment_bin.dart';

class BinDataGenerator {
  /// Generate random bin data for Thu Dau Mot city
  static List<DualCompartmentBin> generateBins({
    int count = AppConstants.numberOfBins,
  }) {
    // Generate random locations
    final locations = LocationUtils.generateRandomLocations(
      centerLat: AppConstants.thuDauMotLat,
      centerLng: AppConstants.thuDauMotLng,
      count: count,
      radiusKm: AppConstants.binRadiusKm,
    );

    // Create bins with random data
    final bins = <DualCompartmentBin>[];
    
    for (int i = 0; i < count; i++) {
      final binId = 'bin_${(i + 1).toString().padLeft(2, '0')}';
      
      bins.add(DualCompartmentBin(
        id: binId,
        name: 'Bin ${i + 1}',
        location: locations[i],
        organicLevel: 0.0,
        recycleLevel: 0.0,
        lastDetected: null,
        servoAction: null,
        imageUrl: null,
        lastUpdate: DateTime.now(),
      ));
    }

    return bins;
  }

  /// Generate bins with specific names for Thu Dau Mot locations
  static List<DualCompartmentBin> generateNamedBins() {
    final locations = LocationUtils.generateRandomLocations(
      centerLat: AppConstants.thuDauMotLat,
      centerLng: AppConstants.thuDauMotLng,
      count: 10,
      radiusKm: AppConstants.binRadiusKm,
    );

    final names = [
      'City Center',
      'Market Area',
      'Park Entrance',
      'Bus Station',
      'Shopping District',
      'Residential Zone A',
      'Residential Zone B',
      'School Area',
      'Hospital',
      'Sports Complex',
    ];

    final bins = <DualCompartmentBin>[];
    
    for (int i = 0; i < 10; i++) {
      final binId = 'bin_${(i + 1).toString().padLeft(2, '0')}';
      
      bins.add(DualCompartmentBin(
        id: binId,
        name: names[i],
        location: locations[i],
        organicLevel: 0.0,
        recycleLevel: 0.0,
        lastDetected: null,
        servoAction: null,
        imageUrl: null,
        lastUpdate: DateTime.now(),
      ));
    }

    return bins;
  }

  /// Generate a single bin at Thu Dau Mot center
  static DualCompartmentBin generateCenterBin() {
    return DualCompartmentBin(
      id: 'bin_01',
      name: 'City Center',
      location: const LatLng(
        AppConstants.thuDauMotLat,
        AppConstants.thuDauMotLng,
      ),
      organicLevel: 0.0,
      recycleLevel: 0.0,
      lastDetected: null,
      servoAction: null,
      imageUrl: null,
      lastUpdate: DateTime.now(),
    );
  }
}
