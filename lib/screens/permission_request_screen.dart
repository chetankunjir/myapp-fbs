import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:myapp/utils/permission_utils.dart';

class PermissionRequestScreen extends StatefulWidget {
  const PermissionRequestScreen({super.key});

  @override
  State<PermissionRequestScreen> createState() =>
      _PermissionRequestScreenState();
}

class _PermissionRequestScreenState extends State<PermissionRequestScreen> {
  Map<Permission, PermissionStatus> _permissionStatuses = {
    Permission.location: PermissionStatus.denied,
    Permission.notification: PermissionStatus.denied,
    Permission.photos: PermissionStatus.denied,
  };

  @override
  void initState() {
    super.initState();
    _checkAllPermissions();
  }

  Future<void> _checkAllPermissions() async {
    final Map<Permission, PermissionStatus> statuses = await [
      Permission.location,
      Permission.notification,
      Permission.photos,
    ].request(); // Request all at once

    setState(() {
      _permissionStatuses = statuses;
    });
  }

  Future<void> _requestPermission(Permission permission) async {
    final status = await permission.request();
    setState(() {
      _permissionStatuses[permission] = status;
    });
  }

  void _onContinue() {
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App Permissions')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'To provide you with the best experience, we need a few permissions.',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 30),
            _buildPermissionTile(
              context,
              Permission.location,
              'Location Access',
              'To show nearby properties and autofill location.',
            ),
            _buildPermissionTile(
              context,
              Permission.notification,
              'Notifications',
              'To keep you updated on new properties and offers.',
            ),
            _buildPermissionTile(
              context,
              Permission.photos,
              'Media Access',
              'To allow you to upload property images and brochures.',
            ),
            const SizedBox(height: 40),
            Center(
              child: ElevatedButton(
                onPressed: _onContinue,
                child: const Text('Continue to App'),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () => context.go('/home'), // Allow skipping for now
                child: const Text('Skip for now'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionTile(
    BuildContext context,
    Permission permission,
    String title,
    String subtitle,
  ) {
    final status = _permissionStatuses[permission];
    final isGranted = status?.isGranted ?? false;
    final isPermanentlyDenied = status?.isPermanentlyDenied ?? false;

    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: isGranted
          ? const Icon(Icons.check_circle, color: Colors.green)
          : isPermanentlyDenied
          ? IconButton(
              icon: const Icon(Icons.settings, color: Colors.red),
              onPressed: () {
                openAppSettings(); // Removed PermissionUtils.openAppSettings()
              },
              tooltip: 'Open App Settings',
            )
          : Switch(
              value: isGranted,
              onChanged: (bool value) {
                if (value) {
                  _requestPermission(permission);
                }
              },
            ),
    );
  }
}
