import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/juz_detail.dart';
import '../../domain/entities/juz_summary.dart';
import '../../domain/repositories/juz_repository.dart';
import '../datasources/juz_local_datasource.dart';
import '../datasources/juz_remote_datasource.dart';

class JuzRepositoryImpl implements JuzRepository {
  final JuzLocalDataSource localDataSource;
  final JuzRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  const JuzRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<JuzSummary>>> getAllJuz() async {
    try {
      return Right(localDataSource.getAllJuz());
    } catch (_) {
      return const Left(UnexpectedFailure('Failed to compute Juz list.'));
    }
  }

  @override
  Future<Either<Failure, JuzDetail>> getJuzDetail({
    required int juzNumber,
    required String translationEdition,
  }) async {
    try {
      final detail = await remoteDataSource.getJuzDetail(juzNumber: juzNumber, translationEdition: translationEdition);
      return Right(detail);
    } on ServerException catch (e) {
      final isOffline = !await networkInfo.isConnected;
      return Left(
        isOffline ? const NetworkFailure('No internet connection and this Juz is not cached yet.') : ServerFailure(e.message),
      );
    } on ParsingException catch (e) {
      return Left(ParsingFailure(e.message));
    }
  }
}
