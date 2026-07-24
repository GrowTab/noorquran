import 'package:flutter/material.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/memorization_plan.dart';

class PlanCard extends StatelessWidget {
  final MemorizationPlan plan;
  final double progress;
  final VoidCallback onTap;

  const PlanCard({super.key, required this.plan, required this.progress, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: PremiumCard(
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${plan.surahNameEnglish} : ${plan.startAyah}-${plan.endAyah}',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Daily target: ${plan.dailyTargetAyahs} Ayahs',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            ProgressRingWithLabel(progress: progress),
          ],
        ),
      ),
    );
  }
}

class ProgressRingWithLabel extends StatelessWidget {
  final double progress;

  const ProgressRingWithLabel({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _ProgressRingImport(
      progress: progress,
      theme: theme,
    );
  }
}

class _ProgressRingImport extends StatelessWidget {
  final double progress;
  final ThemeData theme;

  const _ProgressRingImport({required this.progress, required this.theme});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _ring(),
          Text(
            '${(progress * 100).toStringAsFixed(0)}%',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.accentGold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _ring() => const SizedBox.shrink();
}
