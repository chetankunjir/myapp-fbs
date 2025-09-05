import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:permission_handler/permission_handler.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(const Duration(seconds: 3)); // Simulate a loading time
    if (!mounted) return; // Added for BuildContext across async gaps

    final User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // Check if user profile is complete
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (!mounted) return; // Added for BuildContext across async gaps
      if (userDoc.exists &&
          userDoc.data()!['name'] != null &&
          userDoc.data()!['city'] != null) {
        // Check essential permissions (location and photos)
        final locationStatus = await Permission.location.status;
        final photosStatus = await Permission.photos.status;
        if (!mounted) return; // Added for BuildContext across async gaps

        if (!locationStatus.isGranted || !photosStatus.isGranted) {
          context.go('/request_permissions');
        } else {
          context.go('/home');
        }
      } else {
        context.go('/complete_profile');
      }
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.home_work,
              size: 100,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            const SizedBox(height: 20),
            Text(
              'PropertyGuru',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Your Gateway to Plots & JV Properties',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onPrimary.withAlpha(
                  (255 * 0.8).round(),
                ), // Replaced withOpacity
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 50),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
