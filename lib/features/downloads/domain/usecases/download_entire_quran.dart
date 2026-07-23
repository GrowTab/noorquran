import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/downloads_repository.dart';

class DownloadEntireQuran {
  final DownloadsRepository repository;

  const DownloadEntireQuran(this.repository);

  Future<Either<Failure, Unit>> call({
    required String translationEdition,
    required void Function(int completed, int total) onProgress,
  }) =>
      repository.downloadEntireQuran(translationEdition: translationEdition, onProgress: onProgress);
}
