import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/models/plot.dart';
import 'package:myapp/models/jv_property.dart';
import 'package:myapp/services/property_service.dart';
import 'package:myapp/widgets/property_details_card.dart';
import 'package:myapp/screens/property_details_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class MapViewScreen extends StatefulWidget {
  const MapViewScreen({super.key});

  @override
  State<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends State<MapViewScreen> {
  GoogleMapController? mapController;
  final LatLng _defaultCenter = const LatLng(
    20.5937,
    78.9629,
  ); // Center of India
  final PropertyService _propertyService = PropertyService();
  final Set<Marker> _markers = {};
  bool _isLoading = false;
  String? _errorMessage;

  // Filter states
  String _selectedPlotTypeFilter = 'All';
  String _selectedLayoutTypeFilter = 'All';
  double? _minPlotBudgetFilter;
  double? _maxPlotBudgetFilter;
  double? _minJVAreaFilter;
  double? _maxJVAreaFilter;
  String _selectedJVRatioFilter = 'All';

  // Search Controller
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    _goToCurrentLocation(); // Try to go to current location on map creation
  }

  Future<void> _goToCurrentLocation() async {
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
        _errorMessage = 'Location permissions are permanently denied.';
        return;
      }
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ); // Fix deprecated desiredAccuracy
      mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(position.latitude, position.longitude),
          14.0,
        ),
      );
      _markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: LatLng(position.latitude, position.longitude),
          infoWindow: const InfoWindow(title: 'Your Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    } catch (e) {
      _errorMessage = 'Could not get current location: $e';
      // Fallback to default center if current location fails
      mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(_defaultCenter, 6.0),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _searchLocation() async {
    final String query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      List<Location> locations = await locationFromAddress(query);
      if (locations.isNotEmpty) {
        final firstLocation = locations.first;
        mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(firstLocation.latitude, firstLocation.longitude),
            14.0,
          ),
        );
        // Optionally add a marker for the searched location
        _markers.add(
          Marker(
            markerId: MarkerId(query),
            position: LatLng(firstLocation.latitude, firstLocation.longitude),
            infoWindow: InfoWindow(title: query),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueViolet,
            ),
          ),
        );
      } else {
        _errorMessage = 'Location not found for: $query';
      }
    } catch (e) {
      _errorMessage = 'Error searching location: $e';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Function to create markers from plot data
  Marker _createPlotMarker(Plot plot) {
    return Marker(
      markerId: MarkerId(plot.id),
      position: LatLng(plot.location.latitude, plot.location.longitude),
      onTap: () {
        _showPropertyDetailsModal(context, plot, isPlot: true);
      },
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
    );
  }

  // Function to create markers from JV property data
  Marker _createJVPropertyMarker(JVProperty jvProperty) {
    return Marker(
      markerId: MarkerId(jvProperty.id),
      position: LatLng(
        jvProperty.location.latitude,
        jvProperty.location.longitude,
      ),
      onTap: () {
        _showPropertyDetailsModal(context, jvProperty, isPlot: false);
      },
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    );
  }

  void _showPropertyDetailsModal(
    BuildContext context,
    dynamic property, {
    required bool isPlot,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6, // Start at 60% of screen height
        minChildSize: 0.3,
        maxChildSize: 0.9,
        builder: (BuildContext context, ScrollController scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).canvasColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    height: 5,
                    width: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        PropertyDetailsCard(
                          property: property,
                          showContactInfo: false,
                        ), // Show basic details
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context); // Close bottom sheet
                            context.go(
                              '/property_details',
                              extra: {
                                'propertyId': isPlot
                                    ? (property as Plot).id
                                    : (property as JVProperty).id,
                                'propertyType': isPlot
                                    ? PropertyType.plot.name
                                    : PropertyType.jv.name,
                              },
                            );
                          },
                          child: const Text('View Full Details'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      height: 5,
                      width: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Filter Properties',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Plot Type:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Wrap(
                    spacing: 8.0,
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: _selectedPlotTypeFilter == 'All',
                        onSelected: (selected) {
                          setModalState(() {
                            _selectedPlotTypeFilter = selected ? 'All' : '';
                          });
                        },
                      ),
                      FilterChip(
                        label: const Text('Open Land'),
                        selected: _selectedPlotTypeFilter == 'Open Land',
                        onSelected: (selected) {
                          setModalState(() {
                            _selectedPlotTypeFilter = selected
                                ? 'Open Land'
                                : '';
                          });
                        },
                      ),
                      FilterChip(
                        label: const Text('Layout Plot'),
                        selected: _selectedPlotTypeFilter == 'Layout Plot',
                        onSelected: (selected) {
                          setModalState(() {
                            _selectedPlotTypeFilter = selected
                                ? 'Layout Plot'
                                : '';
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Layout Type:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Wrap(
                    spacing: 8.0,
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: _selectedLayoutTypeFilter == 'All',
                        onSelected: (selected) {
                          setModalState(() {
                            _selectedLayoutTypeFilter = selected ? 'All' : '';
                          });
                        },
                      ),
                      FilterChip(
                        label: const Text('NA'),
                        selected: _selectedLayoutTypeFilter == 'NA',
                        onSelected: (selected) {
                          setModalState(() {
                            _selectedLayoutTypeFilter = selected ? 'NA' : '';
                          });
                        },
                      ),
                      FilterChip(
                        label: const Text('Non-NA'),
                        selected: _selectedLayoutTypeFilter == 'Non-NA',
                        onSelected: (selected) {
                          setModalState(() {
                            _selectedLayoutTypeFilter = selected
                                ? 'Non-NA'
                                : '';
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Plot Budget (per unit):',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Min',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          onChanged: (value) => setModalState(
                            () => _minPlotBudgetFilter = double.tryParse(value),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Max',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          onChanged: (value) => setModalState(
                            () => _maxPlotBudgetFilter = double.tryParse(value),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'JV Area (min/max):',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Min',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          onChanged: (value) => setModalState(
                            () => _minJVAreaFilter = double.tryParse(value),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Max',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          onChanged: (value) => setModalState(
                            () => _maxJVAreaFilter = double.tryParse(value),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'JV Ratio:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Wrap(
                    spacing: 8.0,
                    children: ['All', 'Manual', '50-50', '60-40', '70-30']
                        .map(
                          (ratio) => FilterChip(
                            label: Text(ratio),
                            selected: _selectedJVRatioFilter == ratio,
                            onSelected: (selected) {
                              setModalState(() {
                                _selectedJVRatioFilter = selected ? ratio : '';
                              });
                            },
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () {
                      setState(
                        () {},
                      ); // Trigger a rebuild of the map to apply filters
                      Navigator.pop(context);
                    },
                    child: const Text('Apply Filters'),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      setModalState(() {
                        _selectedPlotTypeFilter = 'All';
                        _selectedLayoutTypeFilter = 'All';
                        _minPlotBudgetFilter = null;
                        _maxPlotBudgetFilter = null;
                        _minJVAreaFilter = null;
                        _maxJVAreaFilter = null;
                        _selectedJVRatioFilter = 'All';
                      });
                      setState(
                        () {},
                      ); // Trigger a rebuild of the map to clear filters
                      Navigator.pop(context);
                    },
                    child: const Text('Clear Filters'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Map View'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _goToCurrentLocation,
            tooltip: 'Go to current location',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterBottomSheet,
            tooltip: 'Filters',
          ),
        ],
      ),
      body: Stack(
        children: [
          StreamBuilder<List<dynamic>>(
            stream:
                Stream.fromFutures([
                  _propertyService.getPlots().first,
                  _propertyService.getJVProperties().first,
                ]).asBroadcastStream().map(
                  (lists) =>
                      (lists[0] as List<Plot>) + (lists[1] as List<JVProperty>),
                ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No properties available.'));
              }

              List<dynamic> properties = snapshot.data!;

              // Apply filters
              properties = properties.where((property) {
                if (property is Plot) {
                  bool matchesPlotType =
                      _selectedPlotTypeFilter == 'All' ||
                      (_selectedPlotTypeFilter == 'Open Land' &&
                          property.plotType == PlotType.openLand) ||
                      (_selectedPlotTypeFilter == 'Layout Plot' &&
                          property.plotType == PlotType.layoutPlot);

                  bool matchesLayoutType =
                      _selectedLayoutTypeFilter == 'All' ||
                      (property.layoutType != null &&
                          _selectedLayoutTypeFilter == 'NA' &&
                          property.layoutType == LayoutType.na) ||
                      (property.layoutType != null &&
                          _selectedLayoutTypeFilter == 'Non-NA' &&
                          property.layoutType == LayoutType.nonNa);

                  bool matchesBudget = true;
                  if (_minPlotBudgetFilter != null &&
                      property.pricePerUnit < _minPlotBudgetFilter!) {
                    matchesBudget = false;
                  }
                  if (_maxPlotBudgetFilter != null &&
                      property.pricePerUnit > _maxPlotBudgetFilter!) {
                    matchesBudget = false;
                  }

                  return matchesPlotType && matchesLayoutType && matchesBudget;
                } else if (property is JVProperty) {
                  bool matchesArea = true;
                  if (_minJVAreaFilter != null &&
                      property.area < _minJVAreaFilter!) {
                    matchesArea = false;
                  }
                  if (_maxJVAreaFilter != null &&
                      property.area > _maxJVAreaFilter!) {
                    matchesArea = false;
                  }

                  bool matchesJVRatio =
                      _selectedJVRatioFilter == 'All' ||
                      (property.jvRatioOption.name ==
                          _selectedJVRatioFilter.toLowerCase().replaceAll(
                            '-',
                            '',
                          )) ||
                      (property.manualJvRatio != null &&
                          _selectedJVRatioFilter == 'Manual' &&
                          property.jvRatioOption == JVRatioOption.manual);

                  return matchesArea && matchesJVRatio;
                }
                return false;
              }).toList();

              _markers.clear();
              for (var property in properties) {
                if (property is Plot) {
                  _markers.add(_createPlotMarker(property));
                } else if (property is JVProperty) {
                  _markers.add(_createJVPropertyMarker(property));
                }
              }

              return GoogleMap(
                onMapCreated: _onMapCreated,
                initialCameraPosition: CameraPosition(
                  target: _defaultCenter,
                  zoom: 6.0,
                ),
                markers: _markers,
              );
            },
          ),
          Positioned(
            // Search Bar
            top: 10,
            left: 10,
            right: 10,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withAlpha(
                      (255 * 0.2).round(),
                    ), // Replaced withOpacity
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search location...',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 0,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: _searchLocation,
                  ),
                ),
                onSubmitted: (value) => _searchLocation(),
              ),
            ),
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
          if (_errorMessage != null)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.error,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onError,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
