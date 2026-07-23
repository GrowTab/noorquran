import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/note_repository.dart';

class DeleteNote {
  final NoteRepository repository;

  const DeleteNote(this.repository);

  Future<Either<Failure, Unit>> call(String id) => repository.deleteNote(id);
}
