import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/note.dart';

abstract class NoteRepository {
  List<Note> getNotes();

  List<Note> getNotesForAyah(int globalAyahNumber);

  Future<Either<Failure, Unit>> addNote(Note note);

  Future<Either<Failure, Unit>> updateNote(Note note);

  Future<Either<Failure, Unit>> deleteNote(String id);
}
