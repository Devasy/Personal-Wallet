import 'package:permission_handler/permission_handler.dart';
import '../utils/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SmsPermissionService {
  static const String _permissionGrantedKey = 'sms_permission_granted';
  static const String _permissionRequestedKey = 'sms_permission_requested';

  /// Check if SMS permission is granted
  Future<bool> hasPermission() async {
    final status = await Permission.sms.status;
    return status.isGranted;
  }

  /// Request SMS permission from user
  Future<bool> requestPermission() async {
    try {
      final status = await Permission.sms.request();
      final granted = status.isGranted;

      // Store permission status
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_permissionGrantedKey, granted);
      await prefs.setBool(_permissionRequestedKey, true);

      return granted;
    } catch (e) {
      AppLogger.debug('Error requesting SMS permission: $e');
      return false;
    }
  }

  /// Check if permission was previously requested
  Future<bool> wasPermissionRequested() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_permissionRequestedKey) ?? false;
  }

  /// Check if permission was previously granted
  Future<bool> wasPermissionGranted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_permissionGrantedKey) ?? false;
  }

  /// Check if we should show permission rationale
  Future<bool> shouldShowRationale() async {
    final status = await Permission.sms.status;
    return status.isPermanentlyDenied || status.isDenied;
  }

  /// Open app settings for manual permission grant
  Future<bool> openAppSettings() async {
    return await openAppSettings();
  }

  /// Get current permission status with detailed info
  Future<Map<String, dynamic>> getPermissionStatus() async {
    final status = await Permission.sms.status;
    final wasRequested = await wasPermissionRequested();
    final wasGranted = await wasPermissionGranted();

    return {
      'isGranted': status.isGranted,
      'isDenied': status.isDenied,
      'isPermanentlyDenied': status.isPermanentlyDenied,
      'isRestricted': status.isRestricted,
      'wasRequested': wasRequested,
      'wasGranted': wasGranted,
      'shouldShowRationale': await shouldShowRationale(),
    };
  }

  /// Reset permission tracking (for testing)
  Future<void> resetPermissionTracking() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_permissionGrantedKey);
    await prefs.remove(_permissionRequestedKey);
  }
}
