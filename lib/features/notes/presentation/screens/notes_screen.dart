import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/note_providers.dart';
import '../widgets/note_tile.dart';
import 'note_editor_sheet.dart';

/// Full list of the user's Notes, with search and swipe-to-delete.
class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(filteredNotesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) => ref.read(noteSearchQueryProvider.notifier).state = value,
              decoration: const InputDecoration(
                hintText: 'Search notes…',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: notes.isEmpty
                ? const Center(child: Text('No notes yet. Add one from any Ayah while reading.'))
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final note in notes)
                        NoteTile(
                          note: note,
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
    );
  }
}
