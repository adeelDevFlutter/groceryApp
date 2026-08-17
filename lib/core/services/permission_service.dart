// // lib/services/permission_service.dart

// import 'package:permission_handler/permission_handler.dart' as permission;

// class PermissionService {
//   static Future<bool> requestMicrophonePermission() async {
//     final status = await permission.Permission.microphone.request();
//     return status.isGranted;
//   }
  
//   static Future<bool> checkMicrophonePermission() async {
//     final status = await permission.Permission.microphone.status;
//     return status.isGranted;
//   }
  
//   static Future<bool> isPermissionPermanentlyDenied() async {
//     final status = await permission.Permission.microphone.status;
//     return status.isPermanentlyDenied;
//   }
  
//   static Future<void> openAppSettings() async {
//     await permission.openAppSettings();
//   }
// }





// lib/services/permission_service.dart

import 'package:get_storage/get_storage.dart';
import 'package:permission_handler/permission_handler.dart' as permission;

class PermissionService {
  static const _askedKey = 'mic_permission_asked';

  static Future<bool> requestMicrophonePermission() async {
    final status = await permission.Permission.microphone.request();
    return status.isGranted;
  }

  static Future<bool> checkMicrophonePermission() async {
    final status = await permission.Permission.microphone.status;
    return status.isGranted;
  }

  static Future<bool> isPermissionPermanentlyDenied() async {
    final status = await permission.Permission.microphone.status;
    return status.isPermanentlyDenied;
  }

  static Future<void> openAppSettings() async {
    await permission.openAppSettings();
  }

  // ✅ Tracks whether we've already asked once (first install/launch)
  static bool get hasAskedBefore =>
      GetStorage().read<bool>(_askedKey) ?? false;

  static Future<void> markAsked() async {
    await GetStorage().write(_askedKey, true);
  }

  // ✅ Call this ONCE on first app launch. Requests mic permission
  // only if we've never asked before — never nags on every launch.
  static Future<void> requestOnFirstLaunch() async {
    if (hasAskedBefore) return;
    await requestMicrophonePermission();
    await markAsked();
  }
}