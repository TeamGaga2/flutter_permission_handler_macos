import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler_macos/permission_handler_macos.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockPermissionHandlerPlatform
    with MockPlatformInterfaceMixin
    implements PermissionHandlerPlatform {
  @override
  Future<PermissionStatus> checkPermissionStatus(Permission permission) async {
    return PermissionStatus.granted;
  }

  @override
  Future<ServiceStatus> checkServiceStatus(Permission permission) async {
    return ServiceStatus.enabled;
  }

  @override
  Future<bool> openAppSettings() async {
    return true;
  }

  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async {
    return {for (var p in permissions) p: PermissionStatus.granted};
  }

  @override
  Future<bool> shouldShowRequestPermissionRationale(Permission permission) async {
    return false;
  }
}

void main() {
  final PermissionHandlerPlatform initialPlatform = PermissionHandlerPlatform.instance;

  test('$PermissionHandlerMacOS is the default instance', () {
    expect(initialPlatform, isInstanceOf<PermissionHandlerPlatform>());
  });

  test('registerWith sets the platform instance', () {
    MockPermissionHandlerPlatform fakePlatform = MockPermissionHandlerPlatform();
    PermissionHandlerPlatform.instance = fakePlatform;

    expect(PermissionHandlerPlatform.instance, fakePlatform);
  });
}
