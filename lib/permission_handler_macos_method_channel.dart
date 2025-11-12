import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';

/// macOS implementation of [PermissionHandlerPlatform] using method channels.
class MethodChannelPermissionHandlerMacos extends PermissionHandlerPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('flutter.baseflow.com/permissions/methods');

  @override
  Future<PermissionStatus> checkPermissionStatus(Permission permission) async {
    final int status = await methodChannel.invokeMethod(
      'checkPermissionStatus',
      permission.value,
    );
    return PermissionStatus.values[status];
  }

  @override
  Future<ServiceStatus> checkServiceStatus(Permission permission) async {
    final int status = await methodChannel.invokeMethod(
      'checkServiceStatus',
      permission.value,
    );
    return ServiceStatus.values[status];
  }

  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async {
    final List<int> permissionValues =
        permissions.map((permission) => permission.value).toList();

    final Map<int, int> status = Map<int, int>.from(
      await methodChannel.invokeMethod(
        'requestPermissions',
        permissionValues,
      ),
    );

    return status.map(
      (key, value) => MapEntry(
        Permission.byValue(key),
        PermissionStatus.values[value],
      ),
    );
  }

  @override
  Future<bool> openAppSettings() async {
    final bool hasOpened = await methodChannel.invokeMethod('openAppSettings');
    return hasOpened;
  }

  @override
  Future<bool> shouldShowRequestPermissionRationale(Permission permission) async {
    // macOS doesn't have the concept of permission rationale like Android
    return false;
  }
}
