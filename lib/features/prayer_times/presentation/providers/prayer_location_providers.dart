import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/location_service.dart';
import '../../data/prayer_times_di.dart';
import '../../domain/entities/location_mode.dart';
import '../../domain/entities/prayer_location.dart';

final prayerLocationServiceProvider = Provider((ref) => const LocationService());

/// Resolves the active [PrayerLocation]: the saved one if present,
/// otherwise a fresh GPS fix (falling back to Makkah if both fail).
class PrayerLocationNotifier extends AsyncNotifier<PrayerLocation> {
  @override
  Future<PrayerLocation> build() async {
    final saved = ref.watch(getPrayerLocationProvider).call();
    if (saved != null) {
      if (saved.city == null || saved.city!.isEmpty) return _backfillCityCountry(saved);
      return saved;
    }
    return _resolveFromGps();
  }

  /// Older saved locations were persisted before reverse geocoding was
  /// added, so they only carry coordinates. Fill in city/country once and
  /// re-save, falling back to the coordinates unchanged if geocoding fails.
  Future<PrayerLocation> _backfillCityCountry(PrayerLocation saved) async {
    final service = ref.watch(prayerLocationServiceProvider);
    final placemark = await service.reverseGeocode(saved.latitude, saved.longitude);
    if (placemark == null || (placemark.$1 == null && placemark.$2 == null)) return saved;
    final updated = saved.copyWith(city: placemark.$1, country: placemark.$2);
    await ref.read(savePrayerLocationProvider).call(updated);
    return updated;
  }

  Future<PrayerLocation> _resolveFromGps() async {
    final service = ref.watch(prayerLocationServiceProvider);
    final hasPermission = await service.ensurePermission();
    if (hasPermission) {
      final position = await service.getCurrentPosition();
      if (position != null) {
        final placemark = await service.reverseGeocode(position.latitude, position.longitude);
        final location = PrayerLocation(
          mode: LocationMode.gps,
          latitude: position.latitude,
          longitude: position.longitude,
          city: placemark?.$1,
          country: placemark?.$2,
        );
        await ref.read(savePrayerLocationProvider).call(location);
        return location;
      }
    }
    // Fallback: Makkah, so the screen always has something to show.
    return const PrayerLocation(mode: LocationMode.manual, latitude: 21.4225, longitude: 39.8262, city: 'Makkah', country: 'Saudi Arabia');
  }

  Future<void> refreshFromGps() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_resolveFromGps);
  }

  Future<void> setManualLocation(PrayerLocation location) async {
    await ref.read(savePrayerLocationProvider).call(location);
    state = AsyncData(location);
  }
}

final prayerLocationNotifierProvider = AsyncNotifierProvider<PrayerLocationNotifier, PrayerLocation>(
  PrayerLocationNotifier.new,
);
