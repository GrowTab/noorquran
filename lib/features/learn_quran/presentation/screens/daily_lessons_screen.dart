import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_button.dart';
import '../../../../common/widgets/premium_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/daily_lesson_plan.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/daily_lesson_providers.dart';

String _moduleLabel(LearnQuranModuleType type) => switch (type) {
      LearnQuranModuleType.alphabet => 'Arabic Alphabet',
      LearnQuranModuleType.letterShapes => 'Letter Shapes',
      LearnQuranModuleType.harakat => 'Harakat',
      LearnQuranModuleType.joiningLetters => 'Joining Letters',
      LearnQuranModuleType.tajweed => 'Tajweed',
      LearnQuranModuleType.pronunciation => 'Pronunciation',
      LearnQuranModuleType.interactiveReading => 'Interactive Reading',
      LearnQuranModuleType.surahs => 'Short Surahs',
      LearnQuranModuleType.practice => 'Practice Mode',
      LearnQuranModuleType.dailyLessons => 'Daily Lessons',
      LearnQuranModuleType.quiz => 'Quiz',
    };

IconData _moduleIcon(LearnQuranModuleType type) => switch (type) {
      LearnQuranModuleType.alphabet => Icons.abc_rounded,
      LearnQuranModuleType.letterShapes => Icons.text_fields_rounded,
      LearnQuranModuleType.harakat => Icons.stacked_line_chart_rounded,
      LearnQuranModuleType.joiningLetters => Icons.link_rounded,
      LearnQuranModuleType.tajweed => Icons.graphic_eq_rounded,
      LearnQuranModuleType.pronunciation => Icons.record_voice_over_rounded,
      LearnQuranModuleType.interactiveReading => Icons.menu_book_rounded,
      LearnQuranModuleType.surahs => Icons.auto_stories_rounded,
      _ => Icons.calendar_today_rounded,
    };

void _startLesson(BuildContext context, DailyLessonPlan plan) {
  switch (plan.moduleType) {
    case LearnQuranModuleType.alphabet:
      context.pushLearnQuranAlphabetLesson(plan.lessonRefId);
    case LearnQuranModuleType.letterShapes:
      context.pushLearnQuranLetterShapes();
    case LearnQuranModuleType.harakat:
      context.pushLearnQuranHarakatLesson(plan.lessonRefId);
    case LearnQuranModuleType.joiningLetters:
      context.pushLearnQuranJoiningLetters();
    case LearnQuranModuleType.tajweed:
      context.pushLearnQuranTajweedDetail(plan.lessonRefId);
    case LearnQuranModuleType.pronunciation:
      context.pushLearnQuranPronunciation();
    case LearnQuranModuleType.interactiveReading:
      context.pushLearnQuranReadingDetail(plan.lessonRefId);
    case LearnQuranModuleType.surahs:
      context.pushLearnQuranSurahDetail(plan.lessonRefId);
    case LearnQuranModuleType.practice:
      context.pushLearnQuranPractice();
    case LearnQuranModuleType.dailyLessons:
    case LearnQuranModuleType.quiz:
      break;
  }
}

/// Module 10: one deterministically-picked "lesson of the day" (see
/// [DailyLessonPlanNotifier]), with a shortcut into that module's screen
/// and a bonus-XP "mark as done" separate from the underlying lesson's own
/// completion tracking.
class DailyLessonsScreen extends ConsumerWidget {
  const DailyLessonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(todaysLessonPlanProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Lessons')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              Text("Today's Pick", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))
                  .animate()
                  .fadeIn(duration: 300.ms),
              const SizedBox(height: AppSpacing.lg),
              PremiumCard(
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [theme.colorScheme.primary, theme.colorScheme.primaryContainer],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: AppRadius.lgRadius,
                      ),
                      child: Icon(_moduleIcon(plan.moduleType), size: 32, color: Colors.white),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(_moduleLabel(plan.moduleType), style: theme.textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '~${plan.estimatedMinutes} min',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    PremiumButton(
                      label: 'Start Lesson',
                      icon: Icons.play_arrow_rounded,
                      expand: true,
                      onPressed: () => _startLesson(context, plan),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    PremiumButton(
                      label: plan.completed ? 'Completed today' : 'Mark as done (+$kDailyLessonXp XP)',
                      icon: plan.completed ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                      expand: true,
                      variant: PremiumButtonVariant.secondary,
                      onPressed: plan.completed ? null : () => ref.read(todaysLessonPlanProvider.notifier).markCompleted(),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 350.ms, delay: 80.ms).slideY(begin: 0.06, end: 0),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'A new pick rotates in every day across every module you\'ve unlocked.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
