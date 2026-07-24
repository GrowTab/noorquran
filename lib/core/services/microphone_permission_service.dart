import 'package:permission_handler/permission_handler.dart';

class MicrophonePermissionService {
  const MicrophonePermissionService();

  Future<PermissionStatus> checkPermission() => Permission.microphone.status;

  Future<PermissionStatus> requestPermission() => Permission.microphone.request();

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
