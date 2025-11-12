import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';

import 'permission_handler_macos_method_channel.dart';

/// macOS implementation of the permission_handler plugin.
class PermissionHandlerMacOS {
  static void registerWith() {
    PermissionHandlerPlatform.instance = MethodChannelPermissionHandlerMacos();
  }
}
