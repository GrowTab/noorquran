import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../domain/entities/quiz_result.dart';
import '../providers/quiz_providers.dart';

const List<QuizType> _kPlayableQuizTypes = [
  QuizType.letterRecognition,
  QuizType.harakatQuiz,
  QuizType.wordQuiz,
  QuizType.matchingGame,
];

/// Module 11: choose a quiz type and see your best-score history. Only the
/// quiz types with real question data behind them are offered — the other
/// [QuizType] values are reserved for when Audio/Typing content lands.
class QuizHomeScreen extends ConsumerWidget {
  const QuizHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(quizResultsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Choose a Quiz', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ..._kPlayableQuizTypes.map((type) {
              final best = results.where((r) => r.quizType == type).fold<int>(0, (max, r) => r.score > max ? r.score : max);
              final attempts = results.where((r) => r.quizType == type).length;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.quiz_rounded)),
                  title: Text(quizTypeLabel(type)),
                  subtitle: Text(attempts == 0 ? 'Not attempted yet' : 'Best score: $best · $attempts attempt(s)'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.pushLearnQuranQuizSession(type),
                ),
              );
            }),
            if (results.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text('Recent Attempts', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              ...results.reversed.take(10).map(
                (r) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.history_rounded),
                  title: Text(quizTypeLabel(r.quizType)),
                  trailing: Text('${r.score}/${r.totalQuestions}'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
