import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/quiz_result.dart';

final quizResultsProvider = Provider<List<QuizResult>>((ref) => ref.watch(learnQuranRepositoryProvider).getQuizResults());

const int kQuizXpPerCorrectAnswer = 2;

String quizTypeLabel(QuizType type) => switch (type) {
      QuizType.letterRecognition => 'Letter Recognition',
      QuizType.harakatQuiz => 'Harakat Quiz',
      QuizType.wordQuiz => 'Word Quiz',
      QuizType.audioQuiz => 'Audio Quiz',
      QuizType.matchingGame => 'Matching Game',
      QuizType.typingPractice => 'Typing Practice',
    };

String quizLessonId(QuizType type) => 'quiz_${type.name}_${DateTime.now().millisecondsSinceEpoch}';
