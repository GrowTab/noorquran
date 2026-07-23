import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/shimmer_box.dart';
import '../../../../core/router/app_router.dart';
import '../providers/search_providers.dart';
import '../widgets/search_result_tile.dart';
import '../widgets/surah_quick_match_tile.dart';

/// The Search tab: instant Surah-name/number matches plus debounced
/// full-text Ayah search across Arabic or translation editions.
class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchQueryProvider);
    final mode = ref.watch(searchModeProvider);
    final quickMatches = ref.watch(surahQuickMatchesProvider);
    final ayahResults = ref.watch(ayahSearchResultsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            SearchBar(
              hintText: 'Search by Surah, Ayah number, or keyword',
              leading: const Icon(Icons.search),
              onChanged: (value) => ref.read(searchQueryProvider.notifier).state = value,
              elevation: const WidgetStatePropertyAll(0),
              backgroundColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.surfaceContainerHigh),
            ),
            const SizedBox(height: 10),
            SegmentedButton<SearchMode>(
              segments: const [
                ButtonSegment(value: SearchMode.translation, label: Text('Translation')),
                ButtonSegment(value: SearchMode.arabic, label: Text('Arabic')),
              ],
              selected: {mode},
              onSelectionChanged: (selection) => ref.read(searchModeProvider.notifier).state = selection.first,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: query.trim().isEmpty
                  ? const Center(child: Text('Start typing to search the Quran.'))
                  : ListView(
                      children: [
                        for (final match in quickMatches)
                          SurahQuickMatchTile(match: match, onTap: () => context.pushSurah(match.number)),
                        if (quickMatches.isNotEmpty) const Divider(height: 24),
                        if (query.trim().length < 3)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(child: Text('Keep typing for Ayah results (3+ characters)…')),
                          )
                        else
                          ayahResults.when(
                            data: (results) => results.isEmpty
                                ? const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 24),
                                    child: Center(child: Text('No Ayah matches found.')),
                                  )
                                : Column(
                                    children: [
                                      for (final result in results)
                                        SearchResultTile(
                                          result: result,
                                          keyword: query,
                                          onTap: () => context.pushSurah(result.surahNumber),
                                        ),
                                    ],
                                  ),
                            loading: () => const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: ShimmerBox(height: 78),
                            ),
                            error: (error, stack) => ErrorRetryView(
                              message: 'Search failed. Check your connection.',
                              onRetry: () => ref.invalidate(ayahSearchResultsProvider),
                            ),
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
