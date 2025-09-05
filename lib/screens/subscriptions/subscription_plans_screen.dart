import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import 'package:myapp/models/subscription_plan.dart';
import 'package:myapp/models/transaction.dart';
import 'package:myapp/services/subscription_service.dart';
import 'package:myapp/services/firestore_service.dart';
import 'package:myapp/utils/extensions.dart'; // Import extensions

class SubscriptionPlansScreen extends StatefulWidget {
  const SubscriptionPlansScreen({super.key});

  @override
  State<SubscriptionPlansScreen> createState() =>
      _SubscriptionPlansScreenState();
}

class _SubscriptionPlansScreenState extends State<SubscriptionPlansScreen> {
  final SubscriptionService _subscriptionService = SubscriptionService();
  // final FirestoreService _firestoreService = FirestoreService(); // Removed unused field
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _purchasePlan(SubscriptionPlan plan) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final user = _auth.currentUser;
    if (user == null) {
      setState(() {
        _errorMessage = 'User not logged in.';
        _isLoading = false;
      });
      return;
    }

    try {
      // Simulate payment processing (placeholder)
      await Future.delayed(const Duration(seconds: 2));

      // Record transaction
      final newTransaction = Transaction(
        id: const Uuid().v4(),
        userId: user.uid,
        planId: plan.id,
        type: 'plan_purchase',
        amount: plan.price,
        transactionDate: DateTime.now(),
        paymentGateway: 'Simulated Payment', // Placeholder
        status: TransactionStatus.completed,
        description: 'Purchase of ${plan.name} plan',
      );
      await _subscriptionService.recordTransaction(newTransaction);

      // Update user subscription details
      await _subscriptionService.updateUserSubscription(
        user.uid,
        activePlanId: plan.id,
        planExpiryDate: DateTime.now().add(Duration(days: plan.durationDays)),
        postingCredits: plan.postLimit,
        contactCredits: plan.contactUnlockLimit,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Successfully purchased ${plan.name}!')),
        );
        context.go('/profile'); // Navigate to profile to see updated status
      }
    } on FirebaseException catch (e) {
      setState(() {
        _errorMessage = 'Firebase Error: ${e.message}';
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'An unexpected error occurred: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subscription Plans')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(child: Text(_errorMessage!))
          : StreamBuilder<List<SubscriptionPlan>>(
              stream: _subscriptionService.getActiveSubscriptionPlans(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No active subscription plans available.'),
                  );
                }

                final plans = snapshot.data!;

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: plans.length,
                  itemBuilder: (context, index) {
                    final plan = plans[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 10.0),
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan.name,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              plan.description,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '₹${plan.price.toStringAsFixed(0)}',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text('Duration: ${plan.durationDays} Days'),
                            Text('Post Limit: ${plan.postLimit} properties'),
                            Text(
                              'Contact Unlock Limit: ${plan.contactUnlockLimit} contacts',
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 8.0,
                              children: plan.features
                                  .map(
                                    (feature) => Chip(
                                      label: Text(feature.name.toCapitalized()),
                                      backgroundColor: Theme.of(context)
                                          .colorScheme
                                          .secondary
                                          .withAlpha(
                                            (255 * 0.1).round(),
                                          ), // Replaced withOpacity
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => _purchasePlan(plan),
                              child: const Text('Choose Plan'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
