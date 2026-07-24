import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/recent_activity_entry.dart';
import '../providers/library_providers.dart';

class RecentActivityList extends ConsumerWidget {
  const RecentActivityList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(recentActivityProvider);
    final theme = Theme.of(context);

    if (entries.isEmpty) {
      return Text(
        'Bookmark an Ayah, favorite a Hadith, or start a Hifz plan to see activity here.',
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < entries.length; i++)
          _ActivityRow(entry: entries[i], isLast: i == entries.length - 1),
      ],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final RecentActivityEntry entry;
  final bool isLast;

  const _ActivityRow({required this.entry, required this.isLast});

  IconData get _icon => switch (entry.type) {
        RecentActivityType.bookmarked => Icons.bookmark_rounded,
        RecentActivityType.favorited => Icons.favorite_rounded,
        RecentActivityType.collectionCreated => Icons.folder_rounded,
        RecentActivityType.hifzStarted => Icons.psychology_alt_rounded,
        RecentActivityType.noteCreated => Icons.note_alt_rounded,
        RecentActivityType.downloaded => Icons.download_done_rounded,
      };

  String get _relativeTime {
    final diff = DateTime.now().difference(entry.timestamp);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${entry.timestamp.month}/${entry.timestamp.day}/${entry.timestamp.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.lg),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_icon, size: 16, color: AppColors.primary),
                ),
                if (!isLast) Expanded(child: Container(width: 1, color: theme.colorScheme.onSurface.withValues(alpha: 0.1))),
              ],
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  Text(
                    entry.subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                  ),
                  Text(
                    _relativeTime,
                    style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
