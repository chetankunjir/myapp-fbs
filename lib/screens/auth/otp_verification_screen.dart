import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:myapp/services/firestore_service.dart'; // Import FirestoreService

class OtpVerificationScreen extends StatefulWidget {
  final String verificationId;
  final String phoneNumber;

  const OtpVerificationScreen({
    super.key,
    required this.verificationId,
    required this.phoneNumber,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController _otpController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService =
      FirestoreService(); // Instantiate FirestoreService
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentVerificationId;
  int? _resendToken;

  @override
  void initState() {
    super.initState();
    _currentVerificationId = widget.verificationId;
  }

  Future<void> _verifyOtp() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _currentVerificationId!,
        smsCode: _otpController.text,
      );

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
          context.go('/login');
        }
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = 'Failed to verify OTP: ${e.message}';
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

  Future<void> _resendOtp() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: widget.phoneNumber,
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
              context.go('/login');
            }
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          setState(() {
            _errorMessage = 'Failed to resend OTP: ${e.message}';
          });
        },
        codeSent: (String verificationId, int? resendToken) {
          setState(() {
            _currentVerificationId = verificationId;
            _resendToken = resendToken;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('New OTP sent!')));
          });
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          setState(() {
            _currentVerificationId = verificationId;
          });
        },
        forceResendingToken: _resendToken,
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                'Enter the 6-digit OTP sent to ${widget.phoneNumber}',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _otpController,
                decoration: InputDecoration(
                  labelText: 'OTP',
                  prefixIcon: const Icon(Icons.lock),
                  hintText: 'e.g., 123456',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall, // Removed GoogleFonts
              ),
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 20),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _verifyOtp,
                      child: const Text('Verify OTP'),
                    ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: _resendOtp,
                child: const Text('Resend OTP'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
