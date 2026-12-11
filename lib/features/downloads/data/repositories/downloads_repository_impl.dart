import 'package:dartz/dartz.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/download_status.dart';
import '../../domain/repositories/downloads_repository.dart';
import '../datasources/downloads_local_datasource.dart';
import '../datasources/downloads_remote_datasource.dart';

class DownloadsRepositoryImpl implements DownloadsRepository {
  final DownloadsRemoteDataSource remoteDataSource;
  final DownloadsLocalDataSource localDataSource;
  final CacheStore cacheStore;
  final NetworkInfo networkInfo;

  const DownloadsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.cacheStore,
    required this.networkInfo,
  });

  @override
  DownloadStatus getStatus() => localDataSource.getStatus();

  @override
  Future<Either<Failure, Unit>> downloadEntireQuran({
    required String translationEdition,
    required DownloadProgressCallback onProgress,
    required void Function(bool waiting) onWaitingForNetwork,
  }) async {
    final existing = localDataSource.getStatus();
    if (existing.isComplete && existing.downloadedTranslationEdition == translationEdition) {
      return const Right(unit);
    }

    // Only resume a partial download of the SAME translation. If the user
    // switched translation (e.g. English to Urdu) after finishing, or the
    // partial progress belongs to another edition (or an older app version
    // that did not record one), start over: otherwise resumeFromSurah would be
    // 115, nothing would be fetched, and the new translation would be marked
    // "downloaded" without ever being cached for offline use.
    final canResume = !existing.isComplete &&
        existing.completedSurahs > 0 &&
        existing.downloadedTranslationEdition == translationEdition;
    final resumeFromSurah = canResume ? existing.completedSurahs + 1 : 1;
    final startBytes = canResume ? existing.downloadedBytes : 0;
    var lastDownloadedBytes = startBytes;
    var lastTotalBytes = canResume ? existing.totalBytes : 0;

    await localDataSource.saveStatus(
      (canResume ? existing : const DownloadStatus()).copyWith(isDownloading: true, downloadedTranslationEdition: translationEdition),
    );
    try {
      await remoteDataSource.fetchAllSurahs(
        translationEdition: translationEdition,
        resumeFromSurah: resumeFromSurah,
        initialDownloadedBytes: startBytes,
        networkInfo: networkInfo,
        onWaitingForNetwork: onWaitingForNetwork,
        onProgress: ({
          required completed,
          required total,
          required downloadedBytes,
          required totalBytes,
          required currentSurahName,
        }) {
          lastDownloadedBytes = downloadedBytes;
          lastTotalBytes = totalBytes;
          onProgress(
            completed: completed,
            total: total,
            downloadedBytes: downloadedBytes,
            totalBytes: totalBytes,
            currentSurahName: currentSurahName,
          );
          localDataSource.saveStatus(DownloadStatus(
            isDownloading: true,
            completedSurahs: completed,
            totalSurahs: total,
            downloadedBytes: downloadedBytes,
            totalBytes: totalBytes,
            currentSurahName: currentSurahName,
            downloadedTranslationEdition: translationEdition,
          ));
        },
      );

      await localDataSource.saveStatus(DownloadStatus(
        isDownloading: false,
        isComplete: true,
        completedSurahs: 114,
        totalSurahs: 114,
        downloadedTranslationEdition: translationEdition,
        completedAt: DateTime.now(),
        downloadedBytes: lastDownloadedBytes,
        totalBytes: lastTotalBytes,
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
