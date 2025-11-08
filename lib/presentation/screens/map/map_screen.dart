import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/models.dart';
import '../../../data/services/services.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  
  Set<Marker> _markers = {};
  List<DualCompartmentBin> _bins = [];
  bool _isLoading = true;
  String? _errorMessage;

  static const CameraPosition _thuDauMotCenter = CameraPosition(
    target: LatLng(
      AppConstants.thuDauMotLat,
      AppConstants.thuDauMotLng,
    ),
    zoom: 14.0,
  );

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    // For now, use local sample data since Firebase is not configured
    // TODO: Uncomment Firebase integration after running flutterfire configure
    setState(() {
      _bins = BinDataGenerator.generateNamedBins();
      _updateMarkers();
      _isLoading = false;
      _errorMessage = 'Using local sample data (Firebase not configured yet)';
    });
    
    // Firebase integration code (uncomment after configuration):
    /*
    try {
      // Listen to Firebase data stream
      _firebaseService.getBinsStream().listen(
        (bins) {
          if (mounted) {
            setState(() {
              _bins = bins;
              _updateMarkers();
              _isLoading = false;
              _errorMessage = null;
            });
          }
        },
        onError: (error) {
          if (mounted) {
            setState(() {
              _errorMessage = 'Error loading bins: $error';
              _isLoading = false;
            });
          }
        },
      );
    } catch (e) {
      // Fallback to local data if Firebase fails
      setState(() {
        _bins = BinDataGenerator.generateNamedBins();
        _updateMarkers();
        _isLoading = false;
        _errorMessage = 'Using local data (Firebase error: $e)';
      });
    }
    */
  }

  void _updateMarkers() {
    _markers = _bins.map((bin) {
      return Marker(
        markerId: MarkerId(bin.id),
        position: bin.location,
        icon: _getMarkerIcon(bin.status),
        infoWindow: InfoWindow(
          title: bin.name,
          snippet: 'Organic: ${bin.organicLevel.toInt()}% | Recycle: ${bin.recycleLevel.toInt()}%',
        ),
        onTap: () => _showBinDetails(bin),
      );
    }).toSet();
  }

  BitmapDescriptor _getMarkerIcon(BinStatus status) {
    // Using default markers with different hues
    // In a production app, you would use custom marker images
    switch (status) {
      case BinStatus.normal:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      case BinStatus.warning:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow);
      case BinStatus.critical:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
    }
  }

  void _showBinDetails(DualCompartmentBin bin) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildBinDetailsSheet(bin),
    );
  }

  Widget _buildBinDetailsSheet(DualCompartmentBin bin) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                
                // Bin name and status
                Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      size: 32,
                      color: _getStatusColor(bin.status),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bin.name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Text(
                            _getStatusText(bin.status),
                            style: TextStyle(
                              color: _getStatusColor(bin.status),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Organic compartment
                _buildCompartmentCard(
                  'Organic Waste',
                  bin.organicLevel,
                  Icons.eco,
                  Colors.brown,
                ),
                
                const SizedBox(height: 16),
                
                // Recyclable compartment
                _buildCompartmentCard(
                  'Recyclable Waste',
                  bin.recycleLevel,
                  Icons.recycling,
                  Colors.blue,
                ),
                
                const SizedBox(height: 24),
                
                // Additional info
                if (bin.lastDetected != null) ...[
                  _buildInfoRow(
                    'Last Detected',
                    bin.lastDetected!.toUpperCase(),
                    Icons.category,
                  ),
                  const SizedBox(height: 12),
                ],
                
                if (bin.lastUpdate != null) ...[
                  _buildInfoRow(
                    'Last Update',
                    _formatDateTime(bin.lastUpdate!),
                    Icons.access_time,
                  ),
                  const SizedBox(height: 12),
                ],
                
                _buildInfoRow(
                  'Location',
                  '${bin.location.latitude.toStringAsFixed(4)}, ${bin.location.longitude.toStringAsFixed(4)}',
                  Icons.location_on,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompartmentCard(
    String title,
    double fillLevel,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: fillLevel / 100,
                    minHeight: 12,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${fillLevel.toInt()}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(BinStatus status) {
    switch (status) {
      case BinStatus.normal:
        return Colors.green;
      case BinStatus.warning:
        return Colors.orange;
      case BinStatus.critical:
        return Colors.red;
    }
  }

  String _getStatusText(BinStatus status) {
    switch (status) {
      case BinStatus.normal:
        return 'Normal';
      case BinStatus.warning:
        return 'Warning - Approaching Full';
      case BinStatus.critical:
        return 'Critical - Collection Needed';
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Bins Map'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _isLoading = true;
              });
              _initializeMap();
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Stack(
        children: [
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else
            GoogleMap(
              mapType: MapType.normal,
              initialCameraPosition: _thuDauMotCenter,
              markers: _markers,
              onMapCreated: (GoogleMapController controller) {
                _controller.complete(controller);
              },
              myLocationButtonEnabled: true,
              myLocationEnabled: false,
              zoomControlsEnabled: true,
              mapToolbarEnabled: false,
            ),
          
          // Error message banner
          if (_errorMessage != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Material(
                color: Colors.orange[100],
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () {
                          setState(() {
                            _errorMessage = null;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          
          // Bin count indicator
          if (!_isLoading && _bins.isNotEmpty)
            Positioned(
              bottom: 16,
              left: 16,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.delete_outline, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '${_bins.length} bins',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
