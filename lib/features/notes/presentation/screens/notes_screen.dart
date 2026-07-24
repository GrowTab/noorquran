import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_empty_state.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/note_providers.dart';
import '../widgets/note_tile.dart';
import 'note_editor_sheet.dart';

/// Full list of the user's Notes, with search and swipe-to-delete.
class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(filteredNotesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: TextField(
              onChanged: (value) => ref.read(noteSearchQueryProvider.notifier).state = value,
              decoration: InputDecoration(
                hintText: 'Search notes…',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHigh,
                border: OutlineInputBorder(
                  borderRadius: AppRadius.lgRadius,
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
            ),
          ),
          Expanded(
            child: notes.isEmpty
                ? const PremiumEmptyState(
                    icon: Icons.sticky_note_2_outlined,
                    title: 'No notes yet',
                    description: 'Add a note from any Ayah while reading and it will show up here.',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xs,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    children: [
                      for (final (i, note) in notes.indexed)
                        NoteTile(
                          key: ValueKey(note.id),
                          note: note,
                          index: i,
                          onTap: () => NoteEditorSheet.show(
                            context,
                            globalAyahNumber: note.globalAyahNumber,
                            surahNumber: note.surahNumber,
                            surahNameEnglish: note.surahNameEnglish,
                            ayahNumberInSurah: note.ayahNumberInSurah,
                            existing: note,
                          ),
                          onDelete: () => ref.read(notesNotifierProvider.notifier).delete(note.id),
                        ),
                    ],
                  ),
          ),
        ],
      ),
      backgroundColor: theme.colorScheme.surface,
    );
  }
}
