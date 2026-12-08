import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/nearby_mosques_service.dart';
import 'qibla_providers.dart';

final nearbyMosquesServiceProvider = Provider((ref) => NearbyMosquesService());

final nearbyMosquesProvider = FutureProvider.autoDispose<List<Mosque>>((ref) async {
  final position = await ref.watch(qiblaPositionProvider.future);
  if (position == null) throw StateError('Location permission denied or unavailable.');
  final service = ref.watch(nearbyMosquesServiceProvider);
  return service.find(lat: position.latitude, lon: position.longitude);
});
