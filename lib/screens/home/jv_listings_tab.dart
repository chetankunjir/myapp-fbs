import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/models/jv_property.dart'; // Fixed import
import 'package:myapp/services/property_service.dart'; // Fixed import
import 'package:myapp/models/plot.dart'; // For AreaUnit, fixed import

class JVListingsTab extends StatelessWidget {
  const JVListingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final PropertyService propertyService = PropertyService();

    return StreamBuilder<List<JVProperty>>(
      stream: propertyService.getApprovedJVProperties(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No JV properties available yet.'));
        }

        final List<JVProperty> jvProperties = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: jvProperties.length,
          itemBuilder: (context, index) {
            final jvProperty = jvProperties[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
              child: InkWell(
                onTap: () {
                  // TODO: Navigate to JV property details screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Tapped on JV property: ${jvProperty.titleGatSurveyNo}',
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        jvProperty
                            .titleGatSurveyNo, // Changed propertyTitle to titleGatSurveyNo
                        style: Theme.of(context).textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${jvProperty.city}, ${jvProperty.location.latitude.toStringAsFixed(2)}, ${jvProperty.location.longitude.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Area: ${jvProperty.area} ${jvProperty.areaUnit.name}', // Changed areaValue to area
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'JV Ratio: ${jvProperty.manualJvRatio != null ? jvProperty.manualJvRatio : jvProperty.jvRatioOption.name}', // Changed jvRatio
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8.0,
                        children: jvProperty.zoneSelection
                            .map(
                              (zone) => Chip(
                                label: Text(
                                  zone.name
                                      .replaceAll(RegExp(r'([A-Z])'), r' $1')
                                      .trim(),
                                ),
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withAlpha(25), // Replaced withOpacity
                              ),
                            )
                            .toList(),
                      ),
                      if (jvProperty.imageUrls.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12.0),
                          child: SizedBox(
                            height: 150,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: jvProperty.imageUrls.length,
                              itemBuilder: (context, imgIndex) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8.0),
                                    child: Image.network(
                                      jvProperty.imageUrls[imgIndex],
                                      width: 200,
                                      fit: BoxFit.cover,
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                            if (loadingProgress == null)
                                              return child;
                                            return Center(
                                              child: CircularProgressIndicator(
                                                value:
                                                    loadingProgress
                                                            .expectedTotalBytes !=
                                                        null
                                                    ? loadingProgress
                                                              .cumulativeBytesLoaded /
                                                          loadingProgress
                                                              .expectedTotalBytes!
                                                    : null,
                                              ),
                                            );
                                          },
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(
                                                Icons.broken_image,
                                                size: 50,
                                              ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
