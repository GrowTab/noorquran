import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/qibla_direction.dart';
import '../repositories/qibla_repository.dart';

class GetQiblaDirection {
  final QiblaRepository repository;

  const GetQiblaDirection(this.repository);

  Future<Either<Failure, QiblaDirection>> call({required double latitude, required double longitude}) =>
      repository.getQiblaDirection(latitude: latitude, longitude: longitude);
}
