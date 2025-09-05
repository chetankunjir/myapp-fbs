import 'package:flutter/material.dart';
import 'package:myapp/models/plot.dart';
import 'package:myapp/models/jv_property.dart';
import 'package:carousel_slider/carousel_slider.dart';

class PropertyDetailsPopup extends StatelessWidget {
  final dynamic property;
  final bool isPlot;

  const PropertyDetailsPopup({
    super.key,
    required this.property,
    required this.isPlot,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 10,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageCarousel(context),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPlot
                        ? (property as Plot).projectOwnerName
                        : (property as JVProperty).titleGatSurveyNo,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    context,
                    Icons.location_on,
                    'City',
                    property.city,
                  ),
                  _buildDetailRow(
                    context,
                    Icons.area_chart,
                    'Area',
                    '${property.area} ${property.areaUnit.name.toUpperCase()}',
                  ),
                  if (isPlot) ...[
                    _buildDetailRow(
                      context,
                      Icons.currency_rupee,
                      'Total Price',
                      '₹${(property as Plot).totalNegoPrice.toStringAsFixed(0)}',
                    ),
                    _buildDetailRow(
                      context,
                      Icons.category,
                      'Plot Type',
                      (property as Plot).plotType.name.toUpperCase(),
                    ),
                    if ((property as Plot).layoutType !=
                        null) // Only for Layout Plots
                      _buildDetailRow(
                        context,
                        Icons.layers,
                        'Layout Type',
                        (property as Plot).layoutType!.name.toUpperCase(),
                      ),
                    if ((property as Plot).reraNumber != null &&
                        (property as Plot)
                            .reraNumber!
                            .isNotEmpty) // Only for NA Layout Plots
                      _buildDetailRow(
                        context,
                        Icons.verified,
                        'RERA No.',
                        (property as Plot).reraNumber!,
                      ),
                  ] else ...[
                    _buildDetailRow(
                      context,
                      Icons.monetization_on,
                      'Expected Investment',
                      '₹${(property as JVProperty).expectedInvestment.toStringAsFixed(0)}',
                    ),
                    _buildDetailRow(
                      context,
                      Icons.handshake,
                      'JV Ratio',
                      (property as JVProperty).jvRatioOption ==
                              JVRatioOption.manual
                          ? (property as JVProperty).manualJvRatio ?? 'N/A'
                          : (property as JVProperty).jvRatioOption.name
                                .split('.')
                                .last,
                    ),
                    _buildDetailRow(
                      context,
                      Icons.info_outline,
                      'Deposit Type',
                      (property as JVProperty).depositType.name.toUpperCase(),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (property.amenities != null &&
                      property.amenities.isNotEmpty) ...[
                    Text(
                      'Amenities',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 4.0,
                      children: property.amenities
                          .map<Widget>((amenity) => Chip(label: Text(amenity)))
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (property.nearbyFacilities != null &&
                      property.nearbyFacilities.isNotEmpty) ...[
                    Text(
                      'Nearby Facilities',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      property.nearbyFacilities.join(', '),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (isPlot && (property as Plot).brochureUrl != null) ...[
                    ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Implement brochure download
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Brochure download not yet implemented.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.download),
                      label: const Text('Download Brochure'),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (!isPlot &&
                      (property as JVProperty).legalDocs712ExtractUrl !=
                          null) ...[
                    ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Implement 7/12 extract download
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              '7/12 Extract download not yet implemented.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.description),
                      label: const Text('View 7/12 Extract'),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (!isPlot &&
                      (property as JVProperty).legalDocsSaleDeedUrl !=
                          null) ...[
                    ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Implement Sale Deed/Property Card download
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Sale Deed/Property Card download not yet implemented.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.description),
                      label: const Text('View Sale Deed/Property Card'),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    'Contact Information:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  // This section will be conditionally displayed based on subscription
                  _buildContactInfoSection(context),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCarousel(BuildContext context) {
    List<String> imageUrls = property.imageUrls ?? [];
    if (imageUrls.isEmpty) {
      return Container(
        height: 200,
        color: Colors.grey[300],
        child: Center(
          child: Icon(
            isPlot ? Icons.landscape : Icons.handshake,
            size: 80,
            color: Theme.of(
              context,
            ).colorScheme.primary.withAlpha(153), // Replaced withOpacity(0.6)
          ),
        ),
      );
    }
    return CarouselSlider.builder(
      itemCount: imageUrls.length,
      itemBuilder: (context, index, realIndex) {
        return Image.network(
          imageUrls[index],
          fit: BoxFit.cover,
          width: double.infinity,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.broken_image, size: 50, color: Colors.grey);
          },
        );
      },
      options: CarouselOptions(
        height: 200,
        viewportFraction: 1.0,
        enlargeCenterPage: false,
        autoPlay: imageUrls.length > 1, // Auto-play if more than one image
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfoSection(BuildContext context) {
    // This will be conditionally rendered based on user's subscription status
    final bool hasSubscription =
        false; // TODO: Implement actual subscription check

    if (hasSubscription) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow(
            context,
            Icons.person,
            'Owner',
            isPlot
                ? (property as Plot).projectOwnerName
                : (property as JVProperty).ownerName,
          ),
          _buildDetailRow(
            context,
            Icons.phone_android,
            'Mobile',
            isPlot ? 'N/A' : (property as JVProperty).ownerMobile,
          ), // Plot owner mobile is not stored directly in Plot model yet
          _buildDetailRow(
            context,
            Icons.email,
            'Email',
            isPlot ? 'N/A' : 'owner@example.com',
          ), // Placeholder
          _buildDetailRow(
            context,
            Icons.chat,
            'WhatsApp',
            isPlot ? 'N/A' : (property as JVProperty).ownerMobile,
          ), // Using owner mobile for WhatsApp for now, Replaced Icons.whatsapp
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'Contact information is hidden. Purchase a plan to unlock details.',
            textAlign: TextAlign.center,
            style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () {
              // TODO: Navigate to subscription plans screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Subscription plans not yet implemented.'),
                ),
              );
            },
            icon: const Icon(Icons.lock_open),
            label: const Text('Unlock Contact Details'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.secondary,
            ),
          ),
        ],
      );
    }
  }
}
