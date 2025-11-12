import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler_macos/permission_handler_macos_method_channel.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MethodChannelPermissionHandlerMacos platform = MethodChannelPermissionHandlerMacos();
  const MethodChannel channel = MethodChannel('flutter.baseflow.com/permissions/methods');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'checkPermissionStatus':
            return PermissionStatus.granted.index;
          case 'requestPermissions':
            final List<int> permissions = List<int>.from(methodCall.arguments as List);
            final Map<int, int> result = {};
            for (var p in permissions) {
              result[p] = PermissionStatus.granted.index;
            }
            return result;
          case 'openAppSettings':
            return true;
          default:
            return null;
        }
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('checkPermissionStatus', () async {
    expect(
      await platform.checkPermissionStatus(Permission.camera),
      PermissionStatus.granted,
    );
  });

  test('requestPermissions', () async {
    final result = await platform.requestPermissions([Permission.camera, Permission.microphone]);
    expect(result[Permission.camera], PermissionStatus.granted);
    expect(result[Permission.microphone], PermissionStatus.granted);
  });

  test('openAppSettings', () async {
    expect(await platform.openAppSettings(), true);
  });
}
