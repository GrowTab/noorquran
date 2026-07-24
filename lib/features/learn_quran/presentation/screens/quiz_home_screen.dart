import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../common/widgets/section_header.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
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
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.xxl),
          children: [
            const SectionHeader(title: 'Choose a Quiz'),
            const SizedBox(height: AppSpacing.xs),
            ..._kPlayableQuizTypes.indexed.map((entry) {
              final (i, type) = entry;
              final best = results.where((r) => r.quizType == type).fold<int>(0, (max, r) => r.score > max ? r.score : max);
              final attempts = results.where((r) => r.quizType == type).length;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: PremiumCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  onTap: () => context.pushLearnQuranQuizSession(type),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: AppRadius.mdRadius,
                        ),
                        child: const Icon(Icons.quiz_rounded, color: Colors.white),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(quizTypeLabel(type), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(
                              attempts == 0 ? 'Not attempted yet' : 'Best score: $best · $attempts attempt(s)',
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant),
                    ],
                  ),
                ),
              ).animate().fadeIn(duration: 250.ms, delay: (40 * i).ms).slideY(begin: 0.08, end: 0);
            }),
            if (results.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: 'Recent Attempts'),
              PremiumCard(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Column(
                  children: results.reversed.take(10).indexed.map((entry) {
                    final (i, r) = entry;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                      child: Row(
                        children: [
                          Icon(Icons.history_rounded, size: 20, color: theme.colorScheme.onSurfaceVariant),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: Text(quizTypeLabel(r.quizType), style: theme.textTheme.bodyMedium)),
                          Text(
                            '${r.score}/${r.totalQuestions}',
                            style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 200.ms, delay: (30 * i).ms);
                  }).toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
