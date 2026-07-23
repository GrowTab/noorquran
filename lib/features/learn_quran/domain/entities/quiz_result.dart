import 'package:equatable/equatable.dart';

enum QuizType { letterRecognition, harakatQuiz, wordQuiz, audioQuiz, matchingGame, typingPractice }

/// The outcome of one completed quiz attempt, backing Module 11 (Quiz Mode)
/// and the "total quiz attempts" stat surfaced by Module 12 (Progress).
class QuizResult extends Equatable {
  final String id;
  final QuizType quizType;
  final int score;
  final int totalQuestions;
  final DateTime completedAt;

  const QuizResult({
    required this.id,
    required this.quizType,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
  });

  @override
  List<Object?> get props => [id, quizType, score, totalQuestions, completedAt];
}
