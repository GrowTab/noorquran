import '../entities/note.dart';
import '../repositories/note_repository.dart';

class GetNotes {
  final NoteRepository repository;

  const GetNotes(this.repository);

  List<Note> call() => repository.getNotes();
}
