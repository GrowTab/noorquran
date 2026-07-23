import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/reading_progress_repository.dart';
import '../domain/usecases/get_reading_progress.dart';
import '../domain/usecases/log_ayahs_read.dart';
import '../domain/usecases/set_daily_goal.dart';
import 'datasources/reading_progress_local_datasource.dart';
import 'repositories/reading_progress_repository_impl.dart';

final readingProgressLocalDataSourceProvider = Provider<ReadingProgressLocalDataSource>((ref) {
  return ReadingProgressLocalDataSourceImpl(ref.watch(readingProgressBoxProvider));
});

final readingProgressRepositoryProvider = Provider<ReadingProgressRepository>((ref) {
  return ReadingProgressRepositoryImpl(ref.watch(readingProgressLocalDataSourceProvider));
});

final getReadingProgressProvider = Provider((ref) => GetReadingProgress(ref.watch(readingProgressRepositoryProvider)));
final logAyahsReadProvider = Provider((ref) => LogAyahsRead(ref.watch(readingProgressRepositoryProvider)));
final setDailyGoalProvider = Provider((ref) => SetDailyGoal(ref.watch(readingProgressRepositoryProvider)));
