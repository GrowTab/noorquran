import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../../collections/domain/entities/collection.dart';
import '../../../collections/presentation/providers/collection_providers.dart';
import '../../../hadith/domain/entities/hadith_collection.dart';
import '../../../hadith/presentation/providers/hadith_providers.dart';
import '../../../hifz/presentation/providers/hifz_providers.dart';
import '../providers/library_providers.dart';

class HadithCollectionsCard extends ConsumerWidget {
  const HadithCollectionsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lastOpened = ref.watch(lastOpenedHadithCollectionProvider);
    final theme = Theme.of(context);

    return PremiumCard(
      onTap: () => context.pushHadithCollections(),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: const Icon(Icons.menu_book_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${kAvailableHadithCollections.length} MAJOR COLLECTIONS',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.accentGold,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  lastOpened?.name ?? kAvailableHadithCollections.first.name,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  lastOpened == null ? 'Start reading' : 'Recently opened',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class CollectionsGrid extends ConsumerWidget {
  const CollectionsGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(collectionsNotifierProvider);
    final memorized = ref.watch(memorizedAyahsProvider);
    final bookmarks = ref.watch(bookmarksNotifierProvider);

    int countFor(bool Function(Collection) predicate) {
      for (final c in collections) {
        if (predicate(c)) return c.ayahs.length;
      }
      return 0;
    }

    // Matches favorites_section.dart's merge of the two ways an ayah can be
    // favorited (bookmark heart icon vs. "Add to Collection -> Favorites"),
    // deduplicated by ayah, so this tile's count agrees with what that
    // section actually lists.
    final favoritesCollectionAyahs = collections.where((c) => c.id == favoritesCollectionId).expand((c) => c.ayahs);
    final favoritesCount = {
      ...bookmarks.map((b) => b.globalAyahNumber),
      ...favoritesCollectionAyahs.map((a) => a.globalAyahNumber),
    }.length;
    final ramadanCount = countFor((c) => c.name.toLowerCase() == 'ramadan');
    final totalTracked = bookmarks.length + collections.fold<int>(0, (sum, c) => sum + c.ayahs.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _CollectionTile(
                icon: Icons.star_rounded,
                label: 'Favorites',
                count: favoritesCount,
                color: AppColors.accentGold,
                onTap: () => context.pushBookmarks(),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _CollectionTile(
                icon: Icons.nightlight_round,
                label: 'Ramadan',
                count: ramadanCount,
                color: AppColors.accentGold,
                onTap: () => context.pushCollections(),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _CollectionTile(
                icon: Icons.psychology_alt_rounded,
                label: 'Hifz',
                count: memorized.length,
                color: AppColors.secondary,
                onTap: () => context.pushHifz(),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '$totalTracked Total Bookmarks Tracked',
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
        ),
      ],
    );
  }
}

class _CollectionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color color;
  final VoidCallback onTap;

  const _CollectionTile({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PremiumCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.sm),
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: AppSpacing.sm),
          Text(label, style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
          Text(
            '$count',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }
}
