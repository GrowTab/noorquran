import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/arabic_letter.dart';
import '../../domain/entities/lesson_progress.dart';

final arabicLettersProvider = Provider<List<ArabicLetter>>((ref) => ref.watch(getArabicLettersProvider).call());

final alphabetLessonProgressProvider = Provider<Map<String, LessonProgress>>((ref) {
  final repository = ref.watch(learnQuranRepositoryProvider);
  final progress = repository.getLessonProgress(LearnQuranModuleType.alphabet);
  return {for (final p in progress) p.lessonId: p};
});

class CurrentLetterIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) => state = index;

  void next(int letterCount) {
    if (state < letterCount - 1) state = state + 1;
  }

  void previous() {
    if (state > 0) state = state - 1;
  }
}

final currentLetterIndexProvider = NotifierProvider<CurrentLetterIndexNotifier, int>(CurrentLetterIndexNotifier.new);

const int kAlphabetLessonXp = 10;

String alphabetLessonId(String letterId) => 'alphabet_$letterId';
