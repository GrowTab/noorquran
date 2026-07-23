import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../surah/presentation/providers/surah_providers.dart';
import '../../../surah/presentation/widgets/surah_list_tile.dart';
import '../providers/bookmark_providers.dart';
import '../widgets/bookmarked_ayah_tile.dart';

/// The Bookmarks tab: saved Ayahs, favorite Surahs, and the current
/// "Continue Reading" position, in one place.
class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarksNotifierProvider);
    final surahs = ref.watch(filteredSurahListProvider);
    final lastRead = ref.watch(lastReadNotifierProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.pushNotes(),
                  icon: const Icon(Icons.note_alt_outlined),
                  label: const Text('Notes'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.pushCollections(),
                  icon: const Icon(Icons.folder_outlined),
                  label: const Text('Collections'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.pushReadingProgress(),
                  icon: const Icon(Icons.local_fire_department_outlined),
                  label: const Text('Progress'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.pushHifz(),
                  icon: const Icon(Icons.school_outlined),
                  label: const Text('Hifz'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.pushAchievements(),
              icon: const Icon(Icons.emoji_events_outlined),
              label: const Text('Achievements'),
            ),
          ),
          const SizedBox(height: 16),
          lastRead.when(
            data: (value) => value == null
                ? const SizedBox.shrink()
                : Card(
                    child: ListTile(
                      leading: const Icon(Icons.auto_stories_outlined),
                      title: Text('Continue Reading: ${value.surahNameEnglish}'),
                      subtitle: Text('Ayah ${value.ayahNumber} · Page ${value.page}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.pushSurah(value.surahNumber),
                    ),
                  ),
            loading: () => const SizedBox.shrink(),
            error: (error, stack) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          Text('Bookmarked Ayahs', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (bookmarks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No bookmarked Ayahs yet. Tap the bookmark icon while reading to save one.'),
            )
          else
            for (final ayah in bookmarks)
              BookmarkedAyahTile(
                ayah: ayah,
                onTap: () => context.pushSurah(ayah.surahNumber),
                onRemove: () => ref.read(bookmarksNotifierProvider.notifier).toggle(ayah),
              ),
          const SizedBox(height: 16),
          Text('Favorite Surahs', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          surahs.when(
            data: (list) {
              final favorites = list.where((s) => s.isFavorite).toList();
              if (favorites.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No favorite Surahs yet. Tap the heart icon on the Quran tab to save one.'),
                );
              }
              return Column(
                children: [
                  for (final surah in favorites)
                    SurahListTile(
                      surah: surah,
                      onTap: () => context.pushSurah(surah.number),
                      onToggleFavorite: () =>
                          ref.read(surahListNotifierProvider.notifier).toggleFavorite(surah.number),
                    ),
                ],
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: LinearProgressIndicator(),
            ),
            error: (error, stack) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
