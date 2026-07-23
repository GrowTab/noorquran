import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/letter_joining_example.dart';

final allJoiningExamplesProvider =
    Provider<List<LetterJoiningExample>>((ref) => ref.watch(learnQuranRepositoryProvider).getAllJoiningExamples());

const int kJoiningLettersLessonXp = 15;
const String kJoiningLettersLessonId = 'joiningLetters_matching_exercise';
