import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../common/widgets/premium_empty_state.dart';
import '../../../../common/widgets/section_header.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../surah/presentation/providers/surah_providers.dart';
import '../../../surah/presentation/widgets/surah_list_tile.dart';
import '../providers/bookmark_providers.dart';
import '../widgets/bookmarked_ayah_tile.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarksNotifierProvider);
    final surahs = ref.watch(filteredSurahListProvider);
    final lastRead = ref.watch(lastReadNotifierProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        children: [
          _QuickActionsGrid(),
          const SizedBox(height: AppSpacing.lg),
          lastRead.when(
            data: (value) => value == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: PremiumCard(
                      onTap: () => context.pushSurah(value.surahNumber),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary.withValues(alpha: isDark ? 0.28 : 0.14),
                          AppColors.secondary.withValues(alpha: isDark ? 0.28 : 0.14),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.auto_stories_outlined, color: AppColors.primary),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Continue Reading',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  value.surahNameEnglish,
                                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  'Ayah ${value.ayahNumber} · Page ${value.page}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
                        ],
                      ),
                    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0),
                  ),
            loading: () => const SizedBox.shrink(),
            error: (error, stack) => const SizedBox.shrink(),
          ),
          SectionHeader(title: 'Bookmarked Ayahs'),
          if (bookmarks.isEmpty)
            PremiumEmptyState(
              icon: Icons.bookmark_border,
              title: 'No bookmarks yet',
              description: 'Tap the bookmark icon while reading to save an Ayah for later.',
            ).animate().fadeIn(duration: 300.ms)
          else
            for (var i = 0; i < bookmarks.length; i++)
              BookmarkedAyahTile(
                ayah: bookmarks[i],
                onTap: () => context.pushSurah(bookmarks[i].surahNumber),
                onRemove: () => ref.read(bookmarksNotifierProvider.notifier).toggle(bookmarks[i]),
              )
                  .animate()
                  .fadeIn(duration: 300.ms, delay: (i * 40).ms)
                  .slideY(begin: 0.05, end: 0, duration: 300.ms, delay: (i * 40).ms),
          const SizedBox(height: AppSpacing.lg),
          SectionHeader(title: 'Favorite Surahs'),
          surahs.when(
            data: (list) {
              final favorites = list.where((s) => s.isFavorite).toList();
              if (favorites.isEmpty) {
                return PremiumEmptyState(
                  icon: Icons.favorite_border,
                  title: 'No favorite Surahs yet',
                  description: 'Tap the heart icon on the Quran tab to save one.',
                ).animate().fadeIn(duration: 300.ms);
              }
              return Column(
                children: [
                  for (var i = 0; i < favorites.length; i++)
                    SurahListTile(
                      surah: favorites[i],
                      onTap: () => context.pushSurah(favorites[i].number),
                      onToggleFavorite: () =>
                          ref.read(surahListNotifierProvider.notifier).toggleFavorite(favorites[i].number),
                    ).animate().fadeIn(duration: 300.ms, delay: (i * 40).ms),
                ],
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: LinearProgressIndicator(),
            ),
            error: (error, stack) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _QuickActionTile(
                icon: Icons.note_alt_outlined,
                label: 'Notes',
                onTap: () => context.pushNotes(),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            // Expanded(
            //   child: _QuickActionTile(
            //     icon: Icons.folder_outlined,
            //     label: 'Collections',
            //     onTap: () => context.pushCollections(),
            //   ),
            // ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        // Row(
        //   children: [
        //     Expanded(
        //       child: _QuickActionTile(
        //         icon: Icons.local_fire_department_outlined,
        //         label: 'Progress',
        //         onTap: () => context.pushReadingProgress(),
        //       ),
        //     ),
        //     const SizedBox(width: AppSpacing.md),
        //     Expanded(
        //       child: _QuickActionTile(
        //         icon: Icons.school_outlined,
        //         label: 'Hifz',
        //         onTap: () => context.pushHifz(),
        //       ),
        //     ),
        //   ],
        // ),
        const SizedBox(height: AppSpacing.md),
        // _QuickActionTile(
        //   icon: Icons.emoji_events_outlined,
        //   label: 'Achievements',
        //   onTap: () => context.pushAchievements(),
        //   expand: true,
        // ),
      ],
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool expand;

  const _QuickActionTile({required this.icon, required this.label, required this.onTap, this.expand = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      borderRadius: AppRadius.mdRadius,
      child: InkWell(
        borderRadius: AppRadius.mdRadius,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdRadius,
            border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
