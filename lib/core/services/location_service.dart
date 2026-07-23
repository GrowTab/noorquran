import 'package:geolocator/geolocator.dart';

/// Thin wrapper over `geolocator` for GPS location used by Prayer Times
/// and Qibla. Falls back to the device's last-known location when a fresh
/// fix cannot be obtained (e.g. indoors, or permission just granted).
class LocationService {
  const LocationService();

  Future<bool> isLocationServiceEnabled() => Geolocator.isLocationServiceEnabled();

  Future<LocationPermission> checkPermission() => Geolocator.checkPermission();

  Future<LocationPermission> requestPermission() => Geolocator.requestPermission();

  /// Returns `true` if location permission is granted (while-in-use or always).
  Future<bool> ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always || permission == LocationPermission.whileInUse;
  }

  /// Fresh GPS fix, falling back to the last-known position if a fresh fix
  /// fails (timeout, indoors, etc). Returns `null` if neither is available.
  Future<Position?> getCurrentPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 10)),
      );
    } catch (_) {
      return Geolocator.getLastKnownPosition();
    }
  }
}
