import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/learn_quran_repository.dart';
import '../domain/usecases/get_arabic_letters.dart';
import '../domain/usecases/get_learner_stats.dart';
import '../domain/usecases/record_lesson_completion.dart';
import 'datasources/arabic_letters_local_datasource.dart';
import 'repositories/learn_quran_repository_impl.dart';

final arabicLettersLocalDataSourceProvider =
    Provider<ArabicLettersLocalDataSource>((ref) => const ArabicLettersLocalDataSourceImpl());

final learnQuranRepositoryProvider = Provider<LearnQuranRepository>((ref) {
  return LearnQuranRepositoryImpl(
    ref.watch(arabicLettersLocalDataSourceProvider),
    ref.watch(learnQuranBoxProvider),
  );
});

final getArabicLettersProvider = Provider((ref) => GetArabicLetters(ref.watch(learnQuranRepositoryProvider)));

final getLearnerStatsProvider = Provider((ref) => GetLearnerStats(ref.watch(learnQuranRepositoryProvider)));

final recordLessonCompletionProvider =
    Provider((ref) => RecordLessonCompletion(ref.watch(learnQuranRepositoryProvider)));
