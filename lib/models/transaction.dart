import 'package:cloud_firestore/cloud_firestore.dart';

enum TransactionStatus { pending, completed, failed }

class Transaction {
  final String id;
  final String userId;
  final String?
  planId; // Nullable for contact unlocks not tied to a plan purchase
  final String type; // e.g., 'plan_purchase', 'contact_unlock'
  final double amount;
  final DateTime transactionDate;
  final String paymentGateway;
  final TransactionStatus status;
  final String? paymentId; // Transaction ID from payment gateway
  final String? description; // e.g., 'Unlocked 1 contact for property X'

  Transaction({
    required this.id,
    required this.userId,
    this.planId,
    required this.type,
    required this.amount,
    required this.transactionDate,
    required this.paymentGateway,
    required this.status,
    this.paymentId,
    this.description,
  });

  factory Transaction.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Transaction(
      id: doc.id,
      userId: data['userId'] ?? '',
      planId: data['planId'],
      type: data['type'] ?? '',
      amount: (data['amount'] as num).toDouble(),
      transactionDate: (data['transactionDate'] as Timestamp).toDate(),
      paymentGateway: data['paymentGateway'] ?? '',
      status: TransactionStatus.values.firstWhere(
        (e) => e.toString() == 'TransactionStatus.${data['status']}',
        orElse: () => TransactionStatus.failed,
      ),
      paymentId: data['paymentId'],
      description: data['description'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'planId': planId,
      'type': type,
      'amount': amount,
      'transactionDate': Timestamp.fromDate(transactionDate),
      'paymentGateway': paymentGateway,
      'status': status.name,
      'paymentId': paymentId,
      'description': description,
    };
  }
}
