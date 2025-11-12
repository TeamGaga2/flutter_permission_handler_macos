import Cocoa
import FlutterMacOS
import AVFoundation
import Photos
import Contacts
import EventKit
import CoreLocation
import UserNotifications

public class PermissionHandlerMacosPlugin: NSObject, FlutterPlugin {
    private var locationManager: CLLocationManager?
    private var locationPermissionCallbacks: [FlutterResult] = []
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "flutter.baseflow.com/permissions/methods",
            binaryMessenger: registrar.messenger
        )
        let instance = PermissionHandlerMacosPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "checkPermissionStatus":
            guard let permission = call.arguments as? Int else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "Permission value is required", details: nil))
                return
            }
            checkPermissionStatus(permission: permission, result: result)
            
        case "checkServiceStatus":
            guard let permission = call.arguments as? Int else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "Permission value is required", details: nil))
                return
            }
            checkServiceStatus(permission: permission, result: result)
            
        case "requestPermissions":
            guard let permissions = call.arguments as? [Int] else {
                result(FlutterError(code: "INVALID_ARGUMENTS", message: "Permissions list is required", details: nil))
                return
            }
            requestPermissions(permissions: permissions, result: result)
            
        case "openAppSettings":
            openAppSettings(result: result)

        case "openAppSettingsPage":
            if let args = call.arguments as? [String: Any] {
                let permission = args["permission"] as? Int
                openAppSettingsPage(permission: permission, result: result)
            } else {
                openAppSettingsPage(permission: nil, result: result)
            }
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    private func checkPermissionStatus(permission: Int, result: @escaping FlutterResult) {
        let status = getPermissionStatus(permission: permission)
        result(status.rawValue)
    }
    
    private func checkServiceStatus(permission: Int, result: @escaping FlutterResult) {
        let status = getServiceStatus(permission: permission)
        result(status.rawValue)
    }
    
    private func requestPermissions(permissions: [Int], result: @escaping FlutterResult) {
        var statusMap: [Int: Int] = [:]
        let group = DispatchGroup()
        
        for permission in permissions {
            group.enter()
            requestPermission(permission: permission) { status in
                statusMap[permission] = status.rawValue
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            result(statusMap)
        }
    }
    
    private func openAppSettings(result: @escaping FlutterResult) {
        result(false)
    }

    private func openAppSettingsPage(permission: Int?, result: @escaping FlutterResult) {
        let urlString: String

        if let permission = permission {
            urlString = getSettingsUrlForPermission(permission: permission)
        } else {
            urlString = "x-apple.systempreferences:com.apple.preference"
        }

        if let url = URL(string: urlString) {
            NSWorkspace.shared.open(url)
            result(true)
        } else {
            result(false)
        }
    }
    
    private func getSettingsUrlForPermission(permission: Int) -> String {
        switch permission {
        case 0, 36, 37: // calendar, calendarWriteOnly, calendarFullAccess
            return "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars"
        case 1: // camera
            return "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera"
        case 2: // contacts
            return "x-apple.systempreferences:com.apple.preference.security?Privacy_Contacts"
        case 3, 4, 5: // location, locationAlways, locationWhenInUse
            return "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices"
        case 7: // microphone
            return "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone"
        case 9, 10: // photos, photosAddOnly
            return "x-apple.systempreferences:com.apple.preference.security?Privacy_Photos"
        case 11: // reminders
            return "x-apple.systempreferences:com.apple.preference.security?Privacy_Reminders"
        case 17: // notification
            if let bundleIdentifier = Bundle.main.bundleIdentifier {
                return "x-apple.systempreferences:com.apple.preference.notifications?\(bundleIdentifier)"
            } else {
                return "x-apple.systempreferences:com.apple.preference.notifications"
            }
        case 38: // assistant (Siri)
            return "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        default:
            return "x-apple.systempreferences:com.apple.preference.security"
        }
    }
    
    // MARK: - Permission Status Helpers
    
    private func getPermissionStatus(permission: Int) -> PermissionStatus {
        switch permission {
        case 0: // calendar (deprecated, same as calendarFullAccess)
            return getCalendarPermissionStatus()
        case 1: // camera
            return getCameraPermissionStatus()
        case 2: // contacts
            return getContactsPermissionStatus()
        case 3, 4, 5: // location, locationAlways, locationWhenInUse
            return getLocationPermissionStatus()
        case 6: // mediaLibrary
            return getMediaLibraryPermissionStatus()
        case 7: // microphone
            return getMicrophonePermissionStatus()
        case 9: // photos
            return getPhotosPermissionStatus()
        case 10: // photosAddOnly
            return getPhotosPermissionStatus()
        case 11: // reminders
            return getRemindersPermissionStatus()
        case 17: // notification
            return getNotificationPermissionStatus()
        case 25: // appTrackingTransparency
            return getTrackingPermissionStatus()
        case 36: // calendarWriteOnly
            return getCalendarPermissionStatus()
        case 37: // calendarFullAccess
            return getCalendarPermissionStatus()
        case 38: // assistant (Siri)
            return getAssistantPermissionStatus()
        case 39: // backgroundRefresh
            return getBackgroundRefreshPermissionStatus()
        default:
            return .denied
        }
    }
    
    private func getServiceStatus(permission: Int) -> ServiceStatus {
        switch permission {
        case 3, 4, 5: // location permissions
            return getLocationServiceStatus()
        default:
            return .notApplicable
        }
    }
    
    // MARK: - Individual Permission Checks
    
    private func getCameraPermissionStatus() -> PermissionStatus {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            return .granted
        case .denied:
            return .denied
        case .restricted:
            return .restricted
        case .notDetermined:
            return .denied
        @unknown default:
            return .denied
        }
    }
    
    private func getMicrophonePermissionStatus() -> PermissionStatus {
        let status = AVCaptureDevice.authorizationStatus(for: .audio)
        switch status {
        case .authorized:
            return .granted
        case .denied:
            return .denied
        case .restricted:
            return .restricted
        case .notDetermined:
            return .denied
        @unknown default:
            return .denied
        }
    }
    
    private func getPhotosPermissionStatus() -> PermissionStatus {
        if #available(macOS 10.14, *) {
            let status = PHPhotoLibrary.authorizationStatus()
            switch status {
            case .authorized:
                return .granted
            case .denied:
                return .denied
            case .restricted:
                return .restricted
            case .notDetermined:
                return .denied
            case .limited:
                return .limited
            @unknown default:
                return .denied
            }
        } else {
            return .denied
        }
    }
    
    private func getContactsPermissionStatus() -> PermissionStatus {
        let status = CNContactStore.authorizationStatus(for: .contacts)
        switch status {
        case .authorized:
            return .granted
        case .denied:
            return .denied
        case .restricted:
            return .restricted
        case .notDetermined:
            return .denied
        @unknown default:
            return .denied
        }
    }
    
    private func getCalendarPermissionStatus() -> PermissionStatus {
        let status = EKEventStore.authorizationStatus(for: .event)
        switch status {
        case .authorized:
            return .granted
        case .denied:
            return .denied
        case .restricted:
            return .restricted
        case .notDetermined:
            return .denied
        @unknown default:
            return .denied
        }
    }
    
    private func getRemindersPermissionStatus() -> PermissionStatus {
        let status = EKEventStore.authorizationStatus(for: .reminder)
        switch status {
        case .authorized:
            return .granted
        case .denied:
            return .denied
        case .restricted:
            return .restricted
        case .notDetermined:
            return .denied
        @unknown default:
            return .denied
        }
    }
    
    private func getLocationPermissionStatus() -> PermissionStatus {
        if #available(macOS 11.0, *) {
            let manager = CLLocationManager()
            let status = manager.authorizationStatus
            
            switch status {
            case .authorizedAlways:
                return .granted
            case .denied:
                return .denied
            case .restricted:
                return .restricted
            case .notDetermined:
                return .denied
            @unknown default:
                return .denied
            }
        } else {
            // For macOS 10.15 and below, use the class method
            let status = CLLocationManager.authorizationStatus()
            switch status {
            case .authorizedAlways:
                return .granted
            case .denied:
                return .denied
            case .restricted:
                return .restricted
            case .notDetermined:
                return .denied
            @unknown default:
                return .denied
            }
        }
    }
    
    private func getLocationServiceStatus() -> ServiceStatus {
        if CLLocationManager.locationServicesEnabled() {
            return .enabled
        } else {
            return .disabled
        }
    }
    
    private func getNotificationPermissionStatus() -> PermissionStatus {
        var status: PermissionStatus = .denied
        let semaphore = DispatchSemaphore(value: 0)
        
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized:
                status = .granted
            case .denied:
                status = .denied
            case .notDetermined:
                status = .denied
            case .provisional:
                status = .provisional
            case .ephemeral:
                status = .granted
            @unknown default:
                status = .denied
            }
            semaphore.signal()
        }
        
        semaphore.wait()
        return status
    }
    
    private func getMediaLibraryPermissionStatus() -> PermissionStatus {
        // macOS doesn't have Apple Music/Media Library permission like iOS
        return .denied
    }
    
    @available(macOS 10.14, *)
    private func getTrackingPermissionStatus() -> PermissionStatus {
        // App Tracking Transparency is iOS only
        return .denied
    }
    
    private func getAssistantPermissionStatus() -> PermissionStatus {
        // Siri permission check - macOS doesn't have direct API
        return .denied
    }
    
    private func getBackgroundRefreshPermissionStatus() -> PermissionStatus {
        // Background refresh is iOS only
        return .granted // macOS apps can run in background by default
    }
    
    // MARK: - Permission Requests
    
    private func requestPermission(permission: Int, completion: @escaping (PermissionStatus) -> Void) {
        switch permission {
        case 0: // calendar (deprecated)
            requestCalendarPermission(completion: completion)
        case 1: // camera
            requestCameraPermission(completion: completion)
        case 2: // contacts
            requestContactsPermission(completion: completion)
        case 3, 4, 5: // location
            requestLocationPermission(completion: completion)
        case 6: // mediaLibrary
            completion(.denied) // Not supported on macOS
        case 7: // microphone
            requestMicrophonePermission(completion: completion)
        case 9: // photos
            requestPhotosPermission(completion: completion)
        case 10: // photosAddOnly
            requestPhotosPermission(completion: completion)
        case 11: // reminders
            requestRemindersPermission(completion: completion)
        case 17: // notification
            requestNotificationPermission(completion: completion)
        case 25: // appTrackingTransparency
            completion(.denied) // iOS only
        case 36: // calendarWriteOnly
            requestCalendarPermission(completion: completion)
        case 37: // calendarFullAccess
            requestCalendarPermission(completion: completion)
        case 38: // assistant
            completion(.denied) // No direct API on macOS
        case 39: // backgroundRefresh
            completion(.granted) // macOS apps can run in background
        default:
            completion(.denied)
        }
    }
    
    private func requestCameraPermission(completion: @escaping (PermissionStatus) -> Void) {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async {
                completion(granted ? .granted : .denied)
            }
        }
    }
    
    private func requestMicrophonePermission(completion: @escaping (PermissionStatus) -> Void) {
        AVCaptureDevice.requestAccess(for: .audio) { granted in
            DispatchQueue.main.async {
                completion(granted ? .granted : .denied)
            }
        }
    }
    
    private func requestPhotosPermission(completion: @escaping (PermissionStatus) -> Void) {
        if #available(macOS 10.14, *) {
            PHPhotoLibrary.requestAuthorization { status in
                DispatchQueue.main.async {
                    switch status {
                    case .authorized:
                        completion(.granted)
                    case .denied:
                        completion(.denied)
                    case .restricted:
                        completion(.restricted)
                    case .limited:
                        completion(.limited)
                    case .notDetermined:
                        completion(.denied)
                    @unknown default:
                        completion(.denied)
                    }
                }
            }
        } else {
            completion(.denied)
        }
    }
    
    private func requestContactsPermission(completion: @escaping (PermissionStatus) -> Void) {
        let store = CNContactStore()
        store.requestAccess(for: .contacts) { granted, error in
            DispatchQueue.main.async {
                if error != nil {
                    completion(.denied)
                } else {
                    completion(granted ? .granted : .denied)
                }
            }
        }
    }
    
    private func requestCalendarPermission(completion: @escaping (PermissionStatus) -> Void) {
        let eventStore = EKEventStore()
        eventStore.requestAccess(to: .event) { granted, error in
            DispatchQueue.main.async {
                if error != nil {
                    completion(.denied)
                } else {
                    completion(granted ? .granted : .denied)
                }
            }
        }
    }
    
    private func requestRemindersPermission(completion: @escaping (PermissionStatus) -> Void) {
        let eventStore = EKEventStore()
        eventStore.requestAccess(to: .reminder) { granted, error in
            DispatchQueue.main.async {
                if error != nil {
                    completion(.denied)
                } else {
                    completion(granted ? .granted : .denied)
                }
            }
        }
    }
    
    private func requestLocationPermission(completion: @escaping (PermissionStatus) -> Void) {
        // Note: macOS location permission needs to be handled differently
        // For simplicity, we'll just return the current status
        completion(getLocationPermissionStatus())
    }
    
    private func requestNotificationPermission(completion: @escaping (PermissionStatus) -> Void) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if error != nil {
                    completion(.denied)
                } else {
                    completion(granted ? .granted : .denied)
                }
            }
        }
    }
}

// MARK: - Enums

enum PermissionStatus: Int {
    case denied = 0
    case granted = 1
    case restricted = 2
    case limited = 3
    case permanentlyDenied = 4
    case provisional = 5
}

enum ServiceStatus: Int {
    case notApplicable = 0
    case disabled = 1
    case enabled = 2
}
