import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/services/firestore_service.dart'; // Import FirestoreService

class MobileNumberLoginScreen extends StatefulWidget {
  const MobileNumberLoginScreen({super.key});

  @override
  State<MobileNumberLoginScreen> createState() =>
      _MobileNumberLoginScreenState();
}

class _MobileNumberLoginScreenState extends State<MobileNumberLoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService =
      FirestoreService(); // Instantiate FirestoreService
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final String phoneNumber = _phoneController.text.trim();

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
          if (!mounted) return; // Add this line
          if (mounted) {
            final User? user = _auth.currentUser;
            if (user != null) {
              final bool isProfileComplete = await _firestoreService
                  .isUserProfileComplete(user.uid);
              if (!mounted) return; // Add this line
              if (isProfileComplete) {
                context.go('/request_permissions');
              } else {
                context.go('/complete_profile');
              }
            } else {
              // Should not happen if credential is valid, but good to handle
              context.go('/login');
            }
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          setState(() {
            _errorMessage = 'Failed to verify phone number: ${e.message}';
          });
        },
        codeSent: (String verificationId, int? resendToken) {
          if (mounted) {
            context.go(
              '/otp_verification?phoneNumber=$phoneNumber',
              extra: verificationId,
            ); // Changed pathParameters to queryParams
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Called when auto-retrieval times out.
          // You might want to display a message to the user here.
        },
        timeout: const Duration(seconds: 60),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = 'Firebase Auth Error: ${e.message}';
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
  Widget build(BuildContext buildContext) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  'Enter your Mobile Number',
                  style: Theme.of(buildContext).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                TextFormField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'Mobile Number',
                    prefixIcon: const Icon(Icons.phone),
                    hintText: 'e.g., +91 9876543210',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your mobile number';
                    }
                    if (!RegExp(r'^\+\d{1,3}\s?\d{10}$').hasMatch(value)) {
                      return 'Enter a valid mobile number with country code (e.g., +91 9876543210)';
                    }
                    return null;
                  },
                ),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: Theme.of(buildContext).colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                const SizedBox(height: 20),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _sendOtp,
                        child: const Text('Send OTP'),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
