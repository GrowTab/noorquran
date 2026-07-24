import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../bookmark/domain/entities/bookmarked_ayah.dart';
import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../../hadith/domain/entities/hadith_collection.dart';
import '../../../notes/domain/entities/note.dart';
import '../../../notes/presentation/providers/note_providers.dart';

Future<void> showLibrarySearchSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _LibrarySearchSheet(),
  );
}

class _LibrarySearchSheet extends ConsumerStatefulWidget {
  const _LibrarySearchSheet();

  @override
  ConsumerState<_LibrarySearchSheet> createState() => _LibrarySearchSheetState();
}

class _LibrarySearchSheetState extends ConsumerState<_LibrarySearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final theme = Theme.of(context);

    final matchedCollections = query.isEmpty
        ? const <HadithCollection>[]
        : kAvailableHadithCollections.where((c) => c.name.toLowerCase().contains(query)).toList();
    final notes = query.isEmpty
        ? const <Note>[]
        : ref.watch(notesNotifierProvider).where((n) => n.content.toLowerCase().contains(query)).toList();
    final bookmarks = query.isEmpty
        ? const <BookmarkedAyah>[]
        : ref.watch(bookmarksNotifierProvider).where((b) => b.surahNameEnglish.toLowerCase().contains(query)).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Search Hadith, Bookmarks, Notes',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: AppSpacing.md),
            if (query.isNotEmpty)
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final c in matchedCollections)
                      ListTile(
                        leading: const Icon(Icons.menu_book_rounded),
                        title: Text(c.name),
                        onTap: () {
                          Navigator.of(context).pop();
                          context.pushHadithBooks(c.id);
                        },
                      ),
                    for (final b in bookmarks)
                      ListTile(
                        leading: const Icon(Icons.bookmark_rounded),
                        title: Text('${b.surahNameEnglish}, Ayah ${b.ayahNumberInSurah}'),
                        onTap: () {
                          Navigator.of(context).pop();
                          context.pushSurah(b.surahNumber);
                        },
                      ),
                    for (final n in notes)
                      ListTile(
                        leading: const Icon(Icons.note_alt_rounded),
                        title: Text(n.content, maxLines: 1, overflow: TextOverflow.ellipsis),
                        onTap: () {
                          Navigator.of(context).pop();
                          context.pushSurah(n.surahNumber);
                        },
                      ),
                    if (matchedCollections.isEmpty && bookmarks.isEmpty && notes.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                        child: Text(
                          'No results',
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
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
