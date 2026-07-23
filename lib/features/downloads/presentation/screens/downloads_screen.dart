import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../providers/downloads_providers.dart';

/// Lets the user download the entire Quran (Arabic text + their chosen
/// translation) for full offline use, and clear that cached data again.
class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(downloadsNotifierProvider);
    final translationEdition = ref.watch(settingsNotifierProvider).translationEdition;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              status.isComplete ? Icons.cloud_done_outlined : Icons.cloud_download_outlined,
              size: 48,
              color: status.isComplete ? Colors.green : theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              status.isComplete ? 'Quran downloaded for offline use' : 'Download the entire Quran',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              status.isComplete
                  ? 'Arabic text and the ${status.downloadedTranslationEdition} translation are cached on this device. You can read and search fully offline.'
                  : 'Fetches the Arabic text and your selected translation for all 114 Surahs so the app works fully offline afterwards.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
            ),
            const SizedBox(height: 24),
            if (status.isDownloading) ...[
              LinearProgressIndicator(value: status.progress),
              const SizedBox(height: 8),
              Text('${status.completedSurahs} / ${status.totalSurahs} Surahs', style: theme.textTheme.bodyMedium),
            ] else
              FilledButton.icon(
                onPressed: () => ref.read(downloadsNotifierProvider.notifier).startDownload(translationEdition),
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
    );
  }
}
