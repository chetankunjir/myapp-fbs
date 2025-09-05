import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/models/plot.dart';
import 'package:myapp/models/jv_property.dart';
import 'package:myapp/services/property_service.dart';
import 'package:myapp/widgets/property_details_card.dart';

enum PropertyType { plot, jv }

class PropertyDetailsScreen extends StatefulWidget {
  final String propertyId;
  final PropertyType propertyType;

  const PropertyDetailsScreen({
    super.key,
    required this.propertyId,
    required this.propertyType,
  });

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  final PropertyService _propertyService = PropertyService();
  dynamic _propertyDetails;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchPropertyDetails();
  }

  Future<void> _fetchPropertyDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (widget.propertyType == PropertyType.plot) {
        _propertyDetails = await _propertyService.getPlotById(
          widget.propertyId,
        );
      } else {
        _propertyDetails = await _propertyService.getJVPropertyById(
          widget.propertyId,
        );
      }
      if (_propertyDetails == null) {
        _errorMessage = 'Property not found.';
      }
    } catch (e) {
      _errorMessage = 'Failed to load property details: $e';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.propertyType == PropertyType.plot
              ? 'Plot Details'
              : 'JV Property Details',
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(child: Text(_errorMessage!))
          : _propertyDetails == null
          ? const Center(child: Text('Property data unavailable.'))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: PropertyDetailsCard(
                property: _propertyDetails,
                showContactInfo: false,
              ), // Initially hide contact info
            ),
    );
  }
}
