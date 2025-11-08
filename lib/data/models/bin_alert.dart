enum AlertType {
  full,
  maintenance,
  offline;

  static AlertType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'full':
        return AlertType.full;
      case 'maintenance':
        return AlertType.maintenance;
      case 'offline':
        return AlertType.offline;
      default:
        return AlertType.full;
    }
  }

  String toJson() {
    return name;
  }
}

class BinAlert {
  final String binId;
  final String message;
  final AlertType type;
  final DateTime timestamp;

  BinAlert({
    required this.binId,
    required this.message,
    required this.type,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  // Create from Firebase JSON
  factory BinAlert.fromJson(String binId, dynamic value) {
    // Firebase stores alerts as simple strings like "Full"
    // or as objects with more details
    if (value is String) {
      return BinAlert(
        binId: binId,
        message: value,
        type: AlertType.fromString(value),
      );
    } else if (value is Map) {
      return BinAlert(
        binId: binId,
        message: value['message'] as String? ?? 'Alert',
        type: AlertType.fromString(value['type'] as String? ?? 'full'),
        timestamp: value['timestamp'] != null
            ? DateTime.parse(value['timestamp'] as String)
            : DateTime.now(),
      );
    }
    
    return BinAlert(
      binId: binId,
      message: 'Unknown alert',
      type: AlertType.full,
    );
  }

  // Convert to Firebase JSON (simple string format)
  String toSimpleJson() {
    return message;
  }

  // Convert to Firebase JSON (detailed format)
  Map<String, dynamic> toDetailedJson() {
    return {
      'message': message,
      'type': type.toJson(),
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // Create a full bin alert
  factory BinAlert.full(String binId) {
    return BinAlert(
      binId: binId,
      message: 'Full',
      type: AlertType.full,
    );
  }

  // Create a maintenance alert
  factory BinAlert.maintenance(String binId, String message) {
    return BinAlert(
      binId: binId,
      message: message,
      type: AlertType.maintenance,
    );
  }

  // Create an offline alert
  factory BinAlert.offline(String binId) {
    return BinAlert(
      binId: binId,
      message: 'Offline',
      type: AlertType.offline,
    );
  }

  @override
  String toString() {
    return 'BinAlert(binId: $binId, type: $type, message: $message)';
  }
}
