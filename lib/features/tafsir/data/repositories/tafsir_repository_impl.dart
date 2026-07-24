import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/surah_introduction.dart';
import '../../domain/entities/tafsir_content.dart';
import '../../domain/entities/tafsir_source.dart';
import '../../domain/entities/word_translation.dart';
import '../../domain/repositories/tafsir_repository.dart';
import '../datasources/tafsir_local_datasource.dart';
import '../datasources/tafsir_remote_datasource.dart';

/// Network-first with an offline fallback: every successful remote fetch is
/// cached, and a cache hit is served whenever the network call fails so
/// downloaded/previously-viewed Tafsir remains readable offline.
class TafsirRepositoryImpl implements TafsirRepository {
  final TafsirRemoteDataSource remoteDataSource;
  final TafsirLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  const TafsirRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<TafsirSource>>> getAvailableTafsirSources() async {
    if (await networkInfo.isConnected) {
      try {
        final sources = await remoteDataSource.getAvailableTafsirSources();
        await localDataSource.cacheSources(sources);
        return Right(sources);
      } on ServerException catch (e) {
        final cached = localDataSource.getCachedSources();
        if (cached != null && cached.isNotEmpty) return Right(cached);
        return Left(ServerFailure(e.message));
      } on ParsingException {
        return const Left(ParsingFailure());
      }
    }
    final cached = localDataSource.getCachedSources();
    if (cached != null && cached.isNotEmpty) return Right(cached);
    return const Left(NetworkFailure());
  }

  @override
  Future<Either<Failure, TafsirContent>> getTafsir({required int resourceId, required String verseKey}) async {
    if (await networkInfo.isConnected) {
      try {
        final content = await remoteDataSource.getTafsir(resourceId: resourceId, verseKey: verseKey);
        await localDataSource.cacheTafsir(content);
        return Right(content);
      } on ServerException catch (e) {
        final cached = localDataSource.getCachedTafsir(resourceId: resourceId, verseKey: verseKey);
        if (cached != null) return Right(cached);
        return Left(ServerFailure(e.message));
      } on ParsingException {
        return const Left(ParsingFailure());
      }
    }
    final cached = localDataSource.getCachedTafsir(resourceId: resourceId, verseKey: verseKey);
    if (cached != null) return Right(cached);
    return const Left(NetworkFailure());
  }

  @override
  Future<Either<Failure, SurahIntroduction>> getSurahIntroduction(int surahNumber) async {
    if (await networkInfo.isConnected) {
      try {
        final introduction = await remoteDataSource.getSurahIntroduction(surahNumber);
        await localDataSource.cacheSurahIntroduction(introduction);
        return Right(introduction);
      } on ServerException catch (e) {
        final cached = localDataSource.getCachedSurahIntroduction(surahNumber);
        if (cached != null) return Right(cached);
        return Left(ServerFailure(e.message));
      } on ParsingException {
        return const Left(ParsingFailure());
      }
    }
    final cached = localDataSource.getCachedSurahIntroduction(surahNumber);
    if (cached != null) return Right(cached);
    return const Left(NetworkFailure());
  }

  @override
  Future<Either<Failure, List<WordTranslation>>> getWordByWord(String verseKey) async {
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      return Right(await remoteDataSource.getWordByWord(verseKey));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ParsingException {
      return const Left(ParsingFailure());
    }
  }

  @override
  int? getPreferredTafsirSourceId() => localDataSource.getPreferredSourceId();

  @override
  Future<void> setPreferredTafsirSourceId(int resourceId) =>
      localDataSource.setPreferredSourceId(resourceId);
}
