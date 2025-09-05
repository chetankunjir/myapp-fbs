import 'package:cloud_firestore/cloud_firestore.dart'
    as firestore; // Aliased cloud_firestore
import 'package:firebase_auth/firebase_auth.dart';
import 'package:myapp/models/subscription_plan.dart';
import 'package:myapp/models/transaction.dart';
import 'package:myapp/models/user_model.dart';

class SubscriptionService {
  final firestore.FirebaseFirestore _firestore =
      firestore.FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Fetch all active subscription plans
  Stream<List<SubscriptionPlan>> getActiveSubscriptionPlans() {
    return _firestore
        .collection('plans')
        .where('isActive', isEqualTo: true)
        .orderBy('price', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SubscriptionPlan.fromFirestore(doc))
              .toList(),
        );
  }

  // Record a new transaction
  Future<void> recordTransaction(Transaction transaction) async {
    await _firestore
        .collection('transactions')
        .doc(transaction.id)
        .set(transaction.toFirestore());
  }

  // Update user profile after a plan purchase or contact unlock
  Future<void> updateUserSubscription(
    String userId, {
    String? activePlanId,
    DateTime? planExpiryDate,
    int? postingCredits,
    int? contactCredits,
  }) async {
    final userRef = _firestore.collection('users').doc(userId);
    await userRef.set({
      'activePlanId': activePlanId,
      'planExpiryDate': planExpiryDate,
      'postingCredits': postingCredits,
      'contactCredits': contactCredits,
      'updatedAt':
          firestore.FieldValue.serverTimestamp(), // Use aliased FieldValue
    }, firestore.SetOptions(merge: true)); // Use aliased SetOptions
  }

  // Deduct contact credit
  Future<bool> deductContactCredit(String userId) async {
    final userRef = _firestore.collection('users').doc(userId);
    return _firestore.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(userRef);
      if (!userSnapshot.exists) {
        throw Exception("User does not exist!");
      }

      final currentCredits =
          (userSnapshot.data()?['contactCredits'] ?? 0) as int;
      if (currentCredits > 0) {
        transaction.update(userRef, {'contactCredits': currentCredits - 1});
        return true;
      } else {
        return false;
      }
    });
  }

  // Fetch user's transaction history
  Stream<List<Transaction>> getUserTransactionHistory(String userId) {
    return _firestore
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .orderBy('transactionDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Transaction.fromFirestore(doc))
              .toList(),
        );
  }

  // Fetch a single subscription plan by ID
  Future<SubscriptionPlan?> getPlanById(String planId) async {
    final doc = await _firestore.collection('plans').doc(planId).get();
    return doc.exists ? SubscriptionPlan.fromFirestore(doc) : null;
  }
}
