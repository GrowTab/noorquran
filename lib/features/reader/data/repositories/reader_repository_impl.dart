import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/surah_detail.dart';
import '../../domain/repositories/reader_repository.dart';
import '../datasources/reader_remote_datasource.dart';

/// A dedicated local cache is unnecessary here: Dio's cache interceptor
/// (configured in `DioClient`) already persists each `GET /surah/{n}/{ed}`
/// response for 30 days, so a Surah read once online stays readable offline.
class ReaderRepositoryImpl implements ReaderRepository {
  final ReaderRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  const ReaderRepositoryImpl({required this.remoteDataSource, required this.networkInfo});

  @override
  Future<Either<Failure, SurahDetail>> getSurahDetail({
    required int surahNumber,
    required String translationEdition,
  }) async {
    try {
      final detail = await remoteDataSource.getSurahDetail(
        surahNumber: surahNumber,
        translationEdition: translationEdition,
      );
      return Right(detail);
    } on ServerException catch (e) {
      final isOffline = !await networkInfo.isConnected;
      return Left(isOffline ? const NetworkFailure('No internet connection and this Surah is not cached yet.') : ServerFailure(e.message));
    } on ParsingException catch (e) {
      return Left(ParsingFailure(e.message));
    }
  }
}
