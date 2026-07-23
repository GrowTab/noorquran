import '../entities/reading_progress.dart';
import '../repositories/reading_progress_repository.dart';

class GetReadingProgress {
  final ReadingProgressRepository repository;

  const GetReadingProgress(this.repository);

  ReadingProgress call() => repository.getProgress();
}
