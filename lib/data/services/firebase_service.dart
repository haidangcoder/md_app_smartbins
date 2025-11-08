import 'dart:async';
import 'dart:developer' as developer;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/dual_compartment_bin.dart';
import '../models/bin_alert.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  DatabaseReference? _database;
  FirebaseStorage? _storage;

  // Database paths
  static const String _binsPath = 'bins';
  static const String _alertsPath = 'alerts';

  /// Check if Firebase is initialized
  bool get isInitialized {
    try {
      Firebase.app();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get reference to bins collection
  DatabaseReference? get binsRef {
    if (!isInitialized) return null;
    _database ??= FirebaseDatabase.instance.ref();
    return _database!.child(_binsPath);
  }

  /// Get reference to alerts collection
  DatabaseReference? get alertsRef {
    if (!isInitialized) return null;
    _database ??= FirebaseDatabase.instance.ref();
    return _database!.child(_alertsPath);
  }

  /// Get Firebase Storage instance
  FirebaseStorage? get storage {
    if (!isInitialized) return null;
    _storage ??= FirebaseStorage.instance;
    return _storage;
  }

  /// Stream of all bins with real-time updates
  Stream<List<DualCompartmentBin>> getBinsStream() {
    if (!isInitialized || binsRef == null) {
      developer.log('Firebase not initialized, returning empty stream', name: 'FirebaseService');
      return Stream.value([]);
    }
    
    return binsRef!.onValue.map((event) {
      final bins = <DualCompartmentBin>[];
      
      if (event.snapshot.value != null) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        
        data.forEach((key, value) {
          if (value is Map) {
            try {
              bins.add(DualCompartmentBin.fromJson(key.toString(), value));
            } catch (e) {
              developer.log('Error parsing bin $key: $e', name: 'FirebaseService');
            }
          }
        });
      }
      
      return bins;
    });
  }

  /// Get a single bin by ID
  Future<DualCompartmentBin?> getBin(String binId) async {
    if (!isInitialized || binsRef == null) {
      developer.log('Firebase not initialized', name: 'FirebaseService');
      return null;
    }
    
    try {
      final snapshot = await binsRef!.child(binId).get();
      
      if (snapshot.exists && snapshot.value != null) {
        return DualCompartmentBin.fromJson(
          binId,
          snapshot.value as Map<dynamic, dynamic>,
        );
      }
    } catch (e) {
      developer.log('Error getting bin $binId: $e', name: 'FirebaseService');
    }
    
    return null;
  }

  /// Stream of a single bin with real-time updates
  Stream<DualCompartmentBin?> getBinStream(String binId) {
    if (!isInitialized || binsRef == null) {
      return Stream.value(null);
    }
    
    return binsRef!.child(binId).onValue.map((event) {
      if (event.snapshot.value != null) {
        try {
          return DualCompartmentBin.fromJson(
            binId,
            event.snapshot.value as Map<dynamic, dynamic>,
          );
        } catch (e) {
          developer.log('Error parsing bin $binId: $e', name: 'FirebaseService');
        }
      }
      return null;
    });
  }

  /// Update bin data
  Future<void> updateBin(String binId, Map<String, dynamic> data) async {
    if (!isInitialized || binsRef == null) {
      throw Exception('Firebase not initialized');
    }
    
    try {
      await binsRef!.child(binId).update(data);
    } catch (e) {
      developer.log('Error updating bin $binId: $e', name: 'FirebaseService');
      rethrow;
    }
  }

  /// Create or update a bin
  Future<void> setBin(DualCompartmentBin bin) async {
    if (!isInitialized || binsRef == null) {
      throw Exception('Firebase not initialized');
    }
    
    try {
      await binsRef!.child(bin.id).set(bin.toJson());
    } catch (e) {
      developer.log('Error setting bin ${bin.id}: $e', name: 'FirebaseService');
      rethrow;
    }
  }

  /// Stream of all alerts with real-time updates
  Stream<List<BinAlert>> getAlertsStream() {
    if (!isInitialized || alertsRef == null) {
      return Stream.value([]);
    }
    
    return alertsRef!.onValue.map((event) {
      final alerts = <BinAlert>[];
      
      if (event.snapshot.value != null) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        
        data.forEach((key, value) {
          try {
            alerts.add(BinAlert.fromJson(key.toString(), value));
          } catch (e) {
            developer.log('Error parsing alert $key: $e', name: 'FirebaseService');
          }
        });
      }
      
      return alerts;
    });
  }

  /// Get alerts for a specific bin
  Future<BinAlert?> getAlert(String binId) async {
    if (!isInitialized || alertsRef == null) {
      return null;
    }
    
    try {
      final snapshot = await alertsRef!.child(binId).get();
      
      if (snapshot.exists && snapshot.value != null) {
        return BinAlert.fromJson(binId, snapshot.value);
      }
    } catch (e) {
      developer.log('Error getting alert for bin $binId: $e', name: 'FirebaseService');
    }
    
    return null;
  }

  /// Set an alert for a bin
  Future<void> setAlert(BinAlert alert) async {
    if (!isInitialized || alertsRef == null) {
      throw Exception('Firebase not initialized');
    }
    
    try {
      await alertsRef!.child(alert.binId).set(alert.toSimpleJson());
    } catch (e) {
      developer.log('Error setting alert for bin ${alert.binId}: $e', name: 'FirebaseService');
      rethrow;
    }
  }

  /// Remove an alert for a bin
  Future<void> removeAlert(String binId) async {
    if (!isInitialized || alertsRef == null) {
      throw Exception('Firebase not initialized');
    }
    
    try {
      await alertsRef!.child(binId).remove();
    } catch (e) {
      developer.log('Error removing alert for bin $binId: $e', name: 'FirebaseService');
      rethrow;
    }
  }

  /// Get image download URL from Firebase Storage
  Future<String?> getImageUrl(String imagePath) async {
    if (!isInitialized || storage == null) {
      return null;
    }
    
    try {
      final ref = storage!.ref(imagePath);
      return await ref.getDownloadURL();
    } catch (e) {
      developer.log('Error getting image URL for $imagePath: $e', name: 'FirebaseService');
      return null;
    }
  }

  /// Check if Firebase is connected
  Future<bool> isConnected() async {
    if (!isInitialized) {
      return false;
    }
    
    try {
      _database ??= FirebaseDatabase.instance.ref();
      final snapshot = await _database!.child('.info/connected').get();
      return snapshot.value == true;
    } catch (e) {
      developer.log('Error checking connection: $e', name: 'FirebaseService');
      return false;
    }
  }

  /// Initialize sample data (for testing)
  Future<void> initializeSampleData(List<DualCompartmentBin> bins) async {
    if (!isInitialized) {
      throw Exception('Firebase not initialized. Please configure Firebase first.');
    }
    
    try {
      for (final bin in bins) {
        await setBin(bin);
      }
      developer.log('Sample data initialized: ${bins.length} bins', name: 'FirebaseService');
    } catch (e) {
      developer.log('Error initializing sample data: $e', name: 'FirebaseService');
      rethrow;
    }
  }
}

