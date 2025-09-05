import 'package:cloud_firestore/cloud_firestore.dart';

enum PlotType { openLand, layoutPlot }

enum LayoutType { na, nonNa }

enum ZoneType {
  residential,
  commercial,
  industrial,
  agricultural,
  greenZone,
  psp,
  recreational,
  tAndC,
}

enum AreaUnit { guntha, acre, sqFt }

class Plot {
  final String id;
  final String ownerId;
  final String projectOwnerName;
  final GeoPoint location;
  final String city;
  final PlotType plotType;
  final double area;
  final AreaUnit areaUnit;
  final double pricePerUnit;
  final double totalNegoPrice;
  final LayoutType? layoutType;
  final String? reraNumber;
  final List<ZoneType> zoneSelection;
  final List<String> amenities;
  final List<String> nearbyFacilities;
  final List<String> imageUrls;
  final String? brochureUrl;
  final String status; // e.g., 'draft', 'pending_approval', 'approved'
  final DateTime createdAt;
  final DateTime updatedAt;
  final String projectName;
  final double totalPlotPrice;

  Plot({
    required this.id,
    required this.ownerId,
    required this.projectOwnerName,
    required this.location,
    required this.city,
    required this.plotType,
    required this.area,
    required this.areaUnit,
    required this.pricePerUnit,
    required this.totalNegoPrice,
    this.layoutType,
    this.reraNumber,
    required this.zoneSelection,
    required this.amenities,
    required this.nearbyFacilities,
    required this.imageUrls,
    this.brochureUrl,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.projectName,
    required this.totalPlotPrice,
  });

  factory Plot.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Plot(
      id: doc.id,
      ownerId: data['ownerId'] ?? '',
      projectOwnerName: data['projectOwnerName'] ?? '',
      location: data['location'] as GeoPoint,
      city: data['city'] ?? '',
      plotType: PlotType.values.firstWhere(
        (e) => e.toString() == 'PlotType.${data['plotType']}',
        orElse: () => PlotType.openLand,
      ),
      area: (data['area'] as num).toDouble(),
      areaUnit: AreaUnit.values.firstWhere(
        (e) => e.toString() == 'AreaUnit.${data['areaUnit']}',
        orElse: () => AreaUnit.sqFt,
      ),
      pricePerUnit: (data['pricePerUnit'] as num).toDouble(),
      totalNegoPrice: (data['totalNegoPrice'] as num).toDouble(),
      layoutType: data['layoutType'] != null
          ? LayoutType.values.firstWhere(
              (e) => e.toString() == 'LayoutType.${data['layoutType']}',
              orElse: () => LayoutType.na,
            )
          : null,
      reraNumber: data['reraNumber'],
      zoneSelection: (data['zoneSelection'] as List<dynamic>? ?? [])
          .map(
            (e) => ZoneType.values.firstWhere(
              (element) => element.name == e,
              orElse: () => ZoneType.residential,
            ),
          )
          .toList(),
      amenities: List<String>.from(data['amenities'] ?? []),
      nearbyFacilities: List<String>.from(data['nearbyFacilities'] ?? []),
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      brochureUrl: data['brochureUrl'],
      status: data['status'] ?? 'draft',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      projectName: data['projectName'] ?? '',
      totalPlotPrice: (data['totalPlotPrice'] as num? ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'ownerId': ownerId,
      'projectOwnerName': projectOwnerName,
      'location': location,
      'city': city,
      'plotType': plotType.name,
      'area': area,
      'areaUnit': areaUnit.name,
      'pricePerUnit': pricePerUnit,
      'totalNegoPrice': totalNegoPrice,
      'layoutType': layoutType?.name,
      'reraNumber': reraNumber,
      'zoneSelection': zoneSelection.map((e) => e.name).toList(),
      'amenities': amenities,
      'nearbyFacilities': nearbyFacilities,
      'imageUrls': imageUrls,
      'brochureUrl': brochureUrl,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'projectName': projectName,
      'totalPlotPrice': totalPlotPrice,
    };
  }
}
