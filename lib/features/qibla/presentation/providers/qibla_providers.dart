import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/services/location_service.dart';
import '../../data/qibla_di.dart';
import '../../domain/entities/qibla_direction.dart';

final locationServiceProvider = Provider((ref) => const LocationService());

/// Device compass heading stream (degrees from true/magnetic North).
final compassHeadingProvider = StreamProvider<CompassEvent>((ref) {
  return FlutterCompass.events ?? const Stream.empty();
});

/// Current device position, used to resolve the Qibla bearing.
final qiblaPositionProvider = FutureProvider<Position?>((ref) async {
  final service = ref.watch(locationServiceProvider);
  final hasPermission = await service.ensurePermission();
  if (!hasPermission) return null;
  return service.getCurrentPosition();
});

final qiblaDirectionProvider = FutureProvider<QiblaDirection>((ref) async {
  final position = await ref.watch(qiblaPositionProvider.future);
  if (position == null) {
    throw StateError('Location permission denied or unavailable.');
  }
  final result = await ref
      .watch(getQiblaDirectionProvider)
      .call(latitude: position.latitude, longitude: position.longitude);
  return result.fold((failure) => throw failure, (direction) => direction);
});
