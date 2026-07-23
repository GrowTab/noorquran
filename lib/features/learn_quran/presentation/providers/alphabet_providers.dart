import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/arabic_letter.dart';
import '../../domain/entities/lesson_progress.dart';

/// All 28 letters, in the alphabet's canonical order.
final arabicLettersProvider = Provider<List<ArabicLetter>>((ref) => ref.watch(getArabicLettersProvider).call());

/// Progress for every Alphabet lesson attempted so far, keyed by letter id.
final alphabetLessonProgressProvider = Provider<Map<String, LessonProgress>>((ref) {
  final repository = ref.watch(learnQuranRepositoryProvider);
  final progress = repository.getLessonProgress(LearnQuranModuleType.alphabet);
  return {for (final p in progress) p.lessonId: p};
});

/// Index of the letter currently open in the lesson screen, so Next/
/// Previous navigation can be driven from outside the screen widget too.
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

/// Standard XP reward for completing one Alphabet letter lesson.
const int kAlphabetLessonXp = 10;

/// Namespaces a raw letter id into the generic lesson-progress id space
/// shared by every module (e.g. `alphabet_alif`).
String alphabetLessonId(String letterId) => 'alphabet_$letterId';
