import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/shimmer_box.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/surah_providers.dart';
import '../widgets/surah_filter_chips.dart';
import '../widgets/surah_list_tile.dart';
import '../widgets/surah_search_bar.dart';

/// The Quran tab: browse all Surahs with instant search, revelation-place
/// filters, and favorites — every count and row is backed by
/// [filteredSurahListProvider], never a hardcoded number.
class SurahListScreen extends ConsumerWidget {
  const SurahListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surahs = ref.watch(filteredSurahListProvider);
    final totalCount = ref.watch(surahListNotifierProvider).valueOrNull?.length;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quran', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(
                totalCount == null ? 'Loading Surahs…' : '$totalCount SURAHS',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.outline,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SurahSearchBar(
                onChanged: (value) => ref.read(surahSearchQueryProvider.notifier).state = value,
              ),
              const SizedBox(height: AppSpacing.md),
              const SurahFilterChips(),
              const SizedBox(height: AppSpacing.md),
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
      ),
    );
  }
}
