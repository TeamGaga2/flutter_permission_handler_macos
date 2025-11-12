import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:permission_handler_macos/permission_handler_macos.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Permission Handler macOS Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const PermissionHandlerDemo(),
    );
  }
}

class PermissionHandlerDemo extends StatefulWidget {
  const PermissionHandlerDemo({super.key});

  @override
  State<PermissionHandlerDemo> createState() => _PermissionHandlerDemoState();
}

class _PermissionHandlerDemoState extends State<PermissionHandlerDemo> {
  final Map<Permission, PermissionStatus> _permissionStatuses = {};

  final List<Permission> _permissions = [
    Permission.camera,
    Permission.microphone,
    Permission.photos,
    Permission.contacts,
    Permission.calendarFullAccess,
    Permission.reminders,
    Permission.location,
    Permission.notification,
  ];

  @override
  void initState() {
    super.initState();
    _checkAllPermissions();
  }

  Future<void> _checkAllPermissions() async {
    for (var permission in _permissions) {
      final status = await permission.status;
      setState(() {
        _permissionStatuses[permission] = status;
      });
    }
  }

  Future<void> _requestPermission(Permission permission) async {
    final status = await permission.request();
    setState(() {
      _permissionStatuses[permission] = status;
    });

    if (!mounted) return;

    if (status.isPermanentlyDenied) {
      _showPermanentlyDeniedDialog(permission);
    }
  }

  void _showPermanentlyDeniedDialog(Permission permission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Permanently Denied'),
        content: Text(
          'The ${_getPermissionName(permission)} permission has been permanently denied. '
          'Please enable it in System Preferences.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Open specific settings page for the permission using permission value
              PermissionHandlerMacOS.openAppSettings(permission: permission);
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  String _getPermissionName(Permission permission) {
    if (permission == Permission.camera) return 'Camera';
    if (permission == Permission.microphone) return 'Microphone';
    if (permission == Permission.photos) return 'Photos';
    if (permission == Permission.contacts) return 'Contacts';
    if (permission == Permission.calendarFullAccess) return 'Calendar';
    if (permission == Permission.reminders) return 'Reminders';
    if (permission == Permission.location) return 'Location';
    if (permission == Permission.notification) return 'Notification';
    return permission.toString();
  }

  IconData _getPermissionIcon(Permission permission) {
    if (permission == Permission.camera) return Icons.camera_alt;
    if (permission == Permission.microphone) return Icons.mic;
    if (permission == Permission.photos) return Icons.photo_library;
    if (permission == Permission.contacts) return Icons.contacts;
    if (permission == Permission.calendarFullAccess) return Icons.calendar_today;
    if (permission == Permission.reminders) return Icons.notifications;
    if (permission == Permission.location) return Icons.location_on;
    if (permission == Permission.notification) return Icons.notifications_active;
    return Icons.security;
  }

  Color _getStatusColor(PermissionStatus? status) {
    if (status == null) return Colors.grey;
    if (status.isGranted) return Colors.green;
    if (status.isDenied) return Colors.orange;
    if (status.isPermanentlyDenied) return Colors.red;
    if (status.isRestricted) return Colors.purple;
    if (status.isLimited) return Colors.blue;
    return Colors.grey;
  }

  String _getStatusText(PermissionStatus? status) {
    if (status == null) return 'Unknown';
    if (status.isGranted) return 'Granted';
    if (status.isDenied) return 'Denied';
    if (status.isPermanentlyDenied) return 'Permanently Denied';
    if (status.isRestricted) return 'Restricted';
    if (status.isLimited) return 'Limited';
    if (status.isProvisional) return 'Provisional';
    return 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permission Handler macOS Demo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _checkAllPermissions,
            tooltip: 'Refresh all permissions',
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _permissions.length,
        itemBuilder: (context, index) {
          final permission = _permissions[index];
          final status = _permissionStatuses[permission];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Icon(
                _getPermissionIcon(permission),
                size: 32,
                color: _getStatusColor(status),
              ),
              title: Text(
                _getPermissionName(permission),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                _getStatusText(status),
                style: TextStyle(
                  color: _getStatusColor(status),
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing: ElevatedButton(
                onPressed: status?.isGranted == true
                    ? null
                    : () => _requestPermission(permission),
                child: Text(
                  status?.isGranted == true ? 'Granted' : 'Request',
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            onPressed: () async {
              // Show settings menu
              _showSettingsMenu();
            },
            icon: const Icon(Icons.settings),
            label: const Text('Settings Menu'),
            heroTag: 'settings_menu',
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            onPressed: () async {
              await PermissionHandlerMacOS.openAppSettings();
            },
            icon: const Icon(Icons.notifications),
            label: const Text('App Settings'),
            heroTag: 'app_settings',
          ),
        ],
      ),
    );
  }

  void _showSettingsMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              'Open System Settings',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildSettingsButton(
              'Notifications',
              Icons.notifications,
              Permission.notification,
            ),
            _buildSettingsButton(
              'Camera Privacy',
              Icons.camera_alt,
              Permission.camera,
            ),
            _buildSettingsButton(
              'Microphone Privacy',
              Icons.mic,
              Permission.microphone,
            ),
            _buildSettingsButton(
              'Photos Privacy',
              Icons.photo_library,
              Permission.photos,
            ),
            _buildSettingsButton(
              'Contacts Privacy',
              Icons.contacts,
              Permission.contacts,
            ),
            _buildSettingsButton(
              'Location Services',
              Icons.location_on,
              Permission.location,
            ),
            _buildSettingsButton(
              'Security & Privacy',
              Icons.security,
              null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsButton(String label, IconData icon, Permission? permission) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.of(context).pop();
          // If permission is null, open default app settings (notifications)
          PermissionHandlerMacOS.openAppSettings(permission: permission);
        },
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }
}

