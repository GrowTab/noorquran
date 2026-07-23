import 'package:permission_handler/permission_handler.dart';

/// Thin wrapper around `permission_handler`'s microphone permission calls,
/// mirroring the check-then-request-if-denied shape of [LocationService]'s
/// `ensurePermission()` so voice recognition follows the same convention as
/// the app's other runtime-permission flow.
class MicrophonePermissionService {
  const MicrophonePermissionService();

  Future<PermissionStatus> checkPermission() => Permission.microphone.status;

  Future<PermissionStatus> requestPermission() => Permission.microphone.request();

  /// Returns `true` if microphone permission is granted, requesting it first
  /// if it hasn't been decided yet or was previously denied (not permanently).
  Future<bool> ensurePermission() async {
    var status = await Permission.microphone.status;
    if (status.isDenied) {
      status = await Permission.microphone.request();
    }
    return status.isGranted;
  }

  Future<bool> get isPermanentlyDenied async => (await Permission.microphone.status).isPermanentlyDenied;

  Future<bool> openSettings() => openAppSettings();
}
