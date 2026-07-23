import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/qibla_direction.dart';
import '../../domain/repositories/qibla_repository.dart';
import '../datasources/qibla_remote_datasource.dart';

class QiblaRepositoryImpl implements QiblaRepository {
  final QiblaRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  const QiblaRepositoryImpl({required this.remoteDataSource, required this.networkInfo});

  @override
  Future<Either<Failure, QiblaDirection>> getQiblaDirection({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final direction = await remoteDataSource.getQiblaDirection(latitude: latitude, longitude: longitude);
      return Right(direction);
    } on ServerException catch (e) {
      final isOffline = !await networkInfo.isConnected;
      return Left(isOffline ? const NetworkFailure('No internet connection.') : ServerFailure(e.message));
    } on ParsingException catch (e) {
      return Left(ParsingFailure(e.message));
    }
  }
}
