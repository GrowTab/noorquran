import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../hadith/presentation/providers/hadith_providers.dart';

/// Rotates through a small set of well-known Bukhari hadith numbers, one per
/// day of the year, so the card always shows a real hadith fetched from the
/// hadith repository rather than fixed placeholder text.
const _kDailyHadithNumbers = [1, 2, 3, 6, 8, 13, 39, 55];

class DailyHadithCard extends ConsumerWidget {
  const DailyHadithCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    final hadithNumber = _kDailyHadithNumbers[dayOfYear % _kDailyHadithNumbers.length];
    final hadithAsync = ref.watch(hadithByIdProvider((collectionId: 'bukhari', hadithNumber: hadithNumber)));

    return hadithAsync.when(
      data: (hadith) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: AppRadius.xlRadius,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.format_quote_rounded, color: AppColors.primary.withValues(alpha: 0.5), size: 18),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'DAILY HADITH',
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '"${hadith.translationText}"',
              style: theme.textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('— ${hadith.referenceNumber}', style: theme.textTheme.bodySmall),
          ],
        ),
      ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08, end: 0),
      loading: () => const AppSkeleton(height: 140),
      error: (error, _) => const SizedBox.shrink(),
    );
  }
}
