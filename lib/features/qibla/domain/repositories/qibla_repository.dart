import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/qibla_direction.dart';

abstract class QiblaRepository {

  Future<Either<Failure, QiblaDirection>> getQiblaDirection({
    required double latitude,
    required double longitude,
  });
}
