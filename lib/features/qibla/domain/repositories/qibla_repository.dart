import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/qibla_direction.dart';

abstract class QiblaRepository {
  /// Bearing + distance to the Kaaba for the given coordinates, sourced
  /// from AlAdhan's `/qibla/{lat}/{lng}` endpoint (bearing) with distance
  /// computed locally via haversine.
  Future<Either<Failure, QiblaDirection>> getQiblaDirection({
    required double latitude,
    required double longitude,
  });
}
