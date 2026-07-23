import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/root_word_providers.dart';

/// Browsable list of Quranic Arabic root words (e.g. ر-ح-م), searchable by
/// transliteration or meaning.
class RootWordsListScreen extends ConsumerWidget {
  const RootWordsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roots = ref.watch(filteredRootWordsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Root Word Explorer')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) => ref.read(rootWordSearchQueryProvider.notifier).state = value,
              decoration: const InputDecoration(
                hintText: 'Search roots (e.g. "mercy", "Rahman")…',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: roots.length,
              itemBuilder: (context, index) {
                final root = roots[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Text(root.rootArabic, style: AppTextStyles.arabicAyah(fontSize: 22, height: 1)),
                    title: Text(root.rootTransliteration, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(root.coreMeaning),
                    trailing: Text('${root.derivedWords.length} words', style: theme.textTheme.bodySmall),
                    onTap: () => context.pushRootWord(root.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
