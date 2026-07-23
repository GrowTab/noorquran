import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/shimmer_box.dart';
import '../../../../core/router/app_router.dart';
import '../providers/surah_providers.dart';
import '../widgets/surah_list_tile.dart';
import '../widgets/surah_search_bar.dart';

/// The Quran tab: browse all 114 Surahs with instant search and favorites.
class SurahListScreen extends ConsumerWidget {
  const SurahListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surahs = ref.watch(filteredSurahListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Quran')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            SurahSearchBar(
              onChanged: (value) => ref.read(surahSearchQueryProvider.notifier).state = value,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: surahs.when(
                data: (list) => list.isEmpty
                    ? const Center(child: Text('No Surah matches your search.'))
                    : RefreshIndicator(
                        onRefresh: () async => ref.invalidate(surahListNotifierProvider),
                        child: ListView.builder(
                          itemCount: list.length,
                          itemBuilder: (context, index) {
                            final surah = list[index];
                            return SurahListTile(
                              surah: surah,
                              onTap: () => context.pushSurah(surah.number),
                              onToggleFavorite: () =>
                                  ref.read(surahListNotifierProvider.notifier).toggleFavorite(surah.number),
                            );
                          },
                        ),
                      ),
                loading: () => ListView.builder(
                  itemCount: 8,
                  itemBuilder: (context, index) => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: ShimmerBox(height: 78),
                  ),
                ),
                error: (error, _) => ErrorRetryView(
                  message: 'Could not load Surahs. Check your connection.',
                  onRetry: () => ref.invalidate(surahListNotifierProvider),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
