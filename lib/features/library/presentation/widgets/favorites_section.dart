import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../bookmark/domain/entities/bookmarked_ayah.dart';
import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../../collections/presentation/providers/collection_providers.dart';
import '../../../hadith/presentation/providers/hadith_providers.dart';
import '../providers/library_providers.dart';

enum _FavoritesFilter { all, hadith, quran }

final _favoritesFilterProvider = StateProvider.autoDispose<_FavoritesFilter>((ref) => _FavoritesFilter.all);

class FavoritesSection extends ConsumerWidget {
  /// Caps each list (Quran ayahs, Hadith) to the most recent [limit]
  /// entries — used for the Library home preview. Pass null (the default,
  /// used on the "All Favorites" screen) to show everything; the underlying
  /// data itself is never capped or purged, only this display.
  final int? limit;

  const FavoritesSection({super.key, this.limit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(_favoritesFilterProvider);
    final bookmarks = ref.watch(bookmarksNotifierProvider);
    final collections = ref.watch(collectionsNotifierProvider);
    // Ayahs can be favorited two ways — the heart icon in Now Playing/Reader
    // (bookmarksNotifierProvider) or "Add to Collection -> Favorites" from
    // the picker sheet (collectionsNotifierProvider) — so both are merged
    // here, deduplicated by ayah, or favoriting from one place silently
    // wouldn't show up in this list.
    final collectionFavorites = collections.where((c) => c.id == favoritesCollectionId).expand((c) => c.ayahs);
    final allFavoriteAyahs = <int, BookmarkedAyah>{
      for (final ayah in collectionFavorites)
        ayah.globalAyahNumber: BookmarkedAyah(
          globalAyahNumber: ayah.globalAyahNumber,
          surahNumber: ayah.surahNumber,
          surahNameEnglish: ayah.surahNameEnglish,
          surahNameArabic: ayah.surahNameArabic,
          ayahNumberInSurah: ayah.ayahNumberInSurah,
          arabicText: ayah.arabicText,
          translationText: ayah.translationText,
          createdAt: ayah.addedAt,
        ),
      for (final ayah in bookmarks) ayah.globalAyahNumber: ayah,
    }.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final favoriteAyahs = limit == null ? allFavoriteAyahs : allFavoriteAyahs.take(limit!).toList();
    final allHadithFavorites = ref.watch(favoriteHadithEntriesProvider);
    final hadithFavorites = limit == null
        ? allHadithFavorites
        : allHadithFavorites.whenData((entries) => entries.take(limit!).toList());

    final showQuran = filter != _FavoritesFilter.hadith;
    final showHadith = filter != _FavoritesFilter.quran;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (final f in _FavoritesFilter.values) ...[
              _FilterChip(
                label: switch (f) {
                  _FavoritesFilter.all => 'All',
                  _FavoritesFilter.hadith => 'Hadith',
                  _FavoritesFilter.quran => 'Quran',
                },
                selected: filter == f,
                onTap: () => ref.read(_favoritesFilterProvider.notifier).state = f,
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (showQuran)
          for (final ayah in favoriteAyahs)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: PremiumCard(
                onTap: () => context.pushSurah(ayah.surahNumber),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.format_quote_rounded, size: 18, color: AppColors.secondary),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ayah.translationText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${ayah.surahNameEnglish} ${ayah.surahNumber}:${ayah.ayahNumberInSurah}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.favorite, color: AppColors.accentGold, size: 20),
                      onPressed: () {
                        if (bookmarks.any((b) => b.globalAyahNumber == ayah.globalAyahNumber)) {
                          ref.read(bookmarksNotifierProvider.notifier).toggle(ayah);
                        }
                        if (collectionFavorites.any((a) => a.globalAyahNumber == ayah.globalAyahNumber)) {
                          ref.read(collectionsNotifierProvider.notifier).removeAyah(favoritesCollectionId, ayah.globalAyahNumber);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
        if (showHadith)
          hadithFavorites.when(
            data: (entries) => Column(
              children: [
                for (final entry in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: PremiumCard(
                      onTap: () => context.pushHadithDetail(entry.collectionId, entry.hadithNumber),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.menu_book_rounded, size: 18, color: AppColors.primary),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.hadith?.chapterName ?? 'Hadith ${entry.hadithNumber}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  entry.hadith?.bookName ?? entry.collectionId,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.favorite, color: AppColors.accentGold, size: 20),
                            onPressed: () => ref
                                .read(hadithInteractionProvider(
                                        (collectionId: entry.collectionId, hadithNumber: entry.hadithNumber))
                                    .notifier)
                                .toggleFavorite(),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: LinearProgressIndicator(),
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),
        if (showQuran && showHadith && favoriteAyahs.isEmpty && (hadithFavorites.valueOrNull?.isEmpty ?? false))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Text(
              'No favorites yet — tap the heart icon on an Ayah or Hadith to save it here.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
            ),
          ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: selected ? Colors.white : Theme.of(context).colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
