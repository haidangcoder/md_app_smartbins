import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'bin_status.dart';

class DualCompartmentBin {
  final String id;
  final String name;
  final LatLng location;
  final double organicLevel;
  final double recycleLevel;
  final String? lastDetected;
  final String? servoAction;
  final String? imageUrl;
  final DateTime? lastUpdate;
  final BinStatus status;

  DualCompartmentBin({
    required this.id,
    required this.name,
    required this.location,
    required this.organicLevel,
    required this.recycleLevel,
    this.lastDetected,
    this.servoAction,
    this.imageUrl,
    this.lastUpdate,
    BinStatus? status,
  }) : status = status ?? BinStatus.fromFillLevels(organicLevel, recycleLevel);

  // Create from Firebase JSON
  factory DualCompartmentBin.fromJson(String id, Map<dynamic, dynamic> json) {
    final lat = (json['lat'] as num?)?.toDouble() ?? 0.0;
    final lng = (json['lng'] as num?)?.toDouble() ?? 0.0;
    final organicLevel = (json['organic_level'] as num?)?.toDouble() ?? 0.0;
    final recycleLevel = (json['recycle_level'] as num?)?.toDouble() ?? 0.0;

    DateTime? lastUpdate;
    if (json['last_update'] != null) {
      try {
        lastUpdate = DateTime.parse(json['last_update'] as String);
      } catch (e) {
        lastUpdate = null;
      }
    }

    return DualCompartmentBin(
      id: id,
      name: json['name'] as String? ?? 'Bin $id',
      location: LatLng(lat, lng),
      organicLevel: organicLevel,
      recycleLevel: recycleLevel,
      lastDetected: json['last_detected'] as String?,
      servoAction: json['servo_action'] as String?,
      imageUrl: json['image_url'] as String?,
      lastUpdate: lastUpdate,
    );
  }

  // Convert to Firebase JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'lat': location.latitude,
      'lng': location.longitude,
      'organic_level': organicLevel,
      'recycle_level': recycleLevel,
      'last_detected': lastDetected,
      'servo_action': servoAction,
      'image_url': imageUrl,
      'last_update': lastUpdate?.toIso8601String(),
    };
  }

  // Get waste type enum
  WasteType get wasteType => WasteType.fromString(lastDetected);

  // Check if bin needs collection
  bool get needsCollection => status == BinStatus.critical;

  // Get the higher fill level
  double get maxFillLevel =>
      organicLevel > recycleLevel ? organicLevel : recycleLevel;

  // Copy with method for updates
  DualCompartmentBin copyWith({
    String? id,
    String? name,
    LatLng? location,
    double? organicLevel,
    double? recycleLevel,
    String? lastDetected,
    String? servoAction,
    String? imageUrl,
    DateTime? lastUpdate,
    BinStatus? status,
  }) {
    return DualCompartmentBin(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      organicLevel: organicLevel ?? this.organicLevel,
      recycleLevel: recycleLevel ?? this.recycleLevel,
      lastDetected: lastDetected ?? this.lastDetected,
      servoAction: servoAction ?? this.servoAction,
      imageUrl: imageUrl ?? this.imageUrl,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return 'DualCompartmentBin(id: $id, name: $name, organic: $organicLevel%, recycle: $recycleLevel%, status: $status)';
  }
}
