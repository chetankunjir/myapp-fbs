import 'package:cloud_firestore/cloud_firestore.dart';

enum SubscriptionFeature { highlight, verified, priority }

class SubscriptionPlan {
  final String id;
  final String name;
  final String description;
  final double price;
  final int durationDays;
  final int postLimit;
  final int contactUnlockLimit;
  final List<SubscriptionFeature> features;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  SubscriptionPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationDays,
    required this.postLimit,
    required this.contactUnlockLimit,
    required this.features,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SubscriptionPlan.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SubscriptionPlan(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] as num).toDouble(),
      durationDays: (data['durationDays'] as num).toInt(),
      postLimit: (data['postLimit'] as num).toInt(),
      contactUnlockLimit: (data['contactUnlockLimit'] as num).toInt(),
      features: (data['features'] as List<dynamic>)
          .map(
            (e) => SubscriptionFeature.values.firstWhere(
              (element) => element.name == e,
            ),
          )
          .toList(),
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'durationDays': durationDays,
      'postLimit': postLimit,
      'contactUnlockLimit': contactUnlockLimit,
      'features': features.map((e) => e.name).toList(),
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
