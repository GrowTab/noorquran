import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/note_local_datasource.dart';
import '../models/note_model.dart';

class NoteRepositoryImpl implements NoteRepository {
  final NoteLocalDataSource localDataSource;

  const NoteRepositoryImpl(this.localDataSource);

  @override
  List<Note> getNotes() => localDataSource.getNotes();

  @override
  List<Note> getNotesForAyah(int globalAyahNumber) =>
      localDataSource.getNotes().where((n) => n.globalAyahNumber == globalAyahNumber).toList();

  @override
  Future<Either<Failure, Unit>> addNote(Note note) async {
    try {
      await localDataSource.addNote(NoteModel.fromEntity(note));
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to save the note.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateNote(Note note) async {
    try {
      await localDataSource.updateNote(NoteModel.fromEntity(note));
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to update the note.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteNote(String id) async {
    try {
      await localDataSource.deleteNote(id);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to delete the note.'));
    }
  }
}
