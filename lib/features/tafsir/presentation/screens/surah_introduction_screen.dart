import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/shimmer_box.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/tafsir_providers.dart';

/// Full background/introduction for a Surah: meaning of the name,
/// Makki/Madani classification, revelation order, and the editorial
/// overview quran.com publishes — all clearly attributed, with an explicit
/// "unavailable" message for any field the API doesn't provide.
class SurahIntroductionScreen extends ConsumerWidget {
  final int surahNumber;

  const SurahIntroductionScreen({super.key, required this.surahNumber});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final introAsync = ref.watch(surahIntroductionProvider(surahNumber));

    return Scaffold(
      appBar: AppBar(title: const Text('Surah Introduction')),
      body: introAsync.when(
        data: (intro) {
          final theme = Theme.of(context);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    intro.nameArabic,
                    style: AppTextStyles.arabicAyah(fontSize: 40, height: 1.3),
                  ),
                ),
                Center(
                  child: Text('${intro.nameSimple} — ${intro.translatedName}', style: theme.textTheme.titleMedium),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(label: Text(intro.isMakki ? 'Makki' : 'Madani')),
                    Chip(label: Text('Revelation order: ${intro.revelationOrder}')),
                    Chip(label: Text('${intro.versesCount} verses')),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Overview', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  intro.shortOverview?.isNotEmpty == true
                      ? intro.shortOverview!
                      : (intro.overviewHtml != null
                          ? _stripHtml(intro.overviewHtml!)
                          : 'No authentic overview is available for this Surah from the current source.'),
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                ),
                const SizedBox(height: 24),
                Text(
                  'Source: ${intro.source}',
                  style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                ),
              ],
            ),
          );
        },
        loading: () => const Padding(padding: EdgeInsets.all(16), child: ShimmerBox(height: 400)),
        error: (error, _) => ErrorRetryView(
          message: 'Could not load this Surah\'s introduction. Check your connection.',
          onRetry: () => ref.invalidate(surahIntroductionProvider(surahNumber)),
        ),
      ),
    );
  }

  static String _stripHtml(String html) => html.replaceAll(RegExp(r'<[^>]*>'), '').trim();
}
