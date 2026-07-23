import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/surah.dart';
import '../../domain/repositories/surah_repository.dart';
import '../datasources/surah_local_datasource.dart';
import '../datasources/surah_remote_datasource.dart';

class SurahRepositoryImpl implements SurahRepository {
  final SurahRemoteDataSource remoteDataSource;
  final SurahLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  const SurahRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Surah>>> getAllSurahs() async {
    final favorites = localDataSource.getFavoriteSurahNumbers();

    if (await networkInfo.isConnected) {
      try {
        final surahs = await remoteDataSource.getAllSurahs();
        await localDataSource.cacheSurahs(surahs);
        return Right(_withFavorites(surahs, favorites));
      } on ServerException catch (e) {
        return _fallbackToCache(favorites, e.message);
      } on ParsingException catch (e) {
        return Left(ParsingFailure(e.message));
      }
    }
    return _fallbackToCache(favorites, 'No internet connection.');
  }

  Either<Failure, List<Surah>> _fallbackToCache(List<int> favorites, String reasonIfCacheMissing) {
    try {
      return Right(_withFavorites(localDataSource.getCachedSurahs(), favorites));
    } on CacheException {
      return Left(NetworkFailure(reasonIfCacheMissing));
    }
  }

  List<Surah> _withFavorites(List<Surah> surahs, List<int> favorites) =>
      surahs.map((s) => s.copyWith(isFavorite: favorites.contains(s.number))).toList();

  @override
  Future<Either<Failure, Unit>> toggleFavorite(int surahNumber) async {
    try {
      await localDataSource.toggleFavorite(surahNumber);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to update favorite status.'));
    }
  }

  @override
  Future<Either<Failure, List<int>>> getFavoriteSurahNumbers() async {
    try {
      return Right(localDataSource.getFavoriteSurahNumbers());
    } catch (_) {
      return const Right([]);
    }
  }
}
