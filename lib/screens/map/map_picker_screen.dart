import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:go_router/go_router.dart';

class MapPickerScreen extends StatefulWidget {
  final LatLng? initialLocation;

  const MapPickerScreen({super.key, this.initialLocation});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  GoogleMapController? mapController;
  LatLng? _selectedLocation;
  String? _selectedCity;
  Marker? _marker;

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation;
    if (_selectedLocation != null) {
      _addMarker(_selectedLocation!);
      _reverseGeocode(_selectedLocation!);
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void _onTap(LatLng latLng) {
    setState(() {
      _selectedLocation = latLng;
      _addMarker(latLng);
      _reverseGeocode(latLng);
    });
  }

  void _addMarker(LatLng latLng) {
    setState(() {
      _marker = Marker(
        markerId: const MarkerId('selected-location'),
        position: latLng,
        infoWindow: const InfoWindow(title: 'Selected Location'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      );
    });
  }

  Future<void> _reverseGeocode(LatLng latLng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );
      if (placemarks.isNotEmpty) {
        setState(() {
          _selectedCity =
              placemarks.first.locality ??
              placemarks.first.subAdministrativeArea ??
              '';
        });
      }
    } catch (e) {
      debugPrint('Error during reverse geocoding: $e');
      setState(() {
        _selectedCity = 'Unknown City';
      });
    }
  }

  void _onSaveLocation() {
    if (_selectedLocation != null && _selectedCity != null) {
      context.pop({'latLng': _selectedLocation, 'city': _selectedCity});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a location on the map.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Location')),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target:
                  _selectedLocation ??
                  const LatLng(19.0760, 72.8777), // Default to Mumbai
              zoom: 11.0,
            ),
            onTap: _onTap,
            markers: _marker != null ? {_marker!} : {},
          ),
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: _buildSelectedLocationInfo(),
          ),
          Positioned(top: 16, right: 16, child: _buildCurrentLocationButton()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _onSaveLocation,
        label: const Text('Save Location'),
        icon: const Icon(Icons.save), // Changed from Icons.save_location
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildSelectedLocationInfo() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Selected Location',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (_selectedLocation != null)
              Text(
                'Latitude: ${_selectedLocation!.latitude.toStringAsFixed(6)}',
              ),
            if (_selectedLocation != null)
              Text(
                'Longitude: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
              ),
            if (_selectedCity != null && _selectedCity!.isNotEmpty)
              Text('City: $_selectedCity') // Display city name
            else
              const Text('City: Not available'),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentLocationButton() {
    return FloatingActionButton.small(
      onPressed: _goToCurrentLocation,
      heroTag: "currentLocationButton",
      child: const Icon(Icons.my_location),
    );
  }

  Future<void> _goToCurrentLocation() async {
    // TODO: Implement getting current location using geolocator
    // For now, center on default location
    if (mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newLatLng(
          _selectedLocation ?? const LatLng(19.0760, 72.8777),
        ),
      );
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Current location feature not yet implemented.'),
      ),
    );
  }
}
