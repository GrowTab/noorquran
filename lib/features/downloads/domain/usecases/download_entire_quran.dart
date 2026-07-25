import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/download_status.dart';
import '../repositories/downloads_repository.dart';

class DownloadEntireQuran {
  final DownloadsRepository repository;

  const DownloadEntireQuran(this.repository);

  Future<Either<Failure, Unit>> call({
    required String translationEdition,
    required DownloadProgressCallback onProgress,
    required void Function(bool waiting) onWaitingForNetwork,
  }) =>
      repository.downloadEntireQuran(
        translationEdition: translationEdition,
        onProgress: onProgress,
        onWaitingForNetwork: onWaitingForNetwork,
      );
}
