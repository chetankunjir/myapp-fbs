import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationPickerMap extends StatefulWidget {
  const LocationPickerMap({super.key});

  @override
  State<LocationPickerMap> createState() => _LocationPickerMapState();
}

class _LocationPickerMapState extends State<LocationPickerMap> {
  GoogleMapController? mapController;
  LatLng? _pickedLocation;
  String _pickedAddress = '';
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _errorMessage = 'Location permissions are denied';
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        _errorMessage =
            'Location permissions are permanently denied, we cannot request permissions.';
        return;
      }
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ); // Fix deprecated desiredAccuracy
      setState(() {
        _pickedLocation = LatLng(position.latitude, position.longitude);
      });
      _reverseGeocodeAndSetAddress(
        _pickedLocation!,
      ); // Set address for initial location
      if (mapController != null) {
        mapController!.animateCamera(CameraUpdate.newLatLng(_pickedLocation!));
      }
    } catch (e) {
      _errorMessage = 'Could not get current location: $e';
      // Default to a fallback location if current location fails
      setState(() {
        _pickedLocation = const LatLng(19.0760, 72.8777); // Mumbai
        _pickedAddress = 'Mumbai, India';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _onMapLongPress(LatLng latLng) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    _pickedLocation = latLng;
    await _reverseGeocodeAndSetAddress(latLng);
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _reverseGeocodeAndSetAddress(LatLng latLng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        _pickedAddress =
            '${place.street}, ${place.subLocality}, ${place.locality}, ${place.administrativeArea}, ${place.postalCode}, ${place.country}';
      } else {
        _pickedAddress = 'Unknown location';
      }
    } catch (e) {
      _errorMessage = 'Error getting address: $e';
      _pickedAddress = 'Error fetching address';
    }
  }

  void _onConfirmLocation() {
    if (_pickedLocation != null && _pickedAddress.isNotEmpty) {
      Navigator.pop(context, {
        'latLng': _pickedLocation,
        'address': _pickedAddress,
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a location first.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Location')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(child: Text(_errorMessage!))
          : Column(
              children: [
                Expanded(
                  child: GoogleMap(
                    onMapCreated: (controller) {
                      mapController = controller;
                      if (_pickedLocation != null) {
                        mapController!.animateCamera(
                          CameraUpdate.newLatLngZoom(_pickedLocation!, 15.0),
                        );
                      }
                    },
                    initialCameraPosition: CameraPosition(
                      target:
                          _pickedLocation ??
                          const LatLng(19.0760, 72.8777), // Default to Mumbai
                      zoom: 11.0,
                    ),
                    markers: _pickedLocation == null
                        ? {}
                        : {
                            Marker(
                              markerId: const MarkerId('picked_location'),
                              position: _pickedLocation!,
                              infoWindow: InfoWindow(title: _pickedAddress),
                            ),
                          },
                    onLongPress: _onMapLongPress,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16.0),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withAlpha(
                          (255 * 0.2).round(),
                        ), // Replaced withOpacity
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selected Location:',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _pickedAddress.isNotEmpty
                            ? _pickedAddress
                            : 'Long-press on the map to select a location',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (_pickedLocation != null)
                        Text(
                          'Lat: ${_pickedLocation!.latitude.toStringAsFixed(4)}, Lng: ${_pickedLocation!.longitude.toStringAsFixed(4)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _onConfirmLocation,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: const Text('Confirm Location'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
