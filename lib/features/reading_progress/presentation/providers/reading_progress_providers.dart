import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/reading_progress_di.dart';
import '../../domain/entities/reading_progress.dart';
import '../../domain/reading_stats_calculator.dart';

/// Holds the raw reading-progress log in memory so every screen reacts
/// instantly to a new log entry without re-reading Hive on every build.
class ReadingProgressNotifier extends Notifier<ReadingProgress> {
  @override
  ReadingProgress build() => ref.watch(getReadingProgressProvider).call();

  Future<void> logAyahsRead(List<int> globalAyahNumbers) async {
    if (globalAyahNumbers.isEmpty) return;
    final result = await ref.read(logAyahsReadProvider).call(globalAyahNumbers);
    result.fold((_) {}, (_) => _refresh());
  }

  Future<void> setDailyGoal(int ayahsPerDay) async {
    final result = await ref.read(setDailyGoalProvider).call(ayahsPerDay);
    result.fold((_) {}, (_) => _refresh());
  }

  void _refresh() => state = ref.read(getReadingProgressProvider).call();
}

final readingProgressNotifierProvider = NotifierProvider<ReadingProgressNotifier, ReadingProgress>(
  ReadingProgressNotifier.new,
);

final readingStatsProvider = Provider<ReadingStats>((ref) {
  final progress = ref.watch(readingProgressNotifierProvider);
  return ReadingStatsCalculator.compute(progress);
});
