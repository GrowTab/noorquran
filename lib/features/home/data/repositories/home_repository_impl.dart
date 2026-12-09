import 'dart:math';

import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/daily_verse.dart';
import '../../domain/entities/last_read.dart';
import '../../domain/entities/surah_summary.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_local_datasource.dart';
import '../datasources/home_remote_datasource.dart';
import '../models/surah_summary_model.dart';

const int _totalAyahCount = 6236;

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource remoteDataSource;
  final HomeLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  const HomeRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<SurahSummary>>> getSurahList() async {
    if (await networkInfo.isConnected) {
      try {
        final surahs = await remoteDataSource.getSurahList();
        await localDataSource.cacheSurahList(surahs);
        return Right(surahs);
      } on ServerException catch (e) {
        return _fallbackToCache(e.message);
      } on ParsingException catch (e) {
        return Left(ParsingFailure(e.message));
      }
    }
    return _fallbackToCache('No internet connection.');
  }

  Either<Failure, List<SurahSummary>> _fallbackToCache(String reasonIfCacheMissing) {
    try {
      return Right(localDataSource.getCachedSurahList());
    } on CacheException {
      return Left(NetworkFailure(reasonIfCacheMissing));
    }
  }

  @override
  Future<Either<Failure, DailyVerse>> getDailyVerse({required String translationEdition}) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('Daily verse requires an internet connection the first time.'));
    }
    try {
      final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year)).inDays;
      final seededRandom = Random(dayOfYear);
      final globalAyahNumber = seededRandom.nextInt(_totalAyahCount) + 1;
      final verse = await remoteDataSource.getAyah(globalAyahNumber, translationEdition: translationEdition);
      return Right(verse);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ParsingException catch (e) {
      return Left(ParsingFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, LastRead?>> getLastRead() async {
    try {
      return Right(localDataSource.getLastRead());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveLastRead(LastRead lastRead) async {
    try {
      await localDataSource.saveLastRead(lastRead);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to save your reading position.'));
    }
  }

  @override
  Future<Either<Failure, List<SurahSummary>>> getRecentlyPlayed() async {
    try {
      return Right(localDataSource.getRecentlyPlayed());
    } catch (_) {
      return const Right([]);
    }
  }

  @override
  Future<Either<Failure, Unit>> addRecentlyPlayed(SurahSummary surah) async {
    try {
      await localDataSource.addRecentlyPlayed(SurahSummaryModel(
        number: surah.number,
        nameArabic: surah.nameArabic,
        nameEnglish: surah.nameEnglish,
        nameTranslation: surah.nameTranslation,
        revelationType: surah.revelationType,
        numberOfAyahs: surah.numberOfAyahs,
      ));
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to record recently played surah.'));
    }
  }
}
