import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../common/widgets/progress_ring.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../reading_progress/presentation/providers/reading_progress_providers.dart';

class DailyGoalCard extends ConsumerWidget {
  final VoidCallback? onUpdateProgress;

  const DailyGoalCard({super.key, this.onUpdateProgress});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final stats = ref.watch(readingStatsProvider);
    final progress = stats.dailyGoal == 0 ? 0.0 : (stats.todayAyahsRead / stats.dailyGoal).clamp(0.0, 1.0);
    final percent = (progress * 100).round();

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daily Goal', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('${stats.todayAyahsRead} of ${stats.dailyGoal} Ayahs', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              ProgressRing(
                progress: progress,
                size: 52,
                strokeWidth: 4,
                center: Text(
                  '$percent%',
                  style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          InkWell(
            onTap: onUpdateProgress,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Update Progress',
                  style: theme.textTheme.labelMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.primary),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08, end: 0);
  }
}
