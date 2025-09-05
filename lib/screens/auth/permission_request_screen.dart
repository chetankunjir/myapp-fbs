import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_fonts/google_fonts.dart'; // Added import

class PermissionRequestScreen extends StatefulWidget {
  // Renamed class
  const PermissionRequestScreen({super.key});

  @override
  State<PermissionRequestScreen> createState() =>
      _PermissionRequestScreenState();
}

class _PermissionRequestScreenState extends State<PermissionRequestScreen> {
  bool _locationGranted = false;
  bool _notificationGranted = false;
  bool _mediaGranted = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkPermissionsStatus();
  }

  Future<void> _checkPermissionsStatus() async {
    final statusLocation = await Permission.locationWhenInUse.status;
    final statusNotification = await Permission.notification.status;
    final statusMedia = await Permission.photos.status;

    setState(() {
      _locationGranted = statusLocation.isGranted;
      _notificationGranted = statusNotification.isGranted;
      _mediaGranted = statusMedia.isGranted;
    });
  }

  Future<void> _requestPermission(
    Permission permission,
    Function(bool) onStatusChanged,
  ) async {
    setState(() {
      _isLoading = true;
    });
    final status = await permission.request();
    if (mounted) {
      setState(() {
        onStatusChanged(status.isGranted);
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App Permissions')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'PropertyGuru requires certain permissions to function effectively. Please grant the following:',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            _buildPermissionTile(
              title: 'Location',
              icon: Icons.location_on,
              isGranted: _locationGranted,
              onTap: () => _requestPermission(
                Permission.locationWhenInUse,
                (granted) => _locationGranted = granted,
              ),
            ),
            const SizedBox(height: 15),
            _buildPermissionTile(
              title: 'Notifications',
              icon: Icons.notifications_active,
              isGranted: _notificationGranted,
              onTap: () => _requestPermission(
                Permission.notification,
                (granted) => _notificationGranted = granted,
              ),
            ),
            const SizedBox(height: 15),
            _buildPermissionTile(
              title: 'Media Access',
              icon: Icons.photo_library,
              isGranted: _mediaGranted,
              onTap: () => _requestPermission(
                Permission.photos,
                (granted) => _mediaGranted = granted,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed:
                  (_locationGranted && _notificationGranted && _mediaGranted) &&
                      !_isLoading
                  ? () => context.go('/home')
                  : null,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Continue to Home'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => context.go('/home'), // Allow skipping for now
              child: const Text('Skip for now'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionTile({
    required String title,
    required IconData icon,
    required bool isGranted,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: GoogleFonts.poppins()),
        trailing: isGranted
            ? const Icon(Icons.check_circle, color: Colors.green)
            : ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isGranted
                      ? Colors.grey
                      : Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Grant'),
              ),
        tileColor: isGranted
            ? Colors.green.withAlpha((255 * 0.05).round())
            : null, // Fixed withOpacity
      ),
    );
  }
}
