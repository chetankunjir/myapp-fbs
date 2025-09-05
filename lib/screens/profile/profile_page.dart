import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/models/user_model.dart';
import 'package:myapp/services/firestore_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();
  UserProfile? _userProfile;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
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
      final userProfile = await _firestoreService.getUserProfile(user.uid);
      setState(() {
        _userProfile = userProfile;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load profile: $e';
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
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _userProfile == null
                ? null
                : () async {
                    await context.push(
                      '/profile/edit',
                      extra: _userProfile,
                    ); // Pass userProfile as extra
                    _fetchUserProfile(); // Refresh profile after editing
                  },
            tooltip: 'Edit Profile',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(child: Text(_errorMessage!))
          : _userProfile == null
          ? const Center(child: Text('No profile data found.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Center(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Theme.of(context).colorScheme.primary
                          .withAlpha(
                            (255 * 0.2).round(),
                          ), // Replaced withOpacity
                      child: Icon(
                        Icons.person,
                        size: 60,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildProfileDetail(
                    context,
                    Icons.person,
                    'Name',
                    _userProfile!.name,
                  ),
                  _buildProfileDetail(
                    context,
                    Icons.email,
                    'Email',
                    _userProfile!.email ?? 'Not provided',
                  ),
                  _buildProfileDetail(
                    context,
                    Icons.phone_android,
                    'WhatsApp Number',
                    _userProfile!.whatsappNumber,
                  ),
                  _buildProfileDetail(
                    context,
                    Icons.location_city,
                    'City',
                    _userProfile!.city,
                  ),
                  _buildProfileDetail(
                    context,
                    Icons.work,
                    'Role',
                    _userProfile!.userRole.name.toUpperCase(),
                  ),
                  _buildProfileDetail(
                    context,
                    Icons.phone,
                    'Mobile Number (Login)',
                    _userProfile!.phoneNumber ?? 'N/A',
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'Your Activity',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Divider(),
                  _buildActivityTile(
                    context,
                    Icons.visibility,
                    'Properties Viewed',
                    'Viewed properties list',
                    () {
                      // TODO: Navigate to properties viewed screen
                    },
                  ),
                  _buildActivityTile(
                    context,
                    Icons.favorite,
                    'Favorites',
                    'Your saved properties',
                    () {
                      // TODO: Navigate to favorites screen
                    },
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'Subscription & Payments',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Divider(),
                  _buildActivityTile(
                    context,
                    Icons.card_membership,
                    'Subscription Status',
                    'Manage your plans',
                    () {
                      // TODO: Navigate to subscription status screen
                    },
                  ),
                  _buildActivityTile(
                    context,
                    Icons.history,
                    'Transaction History',
                    'View past payments',
                    () {
                      // TODO: Navigate to transaction history screen
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileDetail(
    BuildContext context,
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: Colors.grey[600]),
              ),
              const SizedBox(height: 4),
              Text(value, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivityTile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 2,
      child: ListTile(
        leading: Icon(
          icon,
          size: 28,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 18,
          color: Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }
}
