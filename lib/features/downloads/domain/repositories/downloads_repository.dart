import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/download_status.dart';

abstract class DownloadsRepository {
  /// Persisted status from the last completed (or in-progress) download,
  /// read on app start so the Downloads screen reflects reality immediately.
  DownloadStatus getStatus();

  /// Fetches every Surah's Arabic text + [translationEdition] translation
  /// (114 x 2 requests), relying on Dio's cache interceptor to persist each
  /// response to disk. [onProgress] is called after each Surah completes.
  Future<Either<Failure, Unit>> downloadEntireQuran({
    required String translationEdition,
    required void Function(int completed, int total) onProgress,
  });

  /// Clears the persisted "downloaded" flag. Does not evict Dio's HTTP
  /// cache — see [DownloadsRepository.clearCache] for that.
  Future<void> clearDownloadStatus();

  /// Wipes every cached HTTP response, forcing the next read of any Surah
  /// to hit the network again.
  Future<void> clearCache();
}
