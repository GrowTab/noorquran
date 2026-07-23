import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';

class UpdateNote {
  final NoteRepository repository;

  const UpdateNote(this.repository);

  Future<Either<Failure, Unit>> call(Note note) => repository.updateNote(note);
}