// import 'dart:async';
// import 'package:flutter/foundation.dart' show kIsWeb;
// import 'package:firebase_database/firebase_database.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import '../models/dual_compartment_bin.dart';
// import '../models/bin_alert.dart';
// import 'bin_data_generator.dart';

// class FirebaseService {
//   static final FirebaseService _instance = FirebaseService._internal();
//   factory FirebaseService() => _instance;
//   FirebaseService._internal();

//   final DatabaseReference? _database =
//       kIsWeb ? null : FirebaseDatabase.instance.ref();
//   final FirebaseStorage? _storage =
//       kIsWeb ? null : FirebaseStorage.instance;

//   static const String _binsPath = 'bins';
//   static const String _alertsPath = 'alerts';

//   DatabaseReference? get binsRef => _database?.child(_binsPath);
//   DatabaseReference? get alertsRef => _database?.child(_alertsPath);

//   /// Stream of all bins with real-time updates
//   Stream<List<DualCompartmentBin>> getBinsStream() {
//     if (kIsWeb) {
//       print('⚠️ Firebase disabled on web. Using local sample data.');
//       final bins = BinDataGenerator.generateBins();
//       return Stream.value(bins);
//     }

//     try {
//       return binsRef!.onValue.map((event) {
//         final bins = <DualCompartmentBin>[];
//         if (event.snapshot.value != null) {
//           final data = event.snapshot.value as Map<dynamic, dynamic>;
//           data.forEach((key, value) {
//             if (value is Map) {
//               try {
//                 bins.add(DualCompartmentBin.fromJson(key.toString(), value));
//               } catch (e) {
//                 print('Error parsing bin $key: $e');
//               }
//             }
//           });
//         }
//         return bins;
//       });
//     } catch (e) {
//       print('Error connecting to Firebase: $e');
//       return Stream.value(BinDataGenerator.generateBins());
//     }
//   }

