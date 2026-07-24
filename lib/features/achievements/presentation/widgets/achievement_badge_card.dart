import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/achievement.dart';

class AchievementBadgeCard extends StatelessWidget {
  final Achievement achievement;
  final IconData icon;

  const AchievementBadgeCard({super.key, required this.achievement, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unlocked = achievement.unlocked;
    final onSurfaceMuted = theme.colorScheme.onSurface.withValues(alpha: 0.55);

    return PremiumCard(
      color: unlocked ? null : theme.colorScheme.surface.withValues(alpha: 0.6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: unlocked ? AppColors.accentGold.withValues(alpha: 0.14) : theme.colorScheme.onSurface.withValues(alpha: 0.06),
              border: unlocked ? Border.all(color: AppColors.accentGold.withValues(alpha: 0.4), width: 1.5) : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  size: 24,
                  color: unlocked ? AppColors.accentGold : theme.colorScheme.onSurface.withValues(alpha: 0.28),
                ),
                if (!unlocked)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colorScheme.surface,
                        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.2)),
                      ),
                      child: Icon(Icons.lock_outline_rounded, size: 11, color: onSurfaceMuted),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.definition.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: unlocked ? theme.colorScheme.onSurface : onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  achievement.definition.description,
                  style: theme.textTheme.bodySmall?.copyWith(color: onSurfaceMuted),
                ),
                if (unlocked && achievement.unlockedAt != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Unlocked ${DateFormat.yMMMd().format(achievement.unlockedAt!)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(
            unlocked ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
            size: 20,
            color: unlocked ? AppColors.success : theme.colorScheme.outline.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }
}
