enum BinStatus {
  normal,    // Both compartments <50%
  warning,   // Any compartment 50-80%
  critical;  // Any compartment >80%

  static BinStatus fromFillLevels(double organicLevel, double recycleLevel) {
    final maxLevel = organicLevel > recycleLevel ? organicLevel : recycleLevel;
    
    if (maxLevel >= 80.0) {
      return BinStatus.critical;
    } else if (maxLevel >= 50.0) {
      return BinStatus.warning;
    } else {
      return BinStatus.normal;
    }
  }
}

enum WasteType {
  plastic,
  metal,
  organic,
  unknown;

  static WasteType fromString(String? value) {
    if (value == null) return WasteType.unknown;
    
    switch (value.toLowerCase()) {
      case 'plastic':
        return WasteType.plastic;
      case 'metal':
        return WasteType.metal;
      case 'organic':
        return WasteType.organic;
      default:
        return WasteType.unknown;
    }
  }

  String toJson() {
    return name;
  }
}
