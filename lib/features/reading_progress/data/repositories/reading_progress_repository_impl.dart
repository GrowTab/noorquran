import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/reading_progress.dart';
import '../../domain/repositories/reading_progress_repository.dart';
import '../datasources/reading_progress_local_datasource.dart';
import '../models/reading_progress_model.dart';

class ReadingProgressRepositoryImpl implements ReadingProgressRepository {
  final ReadingProgressLocalDataSource localDataSource;

  const ReadingProgressRepositoryImpl(this.localDataSource);

  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  ReadingProgress getProgress() => localDataSource.getProgress();

  @override
  Future<Either<Failure, Unit>> logAyahsRead(List<int> globalAyahNumbers) async {
    try {
      final current = localDataSource.getProgress();
      final readSet = current.readAyahNumbers.toSet()..addAll(globalAyahNumbers);

      final todayKey = _dateKey(DateTime.now());
      final todaySet = (current.dailyLog[todayKey] ?? const []).toSet()..addAll(globalAyahNumbers);
      final updatedLog = {...current.dailyLog, todayKey: todaySet.toList()};

      await localDataSource.saveProgress(
        ReadingProgressModel.fromEntity(
          current.copyWith(readAyahNumbers: readSet.toList(), dailyLog: updatedLog),
        ),
      );
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to log reading progress.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> setDailyGoal(int ayahsPerDay) async {
    try {
      final current = localDataSource.getProgress();
      await localDataSource.saveProgress(
        ReadingProgressModel.fromEntity(current.copyWith(dailyGoal: ayahsPerDay)),
      );
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to update the daily goal.'));
    }
  }
}
