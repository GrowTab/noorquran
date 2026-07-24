import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../downloads/presentation/providers/downloads_providers.dart';
import '../../../hadith/domain/entities/hadith_collection.dart';
import '../../../hadith/presentation/providers/hadith_providers.dart';
import '../providers/library_providers.dart';

class DownloadsCard extends ConsumerWidget {
  const DownloadsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usage = ref.watch(libraryStorageUsageProvider);
    final theme = Theme.of(context);

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration:
                    BoxDecoration(color: AppColors.secondary.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: const Icon(Icons.cloud_done_outlined, color: AppColors.secondary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Downloads', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    Text(
                      'Offline Access',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _showManageSheet(context, ref),
                child: const Text('Manage'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  Expanded(
                    flex: (usage.hadithFraction * 1000).round().clamp(1, 999),
                    child: Container(color: AppColors.primary),
                  ),
                  Expanded(
                    flex: ((1 - usage.hadithFraction) * 1000).round().clamp(1, 999),
                    child: Container(color: AppColors.accentGold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              _LegendDot(color: AppColors.primary, label: 'Hadith (${formatBytes(usage.hadithBytes)})'),
              const SizedBox(width: AppSpacing.lg),
              _LegendDot(color: AppColors.accentGold, label: 'Quran (${formatBytes(usage.quranBytes)})'),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${formatBytes(usage.totalBytes)} Used',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  void _showManageSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
      builder: (sheetContext) => const _ManageDownloadsSheet(),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
        ),
      ],
    );
  }
}

class _ManageDownloadsSheet extends ConsumerWidget {
  const _ManageDownloadsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadedHadithIds = ref.watch(hadithDownloadedCollectionsProvider);
    final quranStatus = ref.watch(downloadsNotifierProvider);
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Manage Downloads', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.lg),
            Text('Hadith Collections', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            if (downloadedHadithIds.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(
                  'No hadith collections downloaded yet.',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                ),
              )
            else
              for (final id in downloadedHadithIds)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(findHadithCollection(id)?.name ?? id),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => ref.read(hadithDownloadProvider(id).notifier).delete(),
                  ),
                ),
            const Divider(height: AppSpacing.xxl),
            Text('Quran Text & Translation', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(quranStatus.isComplete ? 'Fully downloaded' : 'Not downloaded'),
              subtitle: Text('${quranStatus.completedSurahs}/${quranStatus.totalSurahs} Surahs'),
              trailing: quranStatus.isComplete
                  ? IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => ref.read(downloadsNotifierProvider.notifier).clearDownloads(),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
