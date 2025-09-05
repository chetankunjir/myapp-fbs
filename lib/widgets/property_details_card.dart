import 'package:flutter/material.dart';
import 'package:myapp/models/plot.dart';
import 'package:myapp/models/jv_property.dart';
import 'package:myapp/utils/extensions.dart'; // Import extensions

class PropertyDetailsCard extends StatelessWidget {
  final dynamic property;
  final bool showContactInfo;

  const PropertyDetailsCard({
    super.key,
    required this.property,
    this.showContactInfo = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPlot = property is Plot;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Property Images (Carousel - placeholder for now)
          SizedBox(
            height: 200,
            child: property.imageUrls.isNotEmpty
                ? ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: property.imageUrls.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Image.network(
                            property.imageUrls[index],
                            width: 250,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.broken_image,
                                size: 50,
                                color: Colors.grey,
                              );
                            },
                          ),
                        ),
                      );
                    },
                  )
                : Center(
                    child: Icon(
                      isPlot ? Icons.landscape : Icons.handshake,
                      size: 80,
                      color: Theme.of(context).colorScheme.primary.withAlpha(
                        153,
                      ), // Replaced withOpacity(0.6)
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            isPlot
                ? (property as Plot).projectOwnerName
                : (property as JVProperty).titleGatSurveyNo,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          _buildDetailRow(
            context,
            Icons.location_on,
            'Location',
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
              '${(property as Plot).plotType.name.toCapitalized()} '
                  '${property.layoutType != null ? '(${(property).layoutType!.name.toUpperCase()})' : ''}',
            ),
            if ((property as Plot).reraNumber != null)
              _buildDetailRow(
                context,
                Icons.numbers,
                'RERA Number',
                (property as Plot).reraNumber!,
              ),
          ] else ...[
            _buildDetailRow(
              context,
              Icons.handshake,
              'JV Ratio',
              '${(property as JVProperty).jvRatioOption == JVRatioOption.manual ? (property as JVProperty).manualJvRatio : (property as JVProperty).jvRatioOption.name.split('.').last}',
            ),
            _buildDetailRow(
              context,
              Icons.currency_rupee,
              'Expected Investment',
              '₹${(property as JVProperty).expectedInvestment.toStringAsFixed(0)}',
            ),
            _buildDetailRow(
              context,
              Icons.attach_money,
              'Deposit Type',
              (property as JVProperty).depositType.name.toCapitalized(),
            ),
          ],
          const SizedBox(height: 16),
          _buildSectionTitle(context, 'Zone Selection'),
          Wrap(
            spacing: 8.0,
            children: property.zoneSelection
                .map<Widget>(
                  (zone) => Chip(label: Text(zone.name.toTitleCase())),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          if (isPlot) ...[
            _buildSectionTitle(context, 'Amenities'),
            Wrap(
              spacing: 8.0,
              children: (property as Plot).amenities
                  .map<Widget>(
                    (amenity) => Chip(label: Text(amenity.toCapitalized())),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 16),
          _buildSectionTitle(context, 'Nearby Facilities'),
          Text(property.nearbyFacilities.join(', ')),
          const SizedBox(height: 16),
          if (!isPlot) ...[
            _buildSectionTitle(context, 'Plot Details'),
            _buildDetailRow(
              context,
              Icons.alt_route,
              'Road Access Width',
              (property as JVProperty).roadAccessWidth,
            ),
            _buildAvailabilityRow(
              context,
              Icons.water_drop,
              'Water Availability',
              (property as JVProperty).waterAvailability,
            ),
            _buildAvailabilityRow(
              context,
              Icons.electric_bolt,
              'Electricity Availability',
              (property as JVProperty).electricityAvailability,
            ),
            const SizedBox(height: 16),
          ],
          if (property.brochureUrl != null ||
              (!isPlot &&
                  (property as JVProperty).legalDocs712ExtractUrl != null) ||
              (!isPlot &&
                  (property as JVProperty).legalDocsSaleDeedUrl != null)) ...[
            _buildSectionTitle(context, 'Documents'),
            if (property.brochureUrl != null)
              _buildDocumentDownloadTile(
                context,
                'Brochure',
                property.brochureUrl!,
              ),
            if (!isPlot &&
                (property as JVProperty).legalDocs712ExtractUrl != null)
              _buildDocumentDownloadTile(
                context,
                '7/12 Extract',
                (property as JVProperty).legalDocs712ExtractUrl!,
              ),
            if (!isPlot &&
                (property as JVProperty).legalDocsSaleDeedUrl !=
                    null) // Changed from legalDocsSaleDeDeedUrl
              _buildDocumentDownloadTile(
                context,
                'Sale Deed / Property Card',
                (property as JVProperty).legalDocsSaleDeedUrl!,
              ),
            const SizedBox(height: 16),
          ],
          if (showContactInfo) ...[
            _buildSectionTitle(context, 'Contact Information'),
            _buildDetailRow(
              context,
              Icons.person_outline,
              'Owner Name',
              isPlot
                  ? (property as Plot).projectOwnerName
                  : (property as JVProperty).ownerName,
            ),
            _buildDetailRow(
              context,
              Icons.phone,
              'Mobile',
              isPlot
                  ? 'N/A (check profile)'
                  : (property as JVProperty).ownerMobile,
            ),
            // TODO: Add email/whatsapp based on contact preference in JV property
          ] else ...[
            const SizedBox(height: 16),
            Card(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Contact information is locked.',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(
                          context,
                        ).colorScheme.onTertiaryContainer,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Unlock owner details with an active subscription plan.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onTertiaryContainer
                            .withAlpha((255 * 0.8).round()),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        // TODO: Navigate to subscription plans or unlock contact
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Subscription / Unlock Contact logic not yet implemented.',
                            ),
                          ),
                        );
                      },
                      child: const Text('Unlock Contact Details'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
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
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: Colors.grey[600]),
                ),
                Text(value, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityRow(
    BuildContext context,
    IconData icon,
    String label,
    bool isAvailable,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 12),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: Colors.grey[600]),
          ),
          const Spacer(),
          Icon(
            isAvailable ? Icons.check_circle : Icons.cancel,
            color: isAvailable ? Colors.green : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 4),
          Text(
            isAvailable ? 'Available' : 'Not Available',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildDocumentDownloadTile(
    BuildContext context,
    String title,
    String url,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      child: ListTile(
        leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
        title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
        trailing: const Icon(Icons.download_for_offline),
        onTap: () {
          // TODO: Implement PDF download logic
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Downloading $title from $url')),
          );
        },
      ),
    );
  }
}
