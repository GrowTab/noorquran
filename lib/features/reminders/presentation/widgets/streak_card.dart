import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../reading_progress/presentation/providers/reading_progress_providers.dart';

/// Home card showing the reading streak and today's progress toward the goal.
class StreakCard extends ConsumerWidget {
  const StreakCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final stats = ref.watch(readingStatsProvider);
    final goal = stats.dailyGoal <= 0 ? 1 : stats.dailyGoal;
    final progress = (stats.todayAyahsRead / goal).clamp(0.0, 1.0);
    final streak = stats.currentStreak;

    final String message;
    if (stats.metTodayGoal) {
      message = context.tr('Goal complete for today. May Allah accept it.');
    } else if (streak > 0) {
      message = context.tr('Read a little today to keep your streak alive.');
    } else {
      message = context.tr('Start a streak by reading a few verses today.');
    }

    return PremiumCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.local_fire_department_rounded,
                  size: 34, color: streak > 0 ? Colors.orange : theme.colorScheme.outline),
              Text('$streak', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              Text(context.tr('day streak'), style: theme.textTheme.labelSmall),
            ],
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: progress, minHeight: 8),
                ),
                const SizedBox(height: 4),
                Text(
                  '${stats.todayAyahsRead} / ${stats.dailyGoal} ${context.tr('verses today')}  ·  ${context.tr('Best')}: ${stats.longestStreak}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
