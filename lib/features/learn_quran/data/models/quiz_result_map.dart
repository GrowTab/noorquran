import '../../domain/entities/quiz_result.dart';

/// Untyped `Map<String, dynamic>` <-> [QuizResult] conversion, matching the
/// rest of the app's convention of storing plain maps in Hive boxes without
/// TypeAdapter codegen.
extension QuizResultMap on QuizResult {
  Map<String, dynamic> toMap() => {
        'id': id,
        'quizType': quizType.name,
        'score': score,
        'totalQuestions': totalQuestions,
        'completedAt': completedAt.toIso8601String(),
      };

  static QuizResult fromMap(Map<dynamic, dynamic> map) => QuizResult(
        id: map['id'] as String,
        quizType: QuizType.values.byName(map['quizType'] as String),
        score: map['score'] as int? ?? 0,
        totalQuestions: map['totalQuestions'] as int? ?? 0,
        completedAt: DateTime.parse(map['completedAt'] as String),
      );
}
