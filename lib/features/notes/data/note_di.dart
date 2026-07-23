import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/note_repository.dart';
import '../domain/usecases/add_note.dart';
import '../domain/usecases/delete_note.dart';
import '../domain/usecases/get_notes.dart';
import '../domain/usecases/update_note.dart';
import 'datasources/note_local_datasource.dart';
import 'repositories/note_repository_impl.dart';

final noteLocalDataSourceProvider = Provider<NoteLocalDataSource>((ref) {
  return NoteLocalDataSourceImpl(ref.watch(notesBoxProvider));
});

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepositoryImpl(ref.watch(noteLocalDataSourceProvider));
});

final getNotesProvider = Provider((ref) => GetNotes(ref.watch(noteRepositoryProvider)));
final addNoteProvider = Provider((ref) => AddNote(ref.watch(noteRepositoryProvider)));
final updateNoteProvider = Provider((ref) => UpdateNote(ref.watch(noteRepositoryProvider)));
final deleteNoteProvider = Provider((ref) => DeleteNote(ref.watch(noteRepositoryProvider)));
