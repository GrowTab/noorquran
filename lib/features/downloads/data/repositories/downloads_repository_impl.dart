import 'package:dartz/dartz.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/download_status.dart';
import '../../domain/repositories/downloads_repository.dart';
import '../datasources/downloads_local_datasource.dart';
import '../datasources/downloads_remote_datasource.dart';

class DownloadsRepositoryImpl implements DownloadsRepository {
  final DownloadsRemoteDataSource remoteDataSource;
  final DownloadsLocalDataSource localDataSource;
  final CacheStore cacheStore;

  const DownloadsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.cacheStore,
  });

  @override
  DownloadStatus getStatus() => localDataSource.getStatus();

  @override
  Future<Either<Failure, Unit>> downloadEntireQuran({
    required String translationEdition,
    required void Function(int completed, int total) onProgress,
  }) async {
    await localDataSource.saveStatus(const DownloadStatus(isDownloading: true));
    try {
      await remoteDataSource.fetchAllSurahs(
        translationEdition: translationEdition,
        onProgress: (completed, total) async {
          onProgress(completed, total);
          await localDataSource.saveStatus(DownloadStatus(isDownloading: true, completedSurahs: completed, totalSurahs: total));
        },
      );

      await localDataSource.saveStatus(DownloadStatus(
        isDownloading: false,
        isComplete: true,
        completedSurahs: 114,
        totalSurahs: 114,
        downloadedTranslationEdition: translationEdition,
        completedAt: DateTime.now(),
      ));
      return const Right(unit);
    } on ServerException catch (e) {
      await localDataSource.saveStatus(localDataSource.getStatus().copyWith(isDownloading: false));
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<void> clearDownloadStatus() => localDataSource.clearStatus();

  @override
  Future<void> clearCache() => cacheStore.clean();
}
