# permission_handler_macos

The macOS implementation of [`permission_handler`](https://pub.dev/packages/permission_handler).

## Usage

This package is the macOS implementation of the `permission_handler` plugin. It provides support for requesting and checking permissions on macOS.

### Supported Permissions

The following permissions are supported on macOS:

- Camera
- Microphone
- Photos (Photo Library)
- Contacts
- Calendar
- Reminders
- Location (basic support)

### Setup

To use this plugin, you need to add the required privacy descriptions in your macOS app's `Info.plist` file located at `macos/Runner/Info.plist`.

Add the following keys depending on which permissions you need:

```xml
<!-- Camera -->
<key>NSCameraUsageDescription</key>
<string>This app needs access to the camera.</string>

<!-- Microphone -->
<key>NSMicrophoneUsageDescription</key>
<string>This app needs access to the microphone.</string>

<!-- Photo Library -->
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs access to the photo library.</string>

<!-- Contacts -->
<key>NSContactsUsageDescription</key>
<string>This app needs access to contacts.</string>

<!-- Calendar -->
<key>NSCalendarsUsageDescription</key>
<string>This app needs access to calendars.</string>

<!-- Reminders -->
<key>NSRemindersUsageDescription</key>
<string>This app needs access to reminders.</string>

<!-- Location -->
<key>NSLocationUsageDescription</key>
<string>This app needs access to your location.</string>
```

### Example

```dart
import 'package:permission_handler/permission_handler.dart';
import 'package:permission_handler_macos/permission_handler_macos.dart';

// Check permission status
var status = await Permission.camera.status;
if (status.isDenied) {
  // Request permission
  status = await Permission.camera.request();
}

if (status.isGranted) {
  // Permission granted, proceed with camera usage
} else if (status.isPermanentlyDenied) {
  // Permission permanently denied, open app settings
  await openAppSettings();
}
```

### macOS-Specific Features

#### Opening Specific Settings Pages

On macOS, you can open specific System Preferences pages directly using the `PermissionHandlerMacOS.openAppSettings()` method.

**Method 1: Using Permission Object (Recommended)**

```dart
import 'package:permission_handler/permission_handler.dart';
import 'package:permission_handler_macos/permission_handler_macos.dart';

// Open the app's notification settings (default)
await PermissionHandlerMacOS.openAppSettings();

// Open settings for a specific permission by passing the Permission object
await PermissionHandlerMacOS.openAppSettings(permission: Permission.camera);
await PermissionHandlerMacOS.openAppSettings(permission: Permission.microphone);
await PermissionHandlerMacOS.openAppSettings(permission: Permission.photos);
await PermissionHandlerMacOS.openAppSettings(permission: Permission.contacts);
await PermissionHandlerMacOS.openAppSettings(permission: Permission.location);
```

**Note:** The `openAppSettings()` method in `PermissionHandlerMacOS` is macOS-specific and provides more flexibility than the standard `openAppSettings()` from the main `permission_handler` package. It uses a different method channel (`openAppSettingsPage`) to avoid conflicts.

### Integration with permission_handler

This plugin is automatically registered when you use the main `permission_handler` package on macOS. You don't need to manually register it.

## Features

- ✅ Check permission status
- ✅ Request permissions
- ✅ Open app settings
- ✅ Check service status (for location)
- ❌ Background location (not fully supported on macOS)

## Notes

- macOS has different permission models compared to iOS and Android
- Some permissions may require additional entitlements in your app
- Location permissions work differently on macOS and may require additional setup

## Issues and feedback

Please file issues, bugs, or feature requests in the [main permission_handler repository](https://github.com/baseflow/flutter-permission-handler/issues).

## License

See the [LICENSE](LICENSE) file.

The plugin project was generated without specifying the `--platforms` flag, no platforms are currently supported.
To add platforms, run `flutter create -t plugin --platforms <platforms> .` in this directory.
You can also find a detailed instruction on how to add platforms in the `pubspec.yaml` at https://flutter.dev/to/pubspec-plugin-platforms.