//   /// Stream of all alerts
//   Stream<List<BinAlert>> getAlertsStream() {
//     if (kIsWeb) {
//       print('⚠️ Firebase disabled on web. Using empty alert list.');
//       return Stream.value([]);
//     }

//     try {
//       return alertsRef!.onValue.map((event) {
//         final alerts = <BinAlert>[];
//         if (event.snapshot.value != null) {
//           final data = event.snapshot.value as Map<dynamic, dynamic>;
//           data.forEach((key, value) {
//             try {
//               alerts.add(BinAlert.fromJson(key.toString(), value));
//             } catch (e) {
//               print('Error parsing alert $key: $e');
//             }
//           });
//         }
//         return alerts;
//       });
//     } catch (e) {
//       print('Error fetching alerts: $e');
//       return Stream.value([]);
//     }
//   }

//   /// Get a single bin by ID
//   Future<DualCompartmentBin?> getBin(String binId) async {
//     if (kIsWeb) {
//       print('⚠️ getBin() unavailable on web, returning null.');
//       return null;
//     }

//     try {
//       final snapshot = await binsRef!.child(binId).get();
//       if (snapshot.exists && snapshot.value != null) {
//         return DualCompartmentBin.fromJson(
//             binId, snapshot.value as Map<dynamic, dynamic>);
//       }
//     } catch (e) {
//       print('Error getting bin $binId: $e');
//     }
//     return null;
//   }

//   /// Set or update a bin
//   Future<void> setBin(DualCompartmentBin bin) async {
//     if (kIsWeb) {
//       print('⚠️ setBin() skipped on web.');
//       return;
//     }

//     try {
//       await binsRef!.child(bin.id).set(bin.toJson());
//     } catch (e) {
//       print('Error setting bin ${bin.id}: $e');
//     }
//   }

//   /// Get image URL from Firebase Storage
//   Future<String?> getImageUrl(String imagePath) async {
//     if (kIsWeb) {
//       print('⚠️ Firebase Storage not supported on web. Skipped getImageUrl().');
//       return null;
//     }

//     try {
//       final ref = _storage!.ref(imagePath);
//       return await ref.getDownloadURL();
//     } catch (e) {
//       print('Error getting image URL for $imagePath: $e');
//       return null;
//     }
//   }

//   /// Set an alert for a bin
//   Future<void> setAlert(BinAlert alert) async {
//     if (kIsWeb) {
//       print('⚠️ setAlert() skipped on web.');
//       return;
//     }

//     try {
//       await alertsRef!.child(alert.binId).set(alert.toSimpleJson());
//     } catch (e) {
//       print('Error setting alert for bin ${alert.binId}: $e');
//     }
//   }

//   /// Remove alert for a bin
//   Future<void> removeAlert(String binId) async {
//     if (kIsWeb) {
//       print('⚠️ removeAlert() skipped on web.');
//       return;
//     }

//     try {
//       await alertsRef!.child(binId).remove();
//     } catch (e) {
//       print('Error removing alert for bin $binId: $e');
//     }
//   }

//   /// Initialize sample data for testing
//   Future<void> initializeSampleData(List<DualCompartmentBin> bins) async {
//     if (kIsWeb) {
//       print('⚠️ initializeSampleData() skipped on web.');
//       return;
//     }

//     try {
//       for (final bin in bins) {
//         await setBin(bin);
//       }
//       print('✅ Sample data initialized: ${bins.length} bins');
//     } catch (e) {
//       print('Error initializing sample data: $e');
//     }
//   }
// }
