import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/premium_empty_state.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/search_providers.dart';
import '../widgets/search_result_tile.dart';
import '../widgets/surah_quick_match_tile.dart';

/// The Search tab: instant Surah-name/number matches plus debounced
/// full-text Ayah search across Arabic or translation editions.
class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final query = ref.watch(searchQueryProvider);
    final mode = ref.watch(searchModeProvider);
    final quickMatches = ref.watch(surahQuickMatchesProvider);
    final ayahResults = ref.watch(ayahSearchResultsProvider);
    final recentSearches = ref.watch(recentSearchesNotifierProvider);

    void submitSearch(String value) {
      ref.read(searchQueryProvider.notifier).state = value;
      ref.read(recentSearchesNotifierProvider.notifier).add(value);
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Search',
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.08, end: 0),
              const SizedBox(height: AppSpacing.md),
              _SearchBar(
                onChanged: (value) => ref.read(searchQueryProvider.notifier).state = value,
                onSubmitted: submitSearch,
              ).animate().fadeIn(duration: 300.ms, delay: 40.ms).slideY(begin: 0.06, end: 0),
              const SizedBox(height: AppSpacing.md),
              _ModeChips(
                mode: mode,
                onChanged: (value) => ref.read(searchModeProvider.notifier).state = value,
              ).animate().fadeIn(duration: 300.ms, delay: 80.ms),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: query.trim().isEmpty
                    ? _RecentSearches(
                        recentSearches: recentSearches,
                        onClear: () => ref.read(recentSearchesNotifierProvider.notifier).clear(),
                        onRemove: (value) => ref.read(recentSearchesNotifierProvider.notifier).remove(value),
                        onTap: submitSearch,
                      )
                    : _SearchResults(
                        query: query,
                        quickMatches: quickMatches,
                        ayahResults: ayahResults,
                        ref: ref,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  const _SearchBar({required this.onChanged, required this.onSubmitted});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SearchBar(
      hintText: 'Search by Surah, Ayah number, or keyword',
      leading: Icon(Icons.search, color: theme.colorScheme.primary),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      elevation: const WidgetStatePropertyAll(0),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: AppSpacing.md)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: AppRadius.xlRadius,
          side: BorderSide(color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
        ),
      ),
      backgroundColor: WidgetStatePropertyAll(theme.colorScheme.surfaceContainerHigh),
    );
  }
}

class _ModeChips extends StatelessWidget {
  final SearchMode mode;
  final ValueChanged<SearchMode> onChanged;

  const _ModeChips({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        _modeChip(context, label: 'Translation', value: SearchMode.translation),
        const SizedBox(width: AppSpacing.sm),
        _modeChip(context, label: 'Arabic', value: SearchMode.arabic),
        const Spacer(),
        Icon(Icons.tune_rounded, size: 18, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
      ],
    );
  }

  Widget _modeChip(BuildContext context, {required String label, required SearchMode value}) {
    final selected = mode == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onChanged(value),
    );
  }
}

class _RecentSearches extends StatelessWidget {
  final List<String> recentSearches;
  final VoidCallback onClear;
  final ValueChanged<String> onRemove;
  final ValueChanged<String> onTap;

  const _RecentSearches({
    required this.recentSearches,
    required this.onClear,
    required this.onRemove,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (recentSearches.isEmpty) {
      return const PremiumEmptyState(
        icon: Icons.search_rounded,
        title: 'Start Searching',
        description: 'Type a Surah name, Ayah number, or keyword to search the Quran.',
      );
    }

    final theme = Theme.of(context);
    return ListView(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent Searches', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            TextButton(onPressed: onClear, child: const Text('Clear all')),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (var i = 0; i < recentSearches.length; i++)
              InputChip(
                label: Text(recentSearches[i]),
                avatar: const Icon(Icons.history, size: 18),
                onPressed: () => onTap(recentSearches[i]),
                onDeleted: () => onRemove(recentSearches[i]),
              ).animate().fadeIn(duration: 250.ms, delay: (i * 30).ms).slideY(begin: 0.05, end: 0),
          ],
        ),
      ],
    );
  }
}

class _SearchResults extends StatelessWidget {
  final String query;
  final List quickMatches;
  final AsyncValue ayahResults;
  final WidgetRef ref;

  const _SearchResults({
    required this.query,
    required this.quickMatches,
    required this.ayahResults,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      children: [
        for (var i = 0; i < quickMatches.length; i++)
          SurahQuickMatchTile(
            match: quickMatches[i],
            onTap: () => context.pushSurah(quickMatches[i].number),
          ).animate().fadeIn(duration: 250.ms, delay: (i * 30).ms).slideY(begin: 0.05, end: 0),
        if (quickMatches.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Divider(color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (query.trim().length < 3)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Center(
              child: Text(
                'Keep typing for Ayah results (3+ characters)…',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          ayahResults.when(
            data: (results) => results.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                    child: PremiumEmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No Matches',
                      description: 'No Ayah matches found for this search.',
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < results.length; i++)
                        SearchResultTile(
                          result: results[i],
                          keyword: query,
                          onTap: () => context.pushSurah(results[i].surahNumber),
                        ).animate().fadeIn(duration: 250.ms, delay: (i * 30).ms).slideY(begin: 0.05, end: 0),
                    ],
                  ),
            loading: () => const Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm),
              child: Column(
                children: [
                  AppSkeleton(height: 78),
                  SizedBox(height: AppSpacing.md),
                  AppSkeleton(height: 78),
                  SizedBox(height: AppSpacing.md),
                  AppSkeleton(height: 78),
                ],
              ),
            ),
            error: (error, stack) => ErrorRetryView(
              message: 'Search failed. Check your connection.',
              onRetry: () => ref.invalidate(ayahSearchResultsProvider),
            ),
          ),
      ],
    );
  }
}
