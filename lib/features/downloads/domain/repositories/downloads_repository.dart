import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/download_status.dart';

abstract class DownloadsRepository {

  DownloadStatus getStatus();

  Future<Either<Failure, Unit>> downloadEntireQuran({
    required String translationEdition,
    required void Function(int completed, int total) onProgress,
  });

  Future<void> clearDownloadStatus();

  Future<void> clearCache();
}
