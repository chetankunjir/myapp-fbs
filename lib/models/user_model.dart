import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { buyer, owner, both }

class UserProfile {
  final String uid;
  final String name;
  final String city;
  final String whatsappNumber;
  final String? email;
  final UserRole userRole;
  final String? phoneNumber;
  final bool profileCompleted;
  final DateTime createdAt;
  final String? activePlanId;
  final DateTime? planExpiryDate;
  final int postingCredits;
  final int contactCredits;

  UserProfile({
    required this.uid,
    required this.name,
    required this.city,
    required this.whatsappNumber,
    this.email,
    required this.userRole,
    this.phoneNumber,
    this.profileCompleted = false,
    required this.createdAt,
    this.activePlanId,
    this.planExpiryDate,
    this.postingCredits = 0,
    this.contactCredits = 0,
  });

  // CopyWith method for immutability
  UserProfile copyWith({
    String? uid,
    String? name,
    String? city,
    String? whatsappNumber,
    String? email,
    UserRole? userRole,
    String? phoneNumber,
    bool? profileCompleted,
    DateTime? createdAt,
    String? activePlanId,
    DateTime? planExpiryDate,
    int? postingCredits,
    int? contactCredits,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      city: city ?? this.city,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      email: email ?? this.email,
      userRole: userRole ?? this.userRole,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      createdAt: createdAt ?? this.createdAt,
      activePlanId: activePlanId ?? this.activePlanId,
      planExpiryDate: planExpiryDate ?? this.planExpiryDate,
      postingCredits: postingCredits ?? this.postingCredits,
      contactCredits: contactCredits ?? this.contactCredits,
    );
  }

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      uid: doc.id,
      name: data['name'] ?? '',
      city: data['city'] ?? '',
      whatsappNumber: data['whatsappNumber'] ?? '',
      email: data['email'],
      userRole: UserRole.values.firstWhere(
        (e) =>
            e.toString() ==
            'UserRole.' + (data['userRole'] ?? 'buyer').toLowerCase(),
        orElse: () => UserRole.buyer,
      ),
      phoneNumber: data['phoneNumber'],
      profileCompleted: data['profileCompleted'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      activePlanId: data['activePlanId'],
      planExpiryDate: (data['planExpiryDate'] as Timestamp?)?.toDate(),
      postingCredits: (data['postingCredits'] as num?)?.toInt() ?? 0,
      contactCredits: (data['contactCredits'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'name': name,
      'city': city,
      'whatsappNumber': whatsappNumber,
      'email': email,
      'userRole': userRole.name,
      'phoneNumber': phoneNumber,
      'profileCompleted': profileCompleted,
      'createdAt': createdAt,
      'activePlanId': activePlanId,
      'planExpiryDate': planExpiryDate,
      'postingCredits': postingCredits,
      'contactCredits': contactCredits,
    };
  }

  // Helper to check if a plan is active
  bool get isPlanActive =>
      activePlanId != null &&
      (planExpiryDate?.isAfter(DateTime.now()) ?? false);
}
