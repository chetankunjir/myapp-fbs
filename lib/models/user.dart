import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { owner, buyer, agent }

class AppUser {
  final String uid;
  final String name;
  final String city;
  final String whatsappNumber;
  final String? email;
  final UserRole role;
  final bool profileCompleted;
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.name,
    required this.city,
    required this.whatsappNumber,
    this.email,
    required this.role,
    required this.profileCompleted,
    required this.createdAt,
  });

  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return AppUser(
      uid: doc.id,
      name: data['name'],
      city: data['city'],
      whatsappNumber: data['whatsappNumber'],
      email: data['email'],
      role: UserRole.values.firstWhere(
        (e) => e.toString() == 'UserRole.${data['role']}',
        orElse: () => UserRole.buyer, // Default role if not found
      ),
      profileCompleted: data['profileCompleted'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'name': name,
      'city': city,
      'whatsappNumber': whatsappNumber,
      'email': email,
      'role': role.name,
      'profileCompleted': profileCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
