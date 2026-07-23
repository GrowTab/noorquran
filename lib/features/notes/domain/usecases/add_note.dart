import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';

class AddNote {
  final NoteRepository repository;

  const AddNote(this.repository);

  Future<Either<Failure, Unit>> call(Note note) => repository.addNote(note);
}
