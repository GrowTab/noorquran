import '../repositories/downloads_repository.dart';

class ClearDownloads {
  final DownloadsRepository repository;

  const ClearDownloads(this.repository);

  Future<void> call() async {
    await repository.clearCache();
    await repository.clearDownloadStatus();
  }
}
