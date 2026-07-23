import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/root_word_providers.dart';

/// One root's full detail: core meaning, every derived word, and where
/// those words occur in the Quran.
class RootWordDetailScreen extends ConsumerWidget {
  final String rootId;

  const RootWordDetailScreen({super.key, required this.rootId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final root = ref.watch(rootWordByIdProvider(rootId));
    final theme = Theme.of(context);

    if (root == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Root word not found.')));
    }

    return Scaffold(
      appBar: AppBar(title: Text(root.rootTransliteration)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                Text(root.rootArabic, style: AppTextStyles.arabicAyah(fontSize: 34, height: 1.2)),
                const SizedBox(height: 8),
                Text(root.coreMeaning, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Derived Words', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final word in root.derivedWords)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Text(word.arabic, style: AppTextStyles.arabicAyah(fontSize: 20, height: 1)),
                title: Text(word.transliteration, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(word.meaning),
              ),
            ),
          const SizedBox(height: 16),
          Text('Occurrences in the Quran', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final occurrence in root.occurrences)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Text(occurrence.arabicWord, style: AppTextStyles.arabicAyah(fontSize: 18, height: 1)),
                title: Text('${occurrence.surahNameEnglish} : ${occurrence.ayahNumberInSurah}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.pushSurah(occurrence.surahNumber),
              ),
            ),
        ],
      ),
    );
  }
}
