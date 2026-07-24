import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../library/domain/entities/recent_activity_entry.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../data/note_di.dart';
import '../../domain/entities/note.dart';

/// Holds the full note list in memory so every screen reacts instantly to
/// add/update/delete without re-reading Hive on every build.
class NotesNotifier extends Notifier<List<Note>> {
  @override
  List<Note> build() => ref.watch(getNotesProvider).call();

  Future<void> add(Note note) async {
    final result = await ref.read(addNoteProvider).call(note);
    await result.fold((_) async {}, (_) async {
      _refresh();
      await ref.read(recentActivityProvider.notifier).log(RecentActivityEntry(
            type: RecentActivityType.noteCreated,
            title: 'Created a Reading Note',
            subtitle: '${note.surahNameEnglish}, Ayah ${note.ayahNumberInSurah}',
            timestamp: DateTime.now(),
          ));
    });
  }

  Future<void> update(Note note) async {
    final result = await ref.read(updateNoteProvider).call(note);
    result.fold((_) {}, (_) => _refresh());
  }

  Future<void> delete(String id) async {
    final result = await ref.read(deleteNoteProvider).call(id);
    result.fold((_) {}, (_) => _refresh());
  }

  void _refresh() => state = ref.read(getNotesProvider).call();
}

final notesNotifierProvider = NotifierProvider<NotesNotifier, List<Note>>(NotesNotifier.new);

final notesForAyahProvider = Provider.family<List<Note>, int>((ref, globalAyahNumber) {
  return ref.watch(notesNotifierProvider).where((n) => n.globalAyahNumber == globalAyahNumber).toList();
});

final noteSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredNotesProvider = Provider<List<Note>>((ref) {
  final query = ref.watch(noteSearchQueryProvider).trim().toLowerCase();
  final notes = ref.watch(notesNotifierProvider);
  if (query.isEmpty) return notes;
  return notes
      .where((n) => n.content.toLowerCase().contains(query) || n.surahNameEnglish.toLowerCase().contains(query))
      .toList();
});
