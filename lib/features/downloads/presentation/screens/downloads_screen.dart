import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../providers/downloads_providers.dart';

/// Lets the user download the entire Quran (Arabic text + their chosen
/// translation) for full offline use, and clear that cached data again.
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

    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  status.isComplete ? Icons.cloud_done_rounded : Icons.cloud_download_outlined,
                  size: 48,
                  color: status.isComplete ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  status.isComplete ? 'Quran downloaded for offline use' : 'Download the entire Quran',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  status.isComplete
                      ? 'Arabic text and the ${status.downloadedTranslationEdition} translation are cached on '
                          'this device. You can read and search fully offline.'
                      : 'Fetches the Arabic text and your selected translation for all 114 Surahs so the app '
                          'works fully offline afterwards.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
                ),
                if (status.isComplete && status.completedAt != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Completed on ${_formatDate(status.completedAt!)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                  ),
                ],
                const SizedBox(height: 20),
                if (status.isDownloading) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(value: status.progress, minHeight: 8),
                  ),
                  const SizedBox(height: 8),
                  Text('${status.completedSurahs} / ${status.totalSurahs} Surahs', style: theme.textTheme.bodyMedium),
                ] else
                  FilledButton.icon(
                    onPressed: () => _startDownload(context, ref),
                    icon: const Icon(Icons.download),
                    label: Text(status.isComplete ? 'Re-download' : 'Download Entire Quran'),
                  ),
                if (status.isComplete) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => ref.read(downloadsNotifierProvider.notifier).clearDownloads(),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Clear Downloaded Data'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Resources', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          _ResourceTile(
            icon: Icons.menu_book_rounded,
            title: 'Quran Text (Arabic)',
            status: status.isComplete
                ? _ResourceStatus.downloaded
                : status.isDownloading
                    ? _ResourceStatus.downloading
                    : _ResourceStatus.pending,
          ),
          _ResourceTile(
            icon: Icons.translate_rounded,
            title: 'Translation — $translationEdition',
            status: status.isComplete
                ? _ResourceStatus.downloaded
                : status.isDownloading
                    ? _ResourceStatus.downloading
                    : _ResourceStatus.pending,
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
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
    final (statusIcon, statusColor, statusLabel) = switch (status) {
      _ResourceStatus.downloaded => (Icons.check_circle_rounded, theme.colorScheme.primary, 'Downloaded'),
      _ResourceStatus.downloading => (Icons.hourglass_top_rounded, theme.colorScheme.tertiary, 'Downloading'),
      _ResourceStatus.pending => (Icons.radio_button_unchecked, theme.colorScheme.outline, 'Not downloaded'),
    };

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: theme.colorScheme.onSurfaceVariant),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(statusLabel, style: theme.textTheme.bodySmall?.copyWith(color: statusColor)),
          const SizedBox(width: 8),
          Icon(statusIcon, color: statusColor, size: 20),
        ],
      ),
    );
  }
}
