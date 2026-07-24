import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../common/widgets/progress_ring.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/surah_lessons_providers.dart';

/// Module 8: list of the 4 short Surahs, each broken into line-by-line
/// lessons in [SurahLessonDetailScreen].
class SurahLessonsListScreen extends ConsumerWidget {
  const SurahLessonsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surahs = ref.watch(allSurahLessonsProvider);
    final progress = ref.watch(surahLessonsProgressProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Short Surahs')),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: surahs.length,
          itemBuilder: (context, index) {
            final surah = surahs[index];
            final completedLines = surah.lines
                .where((line) => progress[surahLineLessonId(surah.id, line.id)]?.status == LessonStatus.completed)
                .length;
            final total = surah.lines.length;
            final allDone = total > 0 && completedLines == total;
            final ratio = total == 0 ? 0.0 : completedLines / total;

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: PremiumCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                onTap: () => context.pushLearnQuranSurahDetail(surah.id),
                child: Row(
                  children: [
                    ProgressRing(
                      progress: ratio,
                      size: 48,
                      strokeWidth: 4,
                      color: allDone ? AppColors.success : AppColors.primary,
                      center: Icon(
                        Icons.auto_stories_rounded,
                        size: 20,
                        color: allDone ? AppColors.success : theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(surah.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '$completedLines / $total lines learned',
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      allDone ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
                      color: allDone ? AppColors.success : theme.colorScheme.outline,
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 250.ms, delay: (30 * index).ms).slideY(
                  begin: 0.05,
                  end: 0,
                  duration: 250.ms,
                  delay: (30 * index).ms,
                );
          },
        ),
      ),
    );
  }
}
