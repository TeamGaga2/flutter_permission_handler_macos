# permission_handler_macos Example

This example demonstrates how to use the permission_handler_macos plugin on macOS.

## Features Demonstrated

- Check permission status for various permissions
- Request permissions
- Open app settings
- Handle permission states (granted, denied, permanently denied, restricted, limited)

## Supported Permissions

The example app demonstrates the following permissions:

- **Camera** - Access to camera
- **Microphone** - Access to microphone
- **Photos** - Access to photo library
- **Contacts** - Access to contacts
- **Calendar** - Access to calendar events
- **Reminders** - Access to reminders
- **Location** - Access to device location

## Setup

Before running the example, make sure you have added the required privacy descriptions in `macos/Runner/Info.plist`. These are already configured in this example.

## Running the Example

1. Navigate to the example directory:
   ```bash
   cd example
   ```

2. Get dependencies:
   ```bash
   flutter pub get
   ```

3. Run on macOS:
   ```bash
   flutter run -d macos
   ```

## Usage

The example app provides a simple UI where you can:

1. **View Permission Status** - See the current status of each permission
2. **Request Permission** - Click the "Request" button to request a permission
3. **Refresh** - Use the refresh icon in the app bar to update all permission statuses
4. **Open Settings** - Click the floating action button to open system preferences

## Understanding Permission States

- **Not Asked** - Permission has not been requested yet
- **Granted** - Permission has been granted
- **Denied** - Permission has been denied by the user
- **Permanently Denied** - Permission has been denied and cannot be requested again (user must enable in settings)
- **Restricted** - Permission is restricted (usually by parental controls or MDM)
- **Limited** - Permission has been granted with limitations (e.g., limited photo access)

## Notes

- On macOS, some permissions may require additional entitlements
- The first time you request a permission, macOS will show a system dialog
- If a permission is permanently denied, you'll see a dialog suggesting to open system preferences
- Location permissions work differently on macOS compared to iOS

## Troubleshooting

If permissions are not working:

1. Make sure all required privacy descriptions are in `Info.plist`
2. Check that you're running on a real macOS device (not simulator issues)
3. Try resetting permissions in System Preferences > Security & Privacy
4. Clean and rebuild the app: `flutter clean && flutter pub get && flutter run -d macos`

