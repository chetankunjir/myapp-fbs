import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/models/user_model.dart'; // Import UserProfile and UserRole
import 'package:myapp/services/firestore_service.dart'; // Import FirestoreService

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  UserRole? _userRole; // Use UserRole enum
  bool _isLoading = false;
  String? _errorMessage;

  final FirestoreService _firestoreService = FirestoreService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<UserRole> _roles = UserRole.values; // Use UserRole enum for dropdown

  @override
  void initState() {
    super.initState();
    _prefillProfile();
  }

  Future<void> _prefillProfile() async {
    final User? firebaseUser = _auth.currentUser;
    if (firebaseUser != null) {
      setState(() {
        _isLoading = true;
      });
      try {
        final UserProfile? userProfile = await _firestoreService.getUserProfile(firebaseUser.uid);
        if (userProfile != null) {
          _nameController.text = userProfile.name;
          _cityController.text = userProfile.city;
          _whatsappController.text = userProfile.whatsappNumber;
          _emailController.text = userProfile.email ?? '';
          _userRole = userProfile.userRole;
        } else {
          // If no existing profile, try to prefill with Firebase Auth data
          _whatsappController.text = firebaseUser.phoneNumber ?? '';
          _emailController.text = firebaseUser.email ?? '';
        }
      } catch (e) {
        _errorMessage = 'Error loading profile: $e';
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final User? firebaseUser = _auth.currentUser;
    if (firebaseUser == null) {
      setState(() {
        _errorMessage = 'User not logged in.';
        _isLoading = false;
      });
      return;
    }

    if (_userRole == null) {
      setState(() {
        _errorMessage = 'Please select your role.';
        _isLoading = false;
      });
      return;
    }

    try {
      final UserProfile userProfile = UserProfile(
        uid: firebaseUser.uid,
        name: _nameController.text.trim(),
        city: _cityController.text.trim(),
        whatsappNumber: _whatsappController.text.trim(),
        email: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
        userRole: _userRole!,
        phoneNumber: firebaseUser.phoneNumber,
        profileCompleted: true,
        createdAt: DateTime.now(), // Will be merged with existing or set for new
      );

      await _firestoreService.updateUserProfile(userProfile); // Use update for existing or create if not exists (merge true)

      if (mounted) {
        context.go('/request_permissions');
      }
    } on FirebaseException catch (e) {
      setState(() {
        _errorMessage = 'Failed to save profile: ${e.message}';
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
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _whatsappController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
      ),
      body: _isLoading && _nameController.text.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'Tell us a bit about yourself to get started.',
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 30),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: const Icon(Icons.person),
                          hintText: 'John Doe',
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your full name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _cityController,
                        decoration: InputDecoration(
                          labelText: 'City',
                          prefixIcon: const Icon(Icons.location_city),
                          hintText: 'Mumbai',
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your city';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _whatsappController,
                        decoration: InputDecoration(
                          labelText: 'WhatsApp Number',
                          prefixIcon: const Icon(Icons.chat),
                          hintText: 'e.g., +91 9876543210',
                        ),
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your WhatsApp number';
                          }
                          if (!RegExp(r'^\+\d{1,3}\s?\d{10}$').hasMatch(value)) {
                            return 'Enter a valid WhatsApp number with country code (e.g., +91 9876543210)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: 'Email Address (Optional)',
                          prefixIcon: const Icon(Icons.email),
                          hintText: 'john.doe@example.com',
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value != null && value.isNotEmpty && !RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(value)) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<UserRole>(
                        initialValue: _userRole,
                        decoration: InputDecoration(
                          labelText: 'I am a...',
                          prefixIcon: const Icon(Icons.work),
                        ),
                        hint: const Text('Select your role'),
                        items: _roles.map((UserRole role) {
                          return DropdownMenuItem<UserRole>(
                            value: role,
                            child: Text(role.toString().split('.').last, style: GoogleFonts.openSans()),
                          );
                        }).toList(),
                        onChanged: (UserRole? newValue) {
                          setState(() {
                            _userRole = newValue; // Update _userRole
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Please select your role';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 30),
                      if (_errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                              onPressed: _saveProfile,
                              child: const Text('Complete Profile'),
                            ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
