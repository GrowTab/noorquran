import 'package:flutter/material.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/juz_summary.dart';

class JuzListTile extends StatelessWidget {
  final JuzSummary juz;
  final VoidCallback onTap;

  const JuzListTile({super.key, required this.juz, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PremiumCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: theme.colorScheme.surfaceContainerHigh,
            child: Text(
              '${juz.number}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Juz ${juz.number}', style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '${juz.startSurahName} ${juz.startAyahNumber} — ${juz.endSurahName} ${juz.endAyahNumber}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: theme.colorScheme.outline),
        ],
      ),
    );
  }
}
