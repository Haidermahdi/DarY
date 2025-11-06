import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import '../../models/listing.dart';
import '../../app/advanced_theme.dart';
import 'map_marker_factory.dart';
import 'floating_property_card.dart';

/// 🗺️ Simple Map Screen with Custom Markers
/// Professional map without clustering (compatibility fix)

class SimpleMapScreen extends StatefulWidget {
  const SimpleMapScreen({super.key});

  @override
  State<SimpleMapScreen> createState() => _SimpleMapScreenState();
}

class _SimpleMapScreenState extends State<SimpleMapScreen> {
  GoogleMapController? _mapController;
  
  Set<Marker> _markers = {};
  List<Listing> _listings = [];
  Listing? _selectedListing;
  
  bool _isLoading = true;

  // Default center (Basra, Iraq)
  static const LatLng _defaultCenter = LatLng(30.5085, 47.7804);
  static const double _defaultZoom = 12.0;

  @override
  void initState() {
    super.initState();
    _loadListings();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _loadListings() async {
    try {
      String jsonString;
      try {
        jsonString = await rootBundle.loadString('assets/advanced_properties.json');
      } catch (e) {
        jsonString = await rootBundle.loadString('assets/seed_data.json');
      }

      final List<dynamic> jsonList = json.decode(jsonString);

      final listings = jsonList.map((json) {
        return Listing.fromJson(json);
      }).where((listing) {
        // Only include listings with valid coordinates
        return listing.latitude != null && listing.longitude != null;
      }).toList();

      setState(() {
        _listings = listings;
        _isLoading = false;
      });

      await _createMarkers();
    } catch (e) {
      debugPrint('Error loading listings for map: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _createMarkers() async {
    final Set<Marker> markers = {};
    
    for (final listing in _listings) {
      final icon = await MapMarkerFactory.getMarker(
        listing,
        isSelected: _selectedListing?.id == listing.id,
      );

      final marker = Marker(
        markerId: MarkerId(listing.id),
        position: LatLng(listing.latitude!, listing.longitude!),
        icon: icon,
        onTap: () => _onMarkerTap(listing),
      );

      markers.add(marker);
    }

    setState(() {
      _markers = markers;
    });
  }

  void _onMarkerTap(Listing listing) {
    setState(() {
      _selectedListing = listing;
    });

    // Animate camera to marker
    _mapController?.animateCamera(
      CameraUpdate.newLatLng(
        LatLng(listing.latitude!, listing.longitude!),
      ),
    );

    // Recreate markers to update selected state
    _createMarkers();
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    
    // Fit bounds to show all properties
    if (_listings.isNotEmpty) {
      _fitBoundsToMarkers();
    }
  }

  Future<void> _goToMyLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final requested = await Geolocator.requestPermission();
        if (requested == LocationPermission.denied ||
            requested == LocationPermission.deniedForever) {
          _showLocationPermissionDialog();
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition();
      
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(position.latitude, position.longitude),
          15.0,
        ),
      );
    } catch (e) {
      debugPrint('Error getting location: $e');
    }
  }

  void _fitBoundsToMarkers() {
    if (_listings.isEmpty) return;

    double minLat = _listings.first.latitude!;
    double maxLat = _listings.first.latitude!;
    double minLng = _listings.first.longitude!;
    double maxLng = _listings.first.longitude!;

    for (var listing in _listings) {
      if (listing.latitude! < minLat) minLat = listing.latitude!;
      if (listing.latitude! > maxLat) maxLat = listing.latitude!;
      if (listing.longitude! < minLng) minLng = listing.longitude!;
      if (listing.longitude! > maxLng) maxLng = listing.longitude!;
    }

    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        100, // padding
      ),
    );
  }

  void _showLocationPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('صلاحية الموقع'),
        content: const Text(
          'يحتاج التطبيق إلى صلاحية الوصول إلى موقعك لعرض موقعك الحالي على الخريطة',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Map
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : GoogleMap(
                  onMapCreated: _onMapCreated,
                  initialCameraPosition: const CameraPosition(
                    target: _defaultCenter,
                    zoom: _defaultZoom,
                  ),
                  markers: _markers,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                  compassEnabled: false,
                  mapType: MapType.normal,
                ),

          // Top gradient overlay
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.4),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: DarYSpacing.md,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              elevation: 4,
              child: InkWell(
                onTap: () => context.pop(),
                customBorder: const CircleBorder(),
                child: const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Icon(Icons.arrow_forward_rounded),
                ),
              ),
            ),
          ),

          // Map controls
          Positioned(
            bottom: _selectedListing != null ? 360 : 100,
            right: DarYSpacing.md,
            child: Column(
              children: [
                // My Location button
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 4,
                  child: InkWell(
                    onTap: _goToMyLocation,
                    customBorder: const CircleBorder(),
                    child: const Padding(
                      padding: EdgeInsets.all(14.0),
                      child: Icon(
                        Icons.my_location_rounded,
                        color: DarYAdvancedColors.primary,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: DarYSpacing.sm),

                // Fit bounds button
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 4,
                  child: InkWell(
                    onTap: _fitBoundsToMarkers,
                    customBorder: const CircleBorder(),
                    child: const Padding(
                      padding: EdgeInsets.all(14.0),
                      child: Icon(
                        Icons.fit_screen_rounded,
                        color: DarYAdvancedColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Floating property card
          if (_selectedListing != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FloatingPropertyCard(
                listing: _selectedListing!,
                onTap: () {
                  context.push('/listing/${_selectedListing!.id}');
                },
                onClose: () {
                  setState(() {
                    _selectedListing = null;
                  });
                  _createMarkers(); // Reset marker selection
                },
              ),
            ),
        ],
      ),
    );
  }
}

