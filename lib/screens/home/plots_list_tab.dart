import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/models/plot.dart';
import 'package:myapp/services/property_service.dart';
import 'package:myapp/screens/property_details_screen.dart'; // Import PropertyDetailsScreen
import 'package:myapp/utils/app_constants.dart';
import 'package:myapp/utils/extensions.dart'; // Import extensions

class PlotsListTab extends StatefulWidget {
  const PlotsListTab({super.key});

  @override
  State<PlotsListTab> createState() => _PlotsListTabState();
}

class _PlotsListTabState extends State<PlotsListTab> {
  final PropertyService _propertyService = PropertyService();
  String _selectedPlotTypeFilter = 'All';
  String _selectedLayoutTypeFilter = 'All';
  double? _minBudgetFilter;
  double? _maxBudgetFilter;
  final List<ZoneType> _selectedZoneFilters = [];
  final Map<String, bool> _selectedAmenityFilters = {};

  @override
  void initState() {
    super.initState();
    // Initialize amenity filters
    for (var amenity in AppConstants.amenities) {
      _selectedAmenityFilters[amenity] = false;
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
                    'Filter Plots',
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
                    'Budget (per unit):',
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
                            () => _minBudgetFilter = double.tryParse(value),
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
                            () => _maxBudgetFilter = double.tryParse(value),
                          ),
                        ),
                      ),
                    ],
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
                    'Amenities:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Wrap(
                    spacing: 8.0,
                    children: AppConstants.amenities
                        .map(
                          (amenity) => FilterChip(
                            label: Text(amenity),
                            selected: _selectedAmenityFilters[amenity]!,
                            onSelected: (selected) {
                              setModalState(() {
                                _selectedAmenityFilters[amenity] = selected;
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
                        _selectedPlotTypeFilter = 'All';
                        _selectedLayoutTypeFilter = 'All';
                        _minBudgetFilter = null;
                        _maxBudgetFilter = null;
                        _selectedZoneFilters.clear();
                        for (var key in _selectedAmenityFilters.keys.toList()) {
                          _selectedAmenityFilters[key] = false;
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
          child: StreamBuilder<List<Plot>>(
            stream: _propertyService.getPlots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No plots available.'));
              }

              List<Plot> plots = snapshot.data!;

              // Apply filters
              plots = plots.where((plot) {
                bool matchesPlotType =
                    _selectedPlotTypeFilter == 'All' ||
                    (_selectedPlotTypeFilter == 'Open Land' &&
                        plot.plotType == PlotType.openLand) ||
                    (_selectedPlotTypeFilter == 'Layout Plot' &&
                        plot.plotType == PlotType.layoutPlot);

                bool matchesLayoutType =
                    _selectedLayoutTypeFilter == 'All' ||
                    (plot.layoutType != null &&
                        _selectedLayoutTypeFilter == 'NA' &&
                        plot.layoutType == LayoutType.na) ||
                    (plot.layoutType != null &&
                        _selectedLayoutTypeFilter == 'Non-NA' &&
                        plot.layoutType == LayoutType.nonNa);

                bool matchesBudget = true;
                if (_minBudgetFilter != null &&
                    plot.pricePerUnit < _minBudgetFilter!) {
                  matchesBudget = false;
                }
                if (_maxBudgetFilter != null &&
                    plot.pricePerUnit > _maxBudgetFilter!) {
                  matchesBudget = false;
                }

                bool matchesZones =
                    _selectedZoneFilters.isEmpty ||
                    plot.zoneSelection.any(
                      (zone) => _selectedZoneFilters.contains(zone),
                    );

                bool matchesAmenities = _selectedAmenityFilters.entries.every(
                  (entry) =>
                      !entry
                          .value || // If amenity filter is not selected, it always matches
                      plot.amenities.contains(entry.key),
                ); // If selected, property must have it

                return matchesPlotType &&
                    matchesLayoutType &&
                    matchesBudget &&
                    matchesZones &&
                    matchesAmenities;
              }).toList();

              if (plots.isEmpty) {
                return const Center(
                  child: Text('No plots match your filters.'),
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
                itemCount: plots.length,
                itemBuilder: (context, index) {
                  final plot = plots[index];
                  return GestureDetector(
                    onTap: () {
                      context.go(
                        '/property_details',
                        extra: {
                          'propertyId': plot.id,
                          'propertyType': PropertyType.plot.name,
                        },
                      );
                    },
                    child: PlotCard(plot: plot),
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

class PlotCard extends StatelessWidget {
  final Plot plot;

  const PlotCard({super.key, required this.plot});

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
            child: plot.imageUrls.isNotEmpty
                ? Image.network(
                    plot.imageUrls.first,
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
                      Icons.landscape,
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
                  plot.projectOwnerName,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${plot.area} ${plot.areaUnit.name.toUpperCase()} - ₹${plot.totalNegoPrice.toStringAsFixed(0)}',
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
                      plot.city,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  plot.plotType == PlotType.openLand
                      ? 'Open Land'
                      : 'Layout Plot '
                            '${plot.layoutType != null ? '(${plot.layoutType!.name.toUpperCase()})' : ''}',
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
