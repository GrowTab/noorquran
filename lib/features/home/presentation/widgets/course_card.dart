import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../learn_quran/domain/entities/lesson_progress.dart';
import '../../../learn_quran/presentation/providers/daily_lesson_providers.dart';
import '../../../learn_quran/presentation/providers/tajweed_providers.dart';

String moduleTypeLabel(LearnQuranModuleType type) => switch (type) {
      LearnQuranModuleType.alphabet => 'Arabic Alphabet',
      LearnQuranModuleType.letterShapes => 'Letter Shapes',
      LearnQuranModuleType.harakat => 'Harakat',
      LearnQuranModuleType.joiningLetters => 'Joining Letters',
      LearnQuranModuleType.tajweed => 'Tajweed Masterclass',
      LearnQuranModuleType.pronunciation => 'Pronunciation',
      LearnQuranModuleType.interactiveReading => 'Interactive Reading',
      LearnQuranModuleType.surahs => 'Surah Lessons',
      LearnQuranModuleType.practice => 'Practice',
      LearnQuranModuleType.dailyLessons => 'Daily Lessons',
      LearnQuranModuleType.quiz => 'Quiz',
    };

class CourseCard extends ConsumerWidget {
  const CourseCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(todaysLessonPlanProvider);
    final title = moduleTypeLabel(plan.moduleType);

    String subtitle = 'Today\'s Lesson • ${plan.estimatedMinutes} min';
    if (plan.moduleType == LearnQuranModuleType.tajweed && plan.lessonRefId.isNotEmpty) {
      final rules = ref.watch(allTajweedRulesProvider);
      final rule = rules.where((r) => r.id == plan.lessonRefId).firstOrNull;
      if (rule != null) subtitle = rule.name;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.secondaryDark,
        borderRadius: AppRadius.xlRadius,
        boxShadow: AppShadows.floating(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: AppRadius.smRadius,
            ),
            child: Text(
              plan.completed ? 'COMPLETED' : 'COURSE',
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton(
            onPressed: () => _navigateToModule(context, plan.moduleType, plan.lessonRefId),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.secondaryDark,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
              elevation: 0,
            ),
            child: Text(plan.completed ? 'Review' : 'Continue', style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08, end: 0);
  }

  void _navigateToModule(BuildContext context, LearnQuranModuleType type, String lessonRefId) {
    switch (type) {
      case LearnQuranModuleType.alphabet:
        context.pushLearnQuranAlphabet();
      case LearnQuranModuleType.letterShapes:
        context.pushLearnQuranLetterShapes();
      case LearnQuranModuleType.harakat:
        context.pushLearnQuranHarakat();
      case LearnQuranModuleType.joiningLetters:
        context.pushLearnQuranJoiningLetters();
      case LearnQuranModuleType.tajweed:
        lessonRefId.isEmpty ? context.pushLearnQuranTajweed() : context.pushLearnQuranTajweedDetail(lessonRefId);
      case LearnQuranModuleType.pronunciation:
        context.pushLearnQuranPronunciation();
      case LearnQuranModuleType.interactiveReading:
        context.pushLearnQuranReading();
      case LearnQuranModuleType.surahs:
        context.pushLearnQuranSurahs();
      case LearnQuranModuleType.practice:
        context.pushLearnQuranPractice();
      case LearnQuranModuleType.dailyLessons:
        context.pushLearnQuranDailyLessons();
      case LearnQuranModuleType.quiz:
        context.pushLearnQuranQuiz();
    }
  }
}
