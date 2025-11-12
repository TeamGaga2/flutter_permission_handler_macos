import 'package:flutter/services.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';

import 'permission_handler_macos_method_channel.dart';

/// macOS implementation of the permission_handler plugin.
class PermissionHandlerMacOS {
  static const MethodChannel _channel = MethodChannel('flutter.baseflow.com/permissions/methods');

  static void registerWith() {
    PermissionHandlerPlatform.instance = MethodChannelPermissionHandlerMacos();
  }

  /// Opens a specific settings page on macOS.
  /// 
  /// You can specify either a [permission] to automatically open the correct
  /// settings page, or a [settingsUrl] for a custom settings page.
  /// Use the predefined URLs from [MacOSSettings] for common settings pages.
  /// 
  /// If neither is provided, it will open the app's notification settings.
  /// 
  /// Example:
  /// ```dart
  /// // Open app notification settings (default)
  /// await PermissionHandlerMacOS.openAppSettings();
  /// 
  /// // Open settings for a specific permission
  /// await PermissionHandlerMacOS.openAppSettings(
  ///   permission: Permission.camera,
  /// );
  /// 
  /// // Open camera privacy settings using URL
  /// await PermissionHandlerMacOS.openAppSettings(
  ///   settingsUrl: MacOSSettings.camera,
  /// );
  /// ```
  static Future<bool> openAppSettings({
    Permission? permission,
  }) async {
    try {
      final Map<String, dynamic> args = {};
      if (permission != null) {
        args['permission'] = permission.value;
      }
      final bool hasOpened = await _channel.invokeMethod(
        'openAppSettingsPage',
        args.isEmpty ? null : args,
      );
      return hasOpened;
    } catch (e) {
      return false;
    }
  }
}
