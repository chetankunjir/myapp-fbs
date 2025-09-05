import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/models/plot.dart'; // For ZoneType and AreaUnit

enum JVRatioOption { manual, fiftyFifty, sixtyForty, seventyThirty }

enum DepositType { refundable, nonRefundable }

enum ContactPreference { builder, investor, both }

enum ContactMethod { call, email, whatsapp }

class JVProperty {
  final String id;
  final String ownerId;
  final String titleGatSurveyNo;
  final GeoPoint location;
  final String city;
  final double area;
  final AreaUnit areaUnit;
  final List<ZoneType> zoneSelection;
  final String ownerName;
  final String ownerMobile;
  final JVRatioOption jvRatioOption;
  final String? manualJvRatio;
  final DepositType depositType;
  final double expectedInvestment;
  final String? legalDocs712ExtractUrl;
  final String? legalDocsSaleDeedUrl;
  final List<String> plotNearbyFacilities;
  final String roadAccessWidth;
  final bool waterAvailability;
  final bool electricityAvailability;
  final List<String> imageUrls;
  final ContactPreference contactPreference;
  final List<ContactMethod> contactMethods;
  final String status; // e.g., 'draft', 'pending_approval', 'approved'
  final DateTime createdAt;
  final DateTime updatedAt;

  JVProperty({
    required this.id,
    required this.ownerId,
    required this.titleGatSurveyNo,
    required this.location,
    required this.city,
    required this.area,
    required this.areaUnit,
    required this.zoneSelection,
    required this.ownerName,
    required this.ownerMobile,
    required this.jvRatioOption,
    this.manualJvRatio,
    required this.depositType,
    required this.expectedInvestment,
    this.legalDocs712ExtractUrl,
    this.legalDocsSaleDeedUrl, // Corrected parameter name
    required this.plotNearbyFacilities,
    required this.roadAccessWidth,
    required this.waterAvailability,
    required this.electricityAvailability,
    required this.imageUrls,
    required this.contactPreference,
    required this.contactMethods,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory JVProperty.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return JVProperty(
      id: doc.id,
      ownerId: data['ownerId'] ?? '',
      titleGatSurveyNo: data['titleGatSurveyNo'] ?? '',
      location: data['location'] as GeoPoint,
      city: data['city'] ?? '',
      area: (data['area'] as num).toDouble(),
      areaUnit: AreaUnit.values.firstWhere(
        (e) =>
            e.toString() ==
            'AreaUnit.${data['areaUnit']}', // Corrected string interpolation
        orElse: () => AreaUnit.sqFt,
      ), // Provide a default value
      zoneSelection:
          (data['zoneSelection'] as List<dynamic>? ?? []) // Handle null list
              .map(
                (e) => ZoneType.values.firstWhere(
                  (element) => element.name == e,
                  orElse: () => ZoneType.residential,
                ),
              )
              .toList(),
      ownerName: data['ownerName'] ?? '',
      ownerMobile: data['ownerMobile'] ?? '',
      jvRatioOption: JVRatioOption.values.firstWhere(
        (e) =>
            e.toString() ==
            'JVRatioOption.${data['jvRatioOption']}', // Corrected string interpolation
        orElse: () => JVRatioOption.manual,
      ), // Provide a default value
      manualJvRatio: data['manualJvRatio'],
      depositType: DepositType.values.firstWhere(
        (e) =>
            e.toString() ==
            'DepositType.${data['depositType']}', // Corrected string interpolation
        orElse: () => DepositType.refundable,
      ), // Provide a default value
      expectedInvestment: (data['expectedInvestment'] as num).toDouble(),
      legalDocs712ExtractUrl: data['legalDocs712ExtractUrl'],
      legalDocsSaleDeedUrl:
          data['legalDocsSaleDeedUrl'], // Corrected field name
      plotNearbyFacilities: List<String>.from(
        data['plotNearbyFacilities'] ?? [],
      ),
      roadAccessWidth: data['roadAccessWidth'] ?? '',
      waterAvailability: data['waterAvailability'] ?? false,
      electricityAvailability: data['electricityAvailability'] ?? false,
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      contactPreference: ContactPreference.values.firstWhere(
        (e) =>
            e.toString() ==
            'ContactPreference.${data['contactPreference']}', // Corrected string interpolation
        orElse: () => ContactPreference.both,
      ), // Provide a default value
      contactMethods:
          (data['contactMethods'] as List<dynamic>? ?? []) // Handle null list
              .map(
                (e) => ContactMethod.values.firstWhere(
                  (element) => element.name == e,
                  orElse: () => ContactMethod.call,
                ),
              )
              .toList(),
      status: data['status'] ?? 'draft',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'ownerId': ownerId,
      'titleGatSurveyNo': titleGatSurveyNo,
      'location': location,
      'city': city,
      'area': area,
      'areaUnit': areaUnit.name,
      'zoneSelection': zoneSelection.map((e) => e.name).toList(),
      'ownerName': ownerName,
      'ownerMobile': ownerMobile,
      'jvRatioOption': jvRatioOption.name,
      'manualJvRatio': manualJvRatio,
      'depositType': depositType.name,
      'expectedInvestment': expectedInvestment,
      'legalDocs712ExtractUrl': legalDocs712ExtractUrl,
      'legalDocsSaleDeedUrl': legalDocsSaleDeedUrl,
      'plotNearbyFacilities': plotNearbyFacilities,
      'roadAccessWidth': roadAccessWidth,
      'waterAvailability': waterAvailability,
      'electricityAvailability': electricityAvailability,
      'imageUrls': imageUrls,
      'contactPreference': contactPreference.name,
      'contactMethods': contactMethods.map((e) => e.name).toList(),
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
