import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_button.dart';
import '../../../../common/widgets/premium_card.dart';
import '../../../../common/widgets/progress_ring.dart';
import '../../../../common/widgets/section_header.dart';
import '../../../../core/di/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../providers/downloads_providers.dart';

class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  Future<void> _startDownload(BuildContext context, WidgetRef ref) async {
    final isConnected = await ref.read(networkInfoProvider).isConnected;
    if (!context.mounted) return;

    if (!isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No internet connection. Connect and try again.')),
      );
      return;
    }

    final translationEdition = ref.read(settingsNotifierProvider).translationEdition;
    final error = await ref.read(downloadsNotifierProvider.notifier).startDownload(translationEdition);
    if (!context.mounted || error == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error),
        action: SnackBarAction(label: 'Retry', onPressed: () => _startDownload(context, ref)),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(downloadsNotifierProvider);
    final translationEdition = ref.watch(settingsNotifierProvider).translationEdition;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final statusColor = status.isComplete
        ? AppColors.success
        : status.isDownloading
            ? AppColors.primary
            : theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: isDark ? 0.18 : 0.1),
                        borderRadius: AppRadius.mdRadius,
                      ),
                      child: status.isDownloading
                          ? Center(
                              child: ProgressRing(
                                progress: status.progress,
                                size: 40,
                                strokeWidth: 3,
                                color: AppColors.primary,
                              ),
                            )
                          : Icon(
                              status.isComplete ? Icons.cloud_done_rounded : Icons.cloud_download_outlined,
                              size: 28,
                              color: statusColor,
                            ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            status.isComplete ? 'Quran downloaded for offline use' : 'Download the entire Quran',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            status.isComplete
                                ? 'Arabic text and the ${status.downloadedTranslationEdition} translation are '
                                    'cached on this device. You can read and search fully offline.'
                                : 'Fetches the Arabic text and your selected translation for all 114 Surahs so '
                                    'the app works fully offline afterwards.',
                            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (status.isComplete && status.completedAt != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Completed on ${_formatDate(status.completedAt!)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                if (status.isDownloading) ...[
                  ClipRRect(
                    borderRadius: AppRadius.smRadius,
                    child: LinearProgressIndicator(
                      value: status.progress,
                      minHeight: 8,
                      backgroundColor: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${status.completedSurahs} / ${status.totalSurahs} Surahs',
                    style: theme.textTheme.bodyMedium,
                  ),
                ] else
                  PremiumButton(
                    label: status.isComplete ? 'Re-download' : 'Download Entire Quran',
                    icon: Icons.download,
                    expand: true,
                    onPressed: () => _startDownload(context, ref),
                  ),
                if (status.isComplete) ...[
                  const SizedBox(height: AppSpacing.md),
                  PremiumButton(
                    label: 'Clear Downloaded Data',
                    icon: Icons.delete_outline,
                    variant: PremiumButtonVariant.secondary,
                    expand: true,
                    onPressed: () => ref.read(downloadsNotifierProvider.notifier).clearDownloads(),
                  ),
                ],
              ],
            ),
          ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.08, end: 0),
          const SizedBox(height: AppSpacing.xxl),
          const SectionHeader(title: 'Resources'),
          const SizedBox(height: AppSpacing.sm),
          _ResourceTile(
            icon: Icons.menu_book_rounded,
            title: 'Quran Text (Arabic)',
            status: status.isComplete
                ? _ResourceStatus.downloaded
                : status.isDownloading
                    ? _ResourceStatus.downloading
                    : _ResourceStatus.pending,
          ).animate().fadeIn(duration: 250.ms, delay: 80.ms).slideY(begin: 0.06, end: 0),
          const SizedBox(height: AppSpacing.sm),
          _ResourceTile(
            icon: Icons.translate_rounded,
            title: 'Translation — $translationEdition',
            status: status.isComplete
                ? _ResourceStatus.downloaded
                : status.isDownloading
                    ? _ResourceStatus.downloading
                    : _ResourceStatus.pending,
          ).animate().fadeIn(duration: 250.ms, delay: 130.ms).slideY(begin: 0.06, end: 0),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              'Audio, Tafsir, and Learning Lessons are fetched on demand and cached automatically as you use '
              'them — no separate download is needed for those yet.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

enum _ResourceStatus { downloaded, downloading, pending }

class _ResourceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final _ResourceStatus status;

  const _ResourceTile({required this.icon, required this.title, required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final (statusIcon, statusColor, statusLabel) = switch (status) {
      _ResourceStatus.downloaded => (Icons.check_circle_rounded, AppColors.success, 'Downloaded'),
      _ResourceStatus.downloading => (Icons.hourglass_top_rounded, AppColors.primary, 'Downloading'),
      _ResourceStatus.pending => (Icons.radio_button_unchecked, theme.colorScheme.outline, 'Not downloaded'),
    };

    return PremiumCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      borderRadius: AppRadius.mdRadius,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: isDark ? 0.08 : 0.05),
              borderRadius: AppRadius.smRadius,
            ),
            child: Icon(icon, color: theme.colorScheme.onSurfaceVariant, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(title, style: theme.textTheme.bodyLarge)),
          const SizedBox(width: AppSpacing.sm),
          Icon(statusIcon, color: statusColor, size: 18),
          const SizedBox(width: AppSpacing.xs),
          Text(statusLabel, style: theme.textTheme.bodySmall?.copyWith(color: statusColor)),
        ],
      ),
    );
  }
}
