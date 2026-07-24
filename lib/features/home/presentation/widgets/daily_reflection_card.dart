import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../notes/presentation/providers/note_providers.dart';

bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

class DailyReflectionCard extends ConsumerWidget {
  final VoidCallback? onOpenNotes;

  const DailyReflectionCard({super.key, this.onOpenNotes});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final notes = ref.watch(notesNotifierProvider);
    final today = DateTime.now();
    final notesToday = notes.where((n) => _isSameDay(n.createdAt, today)).length;
    final hasReflectedToday = notesToday > 0;

    return InkWell(
      onTap: onOpenNotes,
      borderRadius: AppRadius.xlRadius,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          borderRadius: AppRadius.xlRadius,
          border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Icon(
              hasReflectedToday ? Icons.check_circle_rounded : Icons.edit_note_rounded,
              color: AppColors.primary,
              size: 28,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Daily Reflection',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              hasReflectedToday
                  ? 'You added $notesToday note${notesToday == 1 ? '' : 's'} today.'
                  : 'Add a note on today\'s reading to reflect on it.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              hasReflectedToday ? 'View Notes' : 'Write in Journal',
              style: theme.textTheme.labelMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08, end: 0);
  }
}
