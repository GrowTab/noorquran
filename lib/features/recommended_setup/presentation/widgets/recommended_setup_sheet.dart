import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../../../core/router/app_router.dart';
import '../../../downloads/presentation/providers/downloads_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../providers/recommended_setup_providers.dart';

const _checklistItems = [
  'Complete Quran (Offline)',
  'Translations',
  'Faster search performance',
  'Reduced mobile data usage',
];

/// Shows the premium first-launch download recommendation as a modal bottom
/// sheet, Spotify/Netflix-onboarding style. Safe to call unconditionally —
/// callers should gate on [shouldShowRecommendedSetupProvider] first.
Future<void> showRecommendedSetupSheet(BuildContext context, WidgetRef ref) async {
  await ref.read(recommendedSetupNotifierProvider.notifier).recordShown();
  if (!context.mounted) return;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) => const _RecommendedSetupSheetContent(),
  );
}

class _RecommendedSetupSheetContent extends ConsumerWidget {
  const _RecommendedSetupSheetContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final status = ref.watch(downloadsNotifierProvider);
    final hasPartialProgress = status.completedSurahs > 0 && !status.isComplete;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [theme.colorScheme.primary, theme.colorScheme.primaryContainer],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(Icons.cloud_download_rounded, size: 40, color: theme.colorScheme.onPrimary),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Get the Best Quran Experience',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            'Download the essential Quran resources to enjoy faster loading, offline reading, '
            'translations, and a smoother experience. You can always download them later from Settings.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final item in _checklistItems) _ChecklistRow(label: item),
                if (hasPartialProgress) ...[
                  const SizedBox(height: 8),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.hourglass_top_rounded, size: 20, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${status.completedSurahs} / ${status.totalSurahs} Surahs already downloaded — '
                          'continue anytime',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () => _handleDownloadNow(context, ref),
            child: const Text('Download Now'),
          ),
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            onPressed: () {
              ref.read(recommendedSetupNotifierProvider.notifier).dismiss();
              Navigator.of(context).pop();
            },
            child: const Text('Maybe Later'),
          ),
          const SizedBox(height: 4),
          Text(
            'This download is optional and can be completed anytime from Downloads.',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDownloadNow(BuildContext context, WidgetRef ref) async {
    final isConnected = await ref.read(networkInfoProvider).isConnected;
    if (!context.mounted) return;

    if (!isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No internet connection. Connect and try again.')),
      );
      return;
    }

    final translationEdition = ref.read(settingsNotifierProvider).translationEdition;
    Navigator.of(context).pop();
    context.pushDownloads();
    unawaited(ref.read(downloadsNotifierProvider.notifier).startDownload(translationEdition));
  }
}

class _ChecklistRow extends StatelessWidget {
  final String label;

  const _ChecklistRow({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
