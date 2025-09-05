import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/models/jv_property.dart';
import 'package:myapp/services/property_service.dart';
import 'package:myapp/screens/property_details_screen.dart';
import 'package:myapp/models/plot.dart'; // For ZoneType
import 'package:myapp/utils/app_constants.dart';
import 'package:myapp/utils/extensions.dart'; // Import extensions

class JVListTab extends StatefulWidget {
  const JVListTab({super.key});

  @override
  State<JVListTab> createState() => _JVListTabState();
}

class _JVListTabState extends State<JVListTab> {
  final PropertyService _propertyService = PropertyService();
  double? _minAreaFilter;
  double? _maxAreaFilter;
  String _selectedJVRatioFilter = 'All';
  final List<ZoneType> _selectedZoneFilters = [];
  final Map<String, bool> _selectedContactMethodFilters = {};
  String _selectedContactPreferenceFilter = 'All';

  @override
  void initState() {
    super.initState();
    // Initialize contact method filters
    for (var method in AppConstants.contactMethods) {
      _selectedContactMethodFilters[method] = false;
    }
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
                    'Filter JV Properties',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Area (Min/Max):',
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
                            () => _minAreaFilter = double.tryParse(value),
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
                            () => _maxAreaFilter = double.tryParse(value),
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
                  const SizedBox(height: 16),
                  Text(
                    'Zone Selection:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Wrap(
                    spacing: 8.0,
                    children: AppConstants.zoneTypes
                        .map(
                          (zone) => FilterChip(
                            label: Text(
                              zone.name
                                  .split('.')
                                  .last
                                  .replaceAll('AndC', ' & C')
                                  .toCapitalized(),
                            ),
                            selected: _selectedZoneFilters.contains(zone),
                            onSelected: (selected) {
                              setModalState(() {
                                if (selected) {
                                  _selectedZoneFilters.add(zone);
                                } else {
                                  _selectedZoneFilters.remove(zone);
                                }
                              });
                            },
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Contact Preference:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Wrap(
                    spacing: 8.0,
                    children: ['All', ...AppConstants.contactPreferences]
                        .map(
                          (preference) => FilterChip(
                            label: Text(preference),
                            selected:
                                _selectedContactPreferenceFilter == preference,
                            onSelected: (selected) {
                              setModalState(() {
                                _selectedContactPreferenceFilter = selected
                                    ? preference
                                    : '';
                              });
                            },
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Preferred Contact Methods:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Wrap(
                    spacing: 8.0,
                    children: AppConstants.contactMethods
                        .map(
                          (method) => FilterChip(
                            label: Text(method),
                            selected: _selectedContactMethodFilters[method]!,
                            onSelected: (selected) {
                              setModalState(() {
                                _selectedContactMethodFilters[method] =
                                    selected;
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
                      ); // Trigger a rebuild of the list to apply filters
                      Navigator.pop(context);
                    },
                    child: const Text('Apply Filters'),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      setModalState(() {
                        _minAreaFilter = null;
                        _maxAreaFilter = null;
                        _selectedJVRatioFilter = 'All';
                        _selectedZoneFilters.clear();
                        _selectedContactPreferenceFilter = 'All';
                        for (var key
                            in _selectedContactMethodFilters.keys.toList()) {
                          _selectedContactMethodFilters[key] = false;
                        }
                      });
                      setState(
                        () {},
                      ); // Trigger a rebuild of the list to clear filters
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: _showFilterBottomSheet,
              icon: const Icon(Icons.filter_list),
              label: const Text('Filters'),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<JVProperty>>(
            stream: _propertyService.getJVProperties(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No JV properties available.'));
              }

              List<JVProperty> jvProperties = snapshot.data!;

              // Apply filters
              jvProperties = jvProperties.where((jv) {
                bool matchesArea = true;
                if (_minAreaFilter != null && jv.area < _minAreaFilter!) {
                  matchesArea = false;
                }
                if (_maxAreaFilter != null && jv.area > _maxAreaFilter!) {
                  matchesArea = false;
                }

                bool matchesJVRatio =
                    _selectedJVRatioFilter == 'All' ||
                    (jv.jvRatioOption.name ==
                        _selectedJVRatioFilter.toLowerCase().replaceAll(
                          '-',
                          '',
                        )) ||
                    (jv.manualJvRatio != null &&
                        _selectedJVRatioFilter == 'Manual' &&
                        jv.jvRatioOption == JVRatioOption.manual);

                bool matchesZones =
                    _selectedZoneFilters.isEmpty ||
                    jv.zoneSelection.any(
                      (zone) => _selectedZoneFilters.contains(zone),
                    );

                bool matchesContactPreference =
                    _selectedContactPreferenceFilter == 'All' ||
                    jv.contactPreference.name ==
                        _selectedContactPreferenceFilter.toLowerCase();

                bool matchesContactMethods = _selectedContactMethodFilters
                    .entries
                    .every(
                      (entry) =>
                          !entry
                              .value || // If contact method filter is not selected, it always matches
                          jv.contactMethods.any(
                            (method) => method.name == entry.key.toLowerCase(),
                          ),
                    ); // If selected, property must have it

                return matchesArea &&
                    matchesJVRatio &&
                    matchesZones &&
                    matchesContactPreference &&
                    matchesContactMethods;
              }).toList();

              if (jvProperties.isEmpty) {
                return const Center(
                  child: Text('No JV properties match your filters.'),
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16.0),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16.0,
                  mainAxisSpacing: 16.0,
                  childAspectRatio: 0.75,
                ),
                itemCount: jvProperties.length,
                itemBuilder: (context, index) {
                  final jvProperty = jvProperties[index];
                  return GestureDetector(
                    onTap: () {
                      context.go(
                        '/property_details',
                        extra: {
                          'propertyId': jvProperty.id,
                          'propertyType': PropertyType.jv.name,
                        },
                      );
                    },
                    child: JVPropertyCard(jvProperty: jvProperty),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class JVPropertyCard extends StatelessWidget {
  final JVProperty jvProperty;

  const JVPropertyCard({super.key, required this.jvProperty});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: jvProperty.imageUrls.isNotEmpty
                ? Image.network(
                    jvProperty.imageUrls.first,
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
                      return const Icon(
                        Icons.broken_image,
                        size: 50,
                        color: Colors.grey,
                      );
                    },
                  )
                : Center(
                    child: Icon(
                      Icons.handshake,
                      size: 50,
                      color: Theme.of(context).colorScheme.primary.withAlpha(
                        153,
                      ), // Replaced withOpacity(0.6)
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  jvProperty.titleGatSurveyNo,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Area: ${jvProperty.area} ${jvProperty.areaUnit.name.toUpperCase()}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      jvProperty.city,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'JV Ratio: '
                  '${jvProperty.jvRatioOption == JVRatioOption.manual ? jvProperty.manualJvRatio : jvProperty.jvRatioOption.name.split('.').last}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
