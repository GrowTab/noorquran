
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_button.dart';
import '../../../../common/widgets/section_header.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../notes/presentation/providers/note_providers.dart';
import '../providers/library_providers.dart';
import '../widgets/collections_grid.dart';
import '../widgets/downloads_card.dart';
import '../widgets/favorites_section.dart';
import '../widgets/library_search_sheet.dart';
import '../widgets/quick_access_cards.dart';
import '../widgets/recent_activity_list.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesNotifierProvider);
    final hadithNotes = ref.watch(hadithNoteEntriesProvider);
    final recentActivity = ref.watch(recentActivityProvider);
    final theme = Theme.of(context);
    final sortedNotes = [...notes]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxxl),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Library', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                      Text(
                        'Your Islamic Collection',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.notifications_none_rounded),
                  onPressed: () => ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text('No new notifications'))),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Material(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(28),
              child: InkWell(
                borderRadius: BorderRadius.circular(28),
                onTap: () => showLibrarySearchSheet(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Search Hadith, Bookmarks, Notes',
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            SectionHeader(title: 'Quick Access'),
            const QuickAccessCards(),
            const SizedBox(height: AppSpacing.xxl),

            //const HadithCollectionsCard(),
            const SizedBox(height: AppSpacing.xxl),

            //SectionHeader(title: 'Collections', onSeeAll: () => context.pushCollections()),
            //const CollectionsGrid(),
            const SizedBox(height: AppSpacing.xxl),

            SectionHeader(title: 'Your Favorites', onSeeAll: () => context.pushAllFavorites()),
            const FavoritesSection(limit: 3),
            const SizedBox(height: AppSpacing.xxl),

            SectionHeader(title: 'Reading Notes'),
            if (sortedNotes.isEmpty && hadithNotes.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(
                  'No notes yet.',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                ),
              )
            else ...[
              for (final note in sortedNotes.take(2))
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Material(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => context.pushSurah(note.surahNumber),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${note.updatedAt.month}/${note.updatedAt.day}/${note.updatedAt.year}',
                              style: theme.textTheme.labelSmall
                                  ?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              note.content,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              for (final entry in hadithNotes.take(2))
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Material(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => context.pushHadithDetail(entry.collectionId, entry.hadithNumber),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hadith ${entry.hadithNumber} • ${entry.collectionId}',
                              style: theme.textTheme.labelSmall
                                  ?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              entry.note,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
            const SizedBox(height: AppSpacing.sm),
            PremiumButton(label: 'Create New Note', onPressed: () => context.pushNotes()),
            const SizedBox(height: AppSpacing.xxl),

            SectionHeader(title: 'Downloads'),
            const DownloadsCard(),
            const SizedBox(height: AppSpacing.xxl),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Activity', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                if (recentActivity.isNotEmpty)
                  TextButton(
                    onPressed: () => ref.read(recentActivityProvider.notifier).clear(),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
                    child: const Text('Clear History'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const RecentActivityList(),
          ],
        ),
      ),
    );
  }
}
